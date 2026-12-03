import 'package:flutter/material.dart';

import '../theme/karyawan_theme.dart';

class KaryawanIconBox extends StatelessWidget {
  const KaryawanIconBox({
    super.key,
    required this.icon,
    this.background = KaryawanColors.warningBackground,
    this.color = KaryawanColors.primary,
    this.size = 44,
  });

  final IconData icon;
  final Color background;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(KaryawanRadius.iconBox),
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: color, size: 22),
    );
  }
}
