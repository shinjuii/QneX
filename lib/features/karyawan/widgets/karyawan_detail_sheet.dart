import 'package:flutter/material.dart';

import '../dummy_data/karyawan_dummy.dart';
import '../theme/karyawan_theme.dart';
import '../utils/karyawan_format.dart';
import 'karyawan_status_badge.dart';

class KaryawanDetailSheet extends StatelessWidget {
  const KaryawanDetailSheet({super.key, required this.transaction});

  final KaryawanTransaksiItem transaction;

  @override
  Widget build(BuildContext context) {
    final method = switch (transaction.metode) {
      KaryawanMetodePembayaran.tunai => 'Tunai',
      KaryawanMetodePembayaran.qris => 'QRIS',
      KaryawanMetodePembayaran.transfer => 'Transfer',
    };

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      decoration: const BoxDecoration(
        color: KaryawanColors.card,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KaryawanRadius.bottomSheet),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: KaryawanColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Detail struk',
                      style: KaryawanTextStyles.sectionTitle,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    tooltip: 'Tutup',
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(transaction.nomor, style: KaryawanTextStyles.headline),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(transaction.jam, style: KaryawanTextStyles.label),
                  const SizedBox(width: 12),
                  const KaryawanStatusBadge(
                    label: 'Berhasil',
                    tone: KaryawanBadgeTone.success,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...KaryawanDummy.detailStruk.map(
                (line) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(line.nama, style: KaryawanTextStyles.body),
                      ),
                      Text(
                        '${line.jumlah} x ${KaryawanFormat.rupiah(line.harga)}',
                        style: KaryawanTextStyles.label,
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 24, color: KaryawanColors.border),
              Row(
                children: [
                  Text('Metode', style: KaryawanTextStyles.label),
                  const Spacer(),
                  Text(method, style: KaryawanTextStyles.cardTitle),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('Total', style: KaryawanTextStyles.cardTitle),
                  const Spacer(),
                  Text(
                    KaryawanFormat.rupiah(transaction.nominal),
                    style: KaryawanTextStyles.sectionTitle,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
