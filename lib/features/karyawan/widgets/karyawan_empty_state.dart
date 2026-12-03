import 'package:flutter/material.dart';

import '../theme/karyawan_theme.dart';
import 'karyawan_icon_box.dart';
import 'karyawan_primary_button.dart';

class KaryawanEmptyState extends StatelessWidget {
  const KaryawanEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: KaryawanSpacing.xl,
          vertical: KaryawanSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KaryawanIconBox(
              icon: icon,
              background: KaryawanColors.warningBackground,
              color: KaryawanColors.primary,
              size: 56,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: KaryawanTextStyles.cardTitle,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: KaryawanTextStyles.body.copyWith(
                color: KaryawanColors.secondary,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              KaryawanPrimaryButton(
                label: actionLabel!,
                onPressed: onAction!,
                expanded: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
