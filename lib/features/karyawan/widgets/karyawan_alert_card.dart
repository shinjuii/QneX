import 'package:flutter/material.dart';

import '../theme/karyawan_theme.dart';
import 'karyawan_icon_box.dart';
import 'karyawan_pressable.dart';

class KaryawanAlertCard extends StatelessWidget {
  const KaryawanAlertCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return KaryawanPressable(
      onTap: onTap,
      borderRadius: KaryawanRadius.card,
      child: Container(
        constraints: const BoxConstraints(minHeight: 88),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: KaryawanColors.dangerBackground,
          borderRadius: BorderRadius.circular(KaryawanRadius.card),
          border: Border.all(color: KaryawanColors.dangerBorder),
        ),
        child: Row(
          children: [
            const KaryawanIconBox(
              icon: Icons.warning_amber_rounded,
              background: KaryawanColors.card,
              color: KaryawanColors.dangerAccent,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: KaryawanTextStyles.cardTitle.copyWith(
                      color: KaryawanColors.dangerText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: KaryawanTextStyles.label.copyWith(
                      color: KaryawanColors.dangerText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: KaryawanColors.dangerAccent,
            ),
          ],
        ),
      ),
    );
  }
}
