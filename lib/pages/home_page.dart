import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../widgets/custom_button.dart';

const Color orange = Color(0xFFF28C28);
const Color navy = Color(0xFF18345C);
const Color cream = Color(0xFFFFF3E5);

class HomePage extends StatefulWidget {
  final String nis;

  const HomePage({super.key, required this.nis});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  final String baseUrl = 'http://localhost/reservasi_api';

  final purposeController = TextEditingController();

  List<Map<String, dynamic>> facilities = [];
  List<Map<String, dynamic>> reservations = [];

  bool loadingFacilities = true;
  bool loadingReservations = true;
  bool submitting = false;

  String selectedFacility = '';
  String selectedFacilityName = '';
  String selectedDate = '';
  String selectedTime = '08:00';

  final List<IconData> icons = [
    Icons.sports_basketball,
    Icons.meeting_room,
    Icons.computer,
    Icons.local_library,
  ];

  @override
  void initState() {
    super.initState();
    fetchFacilities();
    fetchReservations();
  }

  @override
  void dispose() {
    purposeController.dispose();
    super.dispose();
  }

  // MENGAMBIL DATA FASILITAS
  Future<void> fetchFacilities() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/fasilitas.php'));

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 && result['success'] == true) {
        final List data = result['data'];

        if (!mounted) return;

        setState(() {
          facilities = List<Map<String, dynamic>>.from(data);

          if (facilities.isNotEmpty) {
            selectedFacility = facilities.first['id'].toString();
            selectedFacilityName = facilities.first['nama_fasilitas']
                .toString();
          }

          loadingFacilities = false;
        });
      } else {
        throw Exception('Gagal mengambil fasilitas');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => loadingFacilities = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal memuat fasilitas!')));
    }
  }

  // MENGAMBIL RIWAYAT RESERVASI
  Future<void> fetchReservations() async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/reservasi.php?nis=${Uri.encodeComponent(widget.nis)}',
        ),
      );

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 && result['success'] == true) {
        if (!mounted) return;

        setState(() {
          reservations = List<Map<String, dynamic>>.from(result['data']);
          loadingReservations = false;
        });
      } else {
        throw Exception('Gagal mengambil riwayat');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => loadingReservations = false);
    }
  }

  // MENGIRIM RESERVASI KE DATABASE
  Future<void> submitReservation() async {
    if (selectedFacility.isEmpty ||
        selectedDate.isEmpty ||
        purposeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi semua data reservasi!')),
      );
      return;
    }

    if (submitting) return;

    setState(() => submitting = true);

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/reservasi.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nis': widget.nis,
          'fasilitas': selectedFacilityName,
          'tanggal': selectedDate,
          'jam': selectedTime,
          'keperluan': purposeController.text.trim(),
        }),
      );

      final result = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200 && result['success'] == true) {
        purposeController.clear();

        setState(() {
          selectedDate = '';
          selectedIndex = 2;
        });

        await fetchReservations();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reservasi berhasil disimpan ke database!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Reservasi gagal!')),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal terhubung ke server!')),
      );
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      homeContent(),
      bookingContent(),
      historyContent(),
      profileContent(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: const Text(
          'Reservasi Sekolah',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
          if (index == 2) fetchReservations();
        },
        indicatorColor: cream,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_box_outlined),
            label: 'Pesan',
          ),
          NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  // BERANDA
  Widget homeContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Halo, Siswa!',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 5),
          Text('NIS: ${widget.nis}'),
          const SizedBox(height: 25),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: orange,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.school, color: Colors.white, size: 42),
                SizedBox(height: 15),
                Text(
                  'Reservasi Fasilitas Sekolah',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Pesan fasilitas sekolah dengan mudah dan praktis.',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Daftar Fasilitas',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),

          const SizedBox(height: 15),

          if (loadingFacilities)
            const Center(child: CircularProgressIndicator())
          else if (facilities.isEmpty)
            const Text('Belum ada fasilitas tersedia.')
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: facilities.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.25,
              ),
              itemBuilder: (context, index) {
                final facility = facilities[index];
                final name = facility['nama_fasilitas'].toString();

                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    setState(() {
                      selectedFacility = facility['id'].toString();
                      selectedFacilityName = name;
                      selectedIndex = 1;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          icons[index % icons.length],
                          color: orange,
                          size: 40,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

          const SizedBox(height: 25),

          CustomButton(
            text: 'BUAT RESERVASI',
            icon: Icons.add,
            onPressed: () {
              setState(() => selectedIndex = 1);
            },
          ),
        ],
      ),
    );
  }

  // PEMESANAN
  Widget bookingContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Form Reservasi',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 8),
          const Text('Isi data pemesanan fasilitas sekolah.'),
          const SizedBox(height: 25),

          const Text('Pilih Fasilitas'),
          const SizedBox(height: 10),

          if (loadingFacilities)
            const CircularProgressIndicator()
          else
            DropdownButtonFormField<String>(
              initialValue:
                  facilities.any((f) => f['id'].toString() == selectedFacility)
                  ? selectedFacility
                  : null,
              decoration: fieldDecoration(),
              hint: const Text('Pilih fasilitas'),
              items: facilities.map((facility) {
                return DropdownMenuItem<String>(
                  value: facility['id'].toString(),
                  child: Text(facility['nama_fasilitas'].toString()),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedFacility = value;
                    selectedFacilityName = facilities
                        .firstWhere(
                          (f) => f['id'].toString() == value,
                        )['nama_fasilitas']
                        .toString();
                  });
                }
              },
            ),

          const SizedBox(height: 20),

          const Text('Tanggal Reservasi'),
          const SizedBox(height: 10),

          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 55),
              foregroundColor: navy,
            ),
            icon: const Icon(Icons.calendar_month, color: orange),
            label: Text(
              selectedDate.isEmpty
                  ? 'Pilih Tanggal'
                  : selectedDate.split('-').reversed.join('/'),
            ),
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );

              if (date != null) {
                setState(() {
                  selectedDate =
                      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                });
              }
            },
          ),

          const SizedBox(height: 20),

          const Text('Jam Reservasi'),
          const SizedBox(height: 10),

          DropdownButtonFormField<String>(
            initialValue: selectedTime,
            decoration: fieldDecoration(),
            items:
                [
                  '07:00',
                  '08:00',
                  '09:00',
                  '10:00',
                  '13:00',
                  '14:00',
                  '15:00',
                ].map((time) {
                  return DropdownMenuItem(value: time, child: Text(time));
                }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => selectedTime = value);
              }
            },
          ),

          const SizedBox(height: 20),

          const Text('Tujuan Reservasi'),
          const SizedBox(height: 10),

          TextField(
            controller: purposeController,
            maxLines: 3,
            decoration: fieldDecoration().copyWith(
              hintText: 'Masukkan tujuan reservasi...',
              alignLabelWithHint: true,
            ),
          ),

          const SizedBox(height: 30),

          CustomButton(
            text: submitting ? 'MENYIMPAN...' : 'AJUKAN RESERVASI',
            icon: Icons.send,
            onPressed: submitting ? () {} : submitReservation,
          ),
        ],
      ),
    );
  }

  // RIWAYAT
  Widget historyContent() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Riwayat Reservasi',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 20),

          if (loadingReservations)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (reservations.isEmpty)
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.event_busy, size: 65, color: Colors.grey),
                    SizedBox(height: 12),
                    Text(
                      'Belum ada reservasi',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: reservations.length,
                itemBuilder: (context, index) {
                  final item = reservations[index];

                  final status = item['status'].toString();
                  final date = item['tanggal'].toString();
                  final time = item['waktu_mulai'].toString();

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(Icons.event_available, color: orange),
                      title: Text(item['nama_fasilitas'].toString()),
                      subtitle: Text(
                        '${date.split('-').reversed.join('/')} • ${time.substring(0, 5)}\n${item['keperluan']}',
                      ),
                      isThreeLine: true,
                      trailing: Text(
                        status,
                        style: const TextStyle(fontSize: 11, color: orange),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  // PROFIL
  Widget profileContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 50,
            backgroundColor: cream,
            child: Icon(Icons.person, size: 55, color: orange),
          ),
          const SizedBox(height: 20),
          const Text(
            'Profil Siswa',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 8),
          Text('NIS: ${widget.nis}'),
          const SizedBox(height: 30),
          const Text(
            'Reservasi Fasilitas Sekolah',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  InputDecoration fieldDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }
}
