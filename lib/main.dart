import 'package:flutter/material.dart';

import 'pages/loading_page.dart';

void main() {
  runApp(const ReservasiApp());
}

class ReservasiApp extends StatelessWidget {
  const ReservasiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Reservasi Sekolah',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF28C28)),
        fontFamily: 'Roboto',
      ),
      home: const LoadingPage(),
    );
  }
}
