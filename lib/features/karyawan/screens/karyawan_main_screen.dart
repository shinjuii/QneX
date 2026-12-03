import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/karyawan_theme.dart';
import '../utils/karyawan_navigation.dart';
import '../widgets/karyawan_bottom_nav.dart';
import 'karyawan_dashboard_screen.dart';
import 'karyawan_laporan_harian_screen.dart';
import 'karyawan_notifikasi_screen.dart';
import 'karyawan_profil_screen.dart';
import 'karyawan_tambah_stok_screen.dart';
import 'karyawan_transaksi_baru_screen.dart';

class KaryawanMainScreen extends StatefulWidget {
  const KaryawanMainScreen({super.key});

  @override
  State<KaryawanMainScreen> createState() => _KaryawanMainScreenState();
}

class _KaryawanMainScreenState extends State<KaryawanMainScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late final AnimationController _tabController;
  late final Animation<double> _tabFade;
  late final Animation<Offset> _tabOffset;
  final GlobalKey<KaryawanDashboardScreenState> _dashboardKey =
      GlobalKey<KaryawanDashboardScreenState>();
  final List<Widget> _tabs = [];

  @override
  void initState() {
    super.initState();
    _tabController = AnimationController(
      vsync: this,
      duration: KaryawanMotion.normal,
    );
    _tabFade = CurvedAnimation(
      parent: _tabController,
      curve: KaryawanMotion.enter,
    );
    _tabOffset = Tween<Offset>(
      begin: const Offset(0, 12 / 800),
      end: Offset.zero,
    ).animate(_tabFade);
    _tabController.forward();
    _tabs.addAll([
      KaryawanDashboardScreen(
        key: _dashboardKey,
        onOpenNotifikasi: _openNotifikasi,
        onOpenTransaksi: _openTransaksi,
        onOpenStok: _openTambahStok,
      ),
      const KaryawanTambahStokScreen(),
      const KaryawanLaporanHarianScreen(),
      const KaryawanProfilScreen(),
    ]);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _changeTab(int index) {
    if (index == _currentIndex) {
      if (index == 0) {
        _dashboardKey.currentState?.scrollToTop();
      }
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
    _tabController.forward(from: 0);
  }

  void _openNotifikasi() {
    Navigator.of(
      context,
    ).push(karyawanRoute(const KaryawanNotifikasiScreen())).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openTransaksi() {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup',
      barrierColor: KaryawanColors.title.withValues(alpha: 0.28),
      transitionDuration: KaryawanMotion.normal,
      pageBuilder: (context, animation, secondaryAnimation) {
        return const KaryawanTransaksiBaruScreen();
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final fade = CurvedAnimation(
          parent: animation,
          curve: KaryawanMotion.enter,
        );
        final offset = Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(fade);
        return FadeTransition(
          opacity: fade,
          child: SlideTransition(position: offset, child: child),
        );
      },
    );
  }

  void _openTambahStok() {
    _changeTab(1);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: KaryawanTheme.light,
      child: Scaffold(
        extendBody: true,
        body: FadeTransition(
          opacity: _tabFade,
          child: SlideTransition(
            position: _tabOffset,
            child: IndexedStack(index: _currentIndex, children: _tabs),
          ),
        ),
        bottomNavigationBar: KaryawanBottomNav(
          currentIndex: _currentIndex,
          onTap: _changeTab,
          onCartTap: _openTransaksi,
        ),
      ),
    );
  }
}
