import 'package:flutter/material.dart';

import '../theme/karyawan_theme.dart';
import 'karyawan_pressable.dart';

class KaryawanOutlineButton extends StatelessWidget {
  const KaryawanOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return KaryawanPressable(
      onTap: onPressed,
      borderRadius: KaryawanRadius.button,
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          color: KaryawanColors.card,
          borderRadius: BorderRadius.circular(KaryawanRadius.button),
          border: Border.all(color: KaryawanColors.amber),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: KaryawanColors.brownDark, size: 20),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: KaryawanTextStyles.cardTitle.copyWith(
                color: KaryawanColors.brownDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
