import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/karyawan_theme.dart';
import 'karyawan_pressable.dart';

class KaryawanBottomNav extends StatelessWidget {
  const KaryawanBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onCartTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onCartTap;

  static const double barHeight = 68.0;
  static const double buttonDiameter = 56.0;
  static const double buttonRadius = buttonDiameter / 2;
  static const double centerProtrusion = 14.0;
  static const double borderWidth = 3.0;
  static const double iconSize = 24.0;
  static const double labelBottom = 10.0;
  static const double buttonBottom =
      barHeight - centerProtrusion - buttonRadius;
  static const double stackHeight = barHeight + centerProtrusion;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: stackHeight,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          Container(
            height: barHeight,
            decoration: const BoxDecoration(
              color: KaryawanColors.amber,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(KaryawanRadius.bottomBar),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _KaryawanNavItem(
                    icon: Icons.home_rounded,
                    activeIcon: Icons.home_rounded,
                    label: 'Beranda',
                    active: currentIndex == 0,
                    onTap: () => onTap(0),
                  ),
                ),
                Expanded(
                  child: _KaryawanNavItem(
                    icon: Icons.inventory_2_outlined,
                    activeIcon: Icons.inventory_2_rounded,
                    label: 'Stok',
                    active: currentIndex == 1,
                    onTap: () => onTap(1),
                  ),
                ),
                const Expanded(child: SizedBox()),
                Expanded(
                  child: _KaryawanNavItem(
                    icon: Icons.bar_chart_outlined,
                    activeIcon: Icons.bar_chart_rounded,
                    label: 'Laporan',
                    active: currentIndex == 2,
                    onTap: () => onTap(2),
                  ),
                ),
                Expanded(
                  child: _KaryawanNavItem(
                    icon: Icons.person_outline_rounded,
                    activeIcon: Icons.person_rounded,
                    label: 'Akun',
                    active: currentIndex == 3,
                    onTap: () => onTap(3),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: buttonBottom,
            child: KaryawanPressable(
              onTap: onCartTap,
              borderRadius: 999,
              child: Container(
                width: buttonDiameter,
                height: buttonDiameter,
                decoration: BoxDecoration(
                  color: KaryawanColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: KaryawanColors.white,
                    width: borderWidth,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.shopping_basket_rounded,
                  color: KaryawanColors.white,
                  size: iconSize,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: labelBottom,
            left: 0,
            right: 0,
            child: Text(
              'Kasir',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: KaryawanColors.title,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KaryawanNavItem extends StatelessWidget {
  const _KaryawanNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return KaryawanPressable(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      borderRadius: 18,
      haptic: false,
      child: SizedBox(
        height: KaryawanBottomNav.barHeight,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            AnimatedPositioned(
              duration: KaryawanMotion.normal,
              curve: KaryawanMotion.bidirectional,
              top: 6,
              width: active ? 52 : 44,
              height: active ? 30 : 28,
              child: AnimatedContainer(
                duration: KaryawanMotion.normal,
                curve: KaryawanMotion.bidirectional,
                decoration: BoxDecoration(
                  color: active
                      ? KaryawanColors.white.withValues(alpha: 0.52)
                      : KaryawanColors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Positioned(
              top: 10,
              child: AnimatedSwitcher(
                duration: KaryawanMotion.normal,
                switchInCurve: KaryawanMotion.enter,
                switchOutCurve: KaryawanMotion.exit,
                child: Icon(
                  active ? activeIcon : icon,
                  key: ValueKey(active),
                  size: 23,
                  color: active ? KaryawanColors.title : KaryawanColors.brown,
                ),
              ),
            ),
            Positioned(
              bottom: KaryawanBottomNav.labelBottom,
              child: AnimatedDefaultTextStyle(
                duration: KaryawanMotion.normal,
                curve: KaryawanMotion.bidirectional,
                style: TextStyle(
                  color: active ? KaryawanColors.title : KaryawanColors.brown,
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                ),
                child: Text(label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
