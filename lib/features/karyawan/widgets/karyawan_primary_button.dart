import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/karyawan_theme.dart';
import 'karyawan_pressable.dart';

class KaryawanPrimaryButton extends StatelessWidget {
  const KaryawanPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final child = Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [KaryawanColors.primaryLight, KaryawanColors.primary],
        ),
        borderRadius: BorderRadius.circular(KaryawanRadius.button),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: KaryawanColors.white, size: 20),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KaryawanTextStyles.cardTitle.copyWith(
                color: KaryawanColors.white,
              ),
            ),
          ),
        ],
      ),
    );

    return KaryawanPressable(
      onTap: () {
        HapticFeedback.lightImpact();
        onPressed();
      },
      borderRadius: KaryawanRadius.button,
      haptic: false,
      child: expanded ? SizedBox(width: double.infinity, child: child) : child,
    );
  }
}
