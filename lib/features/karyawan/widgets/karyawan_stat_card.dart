import 'package:flutter/material.dart';

import '../theme/karyawan_theme.dart';
import '../utils/karyawan_format.dart';
import 'karyawan_count_up.dart';
import 'karyawan_icon_box.dart';
import 'karyawan_pressable.dart';
import 'karyawan_status_badge.dart';

class KaryawanStatCard extends StatelessWidget {
  const KaryawanStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.badgeLabel,
    required this.badgeTone,
    this.onTap,
  });

  final String title;
  final int value;
  final IconData icon;
  final String badgeLabel;
  final KaryawanBadgeTone badgeTone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: KaryawanPressable(
        onTap: onTap,
        borderRadius: KaryawanRadius.card,
        child: Container(
          constraints: const BoxConstraints(minHeight: 168),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: KaryawanColors.card,
            borderRadius: BorderRadius.circular(KaryawanRadius.card),
            border: Border.all(color: KaryawanColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KaryawanIconBox(
                icon: icon,
                background: KaryawanColors.warningBackground,
              ),
              const SizedBox(height: 12),
              KaryawanCountUp(
                value: value,
                builder: (context, animatedValue) {
                  return Text(
                    KaryawanFormat.angka(animatedValue.round()),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KaryawanTextStyles.statistic,
                  );
                },
              ),
              const SizedBox(height: 4),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KaryawanTextStyles.label,
              ),
              const SizedBox(height: 8),
              KaryawanStatusBadge(label: badgeLabel, tone: badgeTone),
            ],
          ),
        ),
      ),
    );
  }
}
