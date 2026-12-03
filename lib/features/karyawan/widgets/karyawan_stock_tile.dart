import 'package:flutter/material.dart';

import '../dummy_data/karyawan_dummy.dart';
import '../theme/karyawan_theme.dart';
import 'karyawan_status_badge.dart';

class KaryawanStockTile extends StatelessWidget {
  const KaryawanStockTile({super.key, required this.item});

  final KaryawanStokItem item;

  @override
  Widget build(BuildContext context) {
    final isHabis = item.status == KaryawanStokStatus.habis;
    final badgeTone = isHabis
        ? KaryawanBadgeTone.danger
        : KaryawanBadgeTone.warning;
    final badgeLabel = isHabis ? 'Habis' : 'Menipis';

    return Container(
      constraints: const BoxConstraints(minHeight: 68),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.nama,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: KaryawanTextStyles.cardTitle,
                ),
                const SizedBox(height: 4),
                Text(
                  'Sisa ${item.sisa} ${item.satuan}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KaryawanTextStyles.label,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          KaryawanStatusBadge(label: badgeLabel, tone: badgeTone),
        ],
      ),
    );
  }
}
