import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/helpers.dart';
import '../screens/inventory_page.dart';
import '../screens/kasir_page.dart';
import '../screens/profile_page.dart';
import '../screens/weekly_report_page.dart';

/// Cara pakai di Scaffold mana pun:
///
/// Scaffold(
///   floatingActionButtonLocation: QnexCartFab.location,
///   floatingActionButton: const QnexCartFab(),   // otomatis membuka Kasir
///   bottomNavigationBar: QnexBottomBar(
///     currentIndex: 1,
///     onTap: (i) => qnexGoTo(context, i, self: 1),
///   ),
///   ...
/// )
///
/// Tab: 0 Home (dashboard), 1 Inventori, 3 Laporan, 4 Setting.
/// Angka 2 dipakai tombol keranjang di tengah (membuka Kasir).
/// currentIndex = -1 kalau halaman itu tidak termasuk tab mana pun.
class QnexBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const QnexBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: const Color(0xFFF3E3A8), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                for (final t in _leftTabs)
                  Expanded(
                    child: _NavItem(
                      tab: t,
                      active: currentIndex == t.index,
                      onTap: () => onTap(t.index),
                    ),
                  ),
                const SizedBox(width: 76), // ruang untuk tombol keranjang
                for (final t in _rightTabs)
                  Expanded(
                    child: _NavItem(
                      tab: t,
                      active: currentIndex == t.index,
                      onTap: () => onTap(t.index),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pindah antar tab. Home kembali ke dashboard, tab lain membuka halamannya
/// di atas dashboard (tombol Kembali selalu pulang ke dashboard).
/// [self] = tab milik halaman yang sedang tampil (tidak melakukan apa-apa
/// kalau tab itu ditekan lagi).
void qnexGoTo(BuildContext context, int index, {int? self}) {
  if (index == self) return;
  final nav = Navigator.of(context);

  Widget? page;
  switch (index) {
    case 0:
      nav.popUntil((r) => r.isFirst);
      return;
    case 1:
      page = const InventoryPage();
      break;
    case 3:
      page = const WeeklyReportPage();
      break;
    case 4:
      page = const ProfilePage();
      break;
  }
  if (page == null) return;
  nav.pushAndRemoveUntil(fadeRoute<void>(page), (r) => r.isFirst);
}

/// Tombol keranjang bulat di tengah bar. Kalau onPressed tidak diisi,
/// otomatis membuka halaman Kasir/POS.
class QnexCartFab extends StatelessWidget {
  final VoidCallback? onPressed;
  const QnexCartFab({super.key, this.onPressed});

  static const location = FloatingActionButtonLocation.centerDocked;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Ink(
        width: 66,
        height: 66,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFA63D), AppColors.orange],
          ),
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: [
            BoxShadow(
              color: AppColors.orange.withAlpha(110),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          splashColor: Colors.white.withAlpha(90),
          onTap: onPressed ??
              () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const KasirPage()),
                  ),
          child: const Icon(Icons.shopping_cart_outlined,
              color: Colors.white, size: 28),
        ),
      ),
    );
  }
}

class _Tab {
  final int index;
  final IconData icon;
  final String label;
  const _Tab(this.index, this.icon, this.label);
}

const _leftTabs = [
  _Tab(0, Icons.home_outlined, 'Home'),
  _Tab(1, Icons.inventory_2_outlined, 'Inventori'),
];
const _rightTabs = [
  _Tab(3, Icons.bar_chart_rounded, 'Laporan'),
  _Tab(4, Icons.settings_outlined, 'Setting'),
];

class _NavItem extends StatelessWidget {
  final _Tab tab;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.tab,
    required this.active,
    required this.onTap,
  });

  static const _activeColor = Color(0xFFEF5A1F);
  static const _idleColor = Color(0xFF6B6B73);

  @override
  Widget build(BuildContext context) {
    final color = active ? _activeColor : _idleColor;

    return Center(
      // Latar krem di belakang tab aktif + efek ripple saat ditekan
      child: Material(
        color: active ? const Color(0xFFFFF1D6) : Colors.transparent,
        animationDuration: const Duration(milliseconds: 250),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          splashColor: AppColors.orange.withAlpha(60),
          highlightColor: AppColors.orange.withAlpha(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: active ? 1.1 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  child: Icon(tab.icon, color: color, size: 24),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                    ),
                    child: Text(tab.label),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
