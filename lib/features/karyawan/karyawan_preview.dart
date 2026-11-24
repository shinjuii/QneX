import 'package:flutter/material.dart';

import 'screens/karyawan_main_screen.dart';
import 'theme/karyawan_theme.dart';

void main() {
  runApp(const KaryawanPreviewApp());
}

class KaryawanPreviewApp extends StatelessWidget {
  const KaryawanPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: KaryawanTheme.light,
      home: const KaryawanMainScreen(),
    );
  }
}
