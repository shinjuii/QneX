import 'package:flutter/material.dart';

import '../dummy_data/karyawan_dummy.dart';
import '../theme/karyawan_theme.dart';
import 'karyawan_icon_box.dart';
import 'karyawan_pressable.dart';
import 'karyawan_status_badge.dart';
import '../utils/karyawan_format.dart';

class KaryawanTransactionTile extends StatelessWidget {
  const KaryawanTransactionTile({
    super.key,
    required this.item,
    required this.onTap,
  });

  final KaryawanTransaksiItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final method = switch (item.metode) {
      KaryawanMetodePembayaran.tunai => ('Tunai', Icons.payments_rounded),
      KaryawanMetodePembayaran.qris => ('QRIS', Icons.qr_code_rounded),
      KaryawanMetodePembayaran.transfer => (
        'Transfer',
        Icons.account_balance_rounded,
      ),
    };

    return KaryawanPressable(
      onTap: onTap,
      borderRadius: KaryawanRadius.card,
      child: Container(
        constraints: const BoxConstraints(minHeight: 84),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: KaryawanColors.card,
          borderRadius: BorderRadius.circular(KaryawanRadius.card),
          border: Border.all(color: KaryawanColors.border),
        ),
        child: Row(
          children: [
            KaryawanIconBox(
              icon: method.$2,
              background: KaryawanColors.warningBackground,
              color: KaryawanColors.primary,
              size: 44,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.nomor,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KaryawanTextStyles.cardTitle,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.jam}  $methodText',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KaryawanTextStyles.label,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  KaryawanFormat.rupiah(item.nominal),
                  style: KaryawanTextStyles.cardTitle,
                ),
                const SizedBox(height: 6),
                const KaryawanStatusBadge(
                  label: 'Berhasil',
                  tone: KaryawanBadgeTone.success,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String get methodText => switch (item.metode) {
    KaryawanMetodePembayaran.tunai => 'Tunai',
    KaryawanMetodePembayaran.qris => 'QRIS',
    KaryawanMetodePembayaran.transfer => 'Transfer',
  };
}
