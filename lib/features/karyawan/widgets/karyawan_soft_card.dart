import 'package:flutter/material.dart';

import '../theme/karyawan_theme.dart';

class KaryawanSoftCard extends StatelessWidget {
  const KaryawanSoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = KaryawanRadius.card,
    this.color = KaryawanColors.card,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: KaryawanColors.border),
      ),
      child: child,
    );
  }
}
