import 'package:flutter/material.dart';

import '../theme/karyawan_theme.dart';

enum KaryawanBadgeTone { success, warning, danger, neutral }

class KaryawanStatusBadge extends StatelessWidget {
  const KaryawanStatusBadge({
    super.key,
    required this.label,
    this.tone = KaryawanBadgeTone.neutral,
  });

  final String label;
  final KaryawanBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = switch (tone) {
      KaryawanBadgeTone.success => (
        KaryawanColors.successBackground,
        KaryawanColors.successText,
      ),
      KaryawanBadgeTone.warning => (
        KaryawanColors.warningBackground,
        KaryawanColors.warningText,
      ),
      KaryawanBadgeTone.danger => (
        KaryawanColors.dangerBackground,
        KaryawanColors.dangerText,
      ),
      KaryawanBadgeTone.neutral => (
        KaryawanColors.ownerHeaderGrey,
        KaryawanColors.secondary,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.$1,
        borderRadius: BorderRadius.circular(KaryawanRadius.badge),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: KaryawanTextStyles.badge.copyWith(color: colors.$2),
      ),
    );
  }
}
