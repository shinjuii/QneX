import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dummy_data/karyawan_dummy.dart';
import '../theme/karyawan_theme.dart'
    show
        KaryawanColors,
        KaryawanRadius,
        KaryawanTextStyles,
        KaryawanMotion,
        KaryawanTheme;
import '../utils/karyawan_format.dart';
import '../widgets/karyawan_bottom_nav.dart';
import '../widgets/karyawan_pressable.dart';

class KaryawanProfilScreen extends StatefulWidget {
  const KaryawanProfilScreen({super.key});

  @override
  State<KaryawanProfilScreen> createState() => KaryawanProfilScreenState();
}

class KaryawanProfilScreenState extends State<KaryawanProfilScreen>
    with TickerProviderStateMixin {
  bool _loading = true;
  late final AnimationController _entryController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: KaryawanMotion.normal,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _entryController,
      curve: KaryawanMotion.enter,
    );
    _slideAnimation =
        Tween<Offset>(
          begin: const Offset(0, 20 / 800),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _entryController,
            curve: KaryawanMotion.enter,
          ),
        );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(
        KaryawanMotion.duration(context, const Duration(milliseconds: 500)),
      );
      if (mounted) {
        setState(() => _loading = false);
        _entryController.forward();
      }
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  void _showLogoutDialog() {
    HapticFeedback.selectionClick();
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup',
      barrierColor: KaryawanColors.title.withValues(alpha: 0.28),
      transitionDuration: KaryawanMotion.normal,
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return Center(
          child: _KaryawanLogoutDialog(
            onCancel: () => Navigator.pop(dialogContext),
            onConfirm: () {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: const Text('Kamu telah keluar'),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: KaryawanColors.successAccent,
                    margin: const EdgeInsets.fromLTRB(20, 12, 20, 108),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                );
            },
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final fade = CurvedAnimation(
          parent: animation,
          curve: KaryawanMotion.enter,
        );
        final scale = Tween<double>(begin: 0.92, end: 1).animate(fade);
        return FadeTransition(
          opacity: fade,
          child: ScaleTransition(scale: scale, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: KaryawanTheme.light,
      child: Scaffold(
        backgroundColor: KaryawanColors.backgroundTop,
        extendBody: true,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [KaryawanColors.backgroundTop, KaryawanColors.background],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: _loading
                ? _buildSkeleton()
                : FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                              child: Column(
                                children: [
                                  _buildProfileHeader(),
                                  const SizedBox(height: 24),
                                  _buildStatsRow(),
                                  const SizedBox(height: 24),
                                  _buildShiftCard(),
                                  const SizedBox(height: 16),
                                  _buildStoreCard(),
                                  const SizedBox(height: 24),
                                  _buildQuickActions(),
                                  const SizedBox(height: 32),
                                ],
                              ),
                            ),
                          ),
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  20,
                                  0,
                                  20,
                                  24 +
                                      KaryawanBottomNav.stackHeight +
                                      MediaQuery.viewPaddingOf(context).bottom,
                                ),
                                child: _buildLogoutButton(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 112),
      children: const [
        _ProfileSkeletonItem(height: 96, width: double.infinity),
        SizedBox(height: 16),
        _ProfileSkeletonItem(height: 120, width: double.infinity),
        SizedBox(height: 16),
        _ProfileSkeletonItem(height: 120, width: double.infinity),
        SizedBox(height: 16),
        _ProfileSkeletonItem(height: 160, width: double.infinity),
        SizedBox(height: 32),
        _ProfileSkeletonItem(height: 56, width: double.infinity),
      ],
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: KaryawanColors.card,
        borderRadius: BorderRadius.circular(KaryawanRadius.hero),
        border: Border.all(color: KaryawanColors.border),
        boxShadow: [
          BoxShadow(
            color: KaryawanColors.title.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildAvatar(),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  KaryawanDummy.kasir,
                  style: KaryawanTextStyles.headline.copyWith(fontSize: 24),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: KaryawanColors.warningBackground,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Kasir',
                        style: KaryawanTextStyles.label.copyWith(
                          color: KaryawanColors.warningText,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: KaryawanColors.successBackground,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: KaryawanColors.successAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Online',
                            style: KaryawanTextStyles.label.copyWith(
                              color: KaryawanColors.successText,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildInfoChip(
                      Icons.storefront_rounded,
                      KaryawanDummy.toko,
                      KaryawanColors.primary,
                    ),
                    const SizedBox(width: 8),
                    _buildInfoChip(
                      Icons.schedule_rounded,
                      'Shift Pagi',
                      KaryawanColors.amber,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Stack(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [KaryawanColors.amber, KaryawanColors.primary],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: KaryawanColors.primary.withValues(alpha: 0.35),
                blurRadius: 20,
                spreadRadius: 2,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            _getInitials(KaryawanDummy.kasir),
            style: const TextStyle(
              color: KaryawanColors.title,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: KaryawanColors.successAccent,
              shape: BoxShape.circle,
              border: Border.all(color: KaryawanColors.card, width: 3),
            ),
          ),
        ),
      ],
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, 2).toUpperCase();
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: KaryawanTextStyles.label.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Transaksi\nHari Ini',
            KaryawanFormat.angka(KaryawanDummy.totalTransaksi),
            Icons.receipt_long_rounded,
            KaryawanColors.primary,
            KaryawanColors.primary.withValues(alpha: 0.1),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Total\nStok',
            KaryawanFormat.angka(KaryawanDummy.totalStok),
            Icons.inventory_2_rounded,
            KaryawanColors.amber,
            KaryawanColors.amber.withValues(alpha: 0.1),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Target\nPenjualan',
            '${KaryawanDummy.targetPenjualan}%',
            Icons.flag_rounded,
            KaryawanColors.successAccent,
            KaryawanColors.successBackground,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
    Color bgColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KaryawanColors.card,
        borderRadius: BorderRadius.circular(KaryawanRadius.card),
        border: Border.all(color: KaryawanColors.border),
        boxShadow: [
          BoxShadow(
            color: KaryawanColors.title.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: KaryawanTextStyles.statistic.copyWith(
              fontSize: 22,
              color: KaryawanColors.title,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: KaryawanTextStyles.label.copyWith(fontSize: 11, height: 1.3),
          ),
        ],
      ),
    );
  }

  Widget _buildShiftCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: KaryawanColors.card,
        borderRadius: BorderRadius.circular(KaryawanRadius.hero),
        border: Border.all(color: KaryawanColors.border),
        boxShadow: [
          BoxShadow(
            color: KaryawanColors.title.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: KaryawanColors.warningBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.schedule_rounded,
                  color: KaryawanColors.brownDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shift Hari Ini',
                      style: KaryawanTextStyles.cardTitle.copyWith(
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      KaryawanDummy.tanggalLaporan,
                      style: KaryawanTextStyles.label.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: KaryawanColors.successBackground,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: KaryawanColors.successAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Aktif',
                      style: KaryawanTextStyles.label.copyWith(
                        color: KaryawanColors.successText,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: KaryawanColors.backgroundTop,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: KaryawanColors.border),
            ),
            child: Row(
              children: [
                _buildShiftDetail(
                  'Mulai',
                  '08.00',
                  Icons.login_rounded,
                  KaryawanColors.primary,
                ),
                _buildVerticalDivider(),
                _buildShiftDetail(
                  'Selesai',
                  '16.00',
                  Icons.logout_rounded,
                  KaryawanColors.amber,
                ),
                _buildVerticalDivider(),
                _buildShiftDetail(
                  'Durasi',
                  '8 Jam',
                  Icons.timer_rounded,
                  KaryawanColors.successAccent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Expanded(
      child: Center(
        child: Container(width: 1, height: 32, color: KaryawanColors.border),
      ),
    );
  }

  Widget _buildShiftDetail(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: KaryawanTextStyles.cardTitle.copyWith(
              fontSize: 15,
              color: KaryawanColors.title,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: KaryawanTextStyles.label.copyWith(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildStoreCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: KaryawanColors.card,
        borderRadius: BorderRadius.circular(KaryawanRadius.hero),
        border: Border.all(color: KaryawanColors.border),
        boxShadow: [
          BoxShadow(
            color: KaryawanColors.title.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  KaryawanColors.primary.withValues(alpha: 0.2),
                  KaryawanColors.primary.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.storefront_rounded,
              color: KaryawanColors.primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Informasi Toko', style: KaryawanTextStyles.cardTitle),
                const SizedBox(height: 8),
                Text(
                  KaryawanDummy.toko,
                  style: KaryawanTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: KaryawanColors.muted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Jl. Mawar No. 12, Bandung',
                        style: KaryawanTextStyles.label.copyWith(fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.phone_outlined,
                      size: 14,
                      color: KaryawanColors.muted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '(022) 1234-5678',
                      style: KaryawanTextStyles.label.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      _QuickAction(
        'Edit Profil',
        Icons.person_outline_rounded,
        KaryawanColors.primary,
        () => _showComingSoon('Edit Profil'),
      ),
      _QuickAction(
        'Pengaturan',
        Icons.settings_outlined,
        KaryawanColors.amber,
        () => _showComingSoon('Pengaturan'),
      ),
      _QuickAction(
        'Bantuan',
        Icons.help_outline_rounded,
        KaryawanColors.successAccent,
        () => _showComingSoon('Bantuan'),
      ),
      _QuickAction(
        'Tentang',
        Icons.info_outline_rounded,
        KaryawanColors.primary.withValues(alpha: 0.7),
        () => _showAboutDialog(),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Aksi Cepat', style: KaryawanTextStyles.sectionTitle),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: KaryawanColors.card,
            borderRadius: BorderRadius.circular(KaryawanRadius.hero),
            border: Border.all(color: KaryawanColors.border),
            boxShadow: [
              BoxShadow(
                color: KaryawanColors.title.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                _QuickActionTile(action: actions[i]),
                if (i != actions.length - 1)
                  Divider(
                    height: 1,
                    indent: 56,
                    endIndent: 16,
                    color: KaryawanColors.border,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _showComingSoon(String feature) {
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$feature coming soon'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: KaryawanColors.title,
          margin: const EdgeInsets.fromLTRB(20, 12, 20, 108),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  void _showAboutDialog() {
    HapticFeedback.selectionClick();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: KaryawanColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KaryawanRadius.dialog),
        ),
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [KaryawanColors.amber, KaryawanColors.primary],
                ),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text(
                'QN',
                style: TextStyle(
                  color: KaryawanColors.title,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('QNEX Kasir', style: KaryawanTextStyles.headline),
            const SizedBox(height: 4),
            Text('Versi 1.0.0', style: KaryawanTextStyles.label),
            const SizedBox(height: 16),
            Text(
              'Aplikasi kasir modern untuk mempermudah transaksi harian.',
              textAlign: TextAlign.center,
              style: KaryawanTextStyles.body,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: KaryawanColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(KaryawanRadius.button),
              ),
            ),
            child: const Text(
              'Tutup',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return KaryawanPressable(
      onTap: _showLogoutDialog,
      borderRadius: KaryawanRadius.button,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              KaryawanColors.dangerAccent.withValues(alpha: 0.9),
              KaryawanColors.dangerText.withValues(alpha: 0.9),
            ],
          ),
          borderRadius: BorderRadius.circular(KaryawanRadius.button),
          boxShadow: [
            BoxShadow(
              color: KaryawanColors.dangerAccent.withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout_rounded, color: Colors.white, size: 22),
            const SizedBox(width: 10),
            Text(
              'Keluar dari Akun',
              style: KaryawanTextStyles.cardTitle.copyWith(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction {
  const _QuickAction(this.label, this.icon, this.color, this.onTap);
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.action});
  final _QuickAction action;

  @override
  Widget build(BuildContext context) {
    return KaryawanPressable(
      onTap: action.onTap,
      borderRadius: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: action.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(action.icon, color: action.color, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                action.label,
                style: KaryawanTextStyles.cardTitle.copyWith(fontSize: 15),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: KaryawanColors.muted,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _KaryawanLogoutDialog extends StatelessWidget {
  const _KaryawanLogoutDialog({
    required this.onCancel,
    required this.onConfirm,
  });

  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: MediaQuery.sizeOf(context).width - 40,
        constraints: const BoxConstraints(maxWidth: 360),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: KaryawanColors.card,
          borderRadius: BorderRadius.circular(KaryawanRadius.dialog),
          border: Border.all(color: KaryawanColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: KaryawanColors.dangerBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: KaryawanColors.dangerText,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Keluar dari Akun?',
                        style: KaryawanTextStyles.sectionTitle,
                      ),
                      Text(
                        'Kamu perlu masuk lagi untuk memakai kasir.',
                        style: KaryawanTextStyles.label,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: KaryawanPressable(
                    onTap: onCancel,
                    borderRadius: KaryawanRadius.button,
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          KaryawanRadius.button,
                        ),
                        border: Border.all(color: KaryawanColors.border),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Batal',
                        style: TextStyle(
                          color: KaryawanColors.secondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: KaryawanPressable(
                    onTap: onConfirm,
                    borderRadius: KaryawanRadius.button,
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            KaryawanColors.dangerAccent,
                            KaryawanColors.dangerText,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(
                          KaryawanRadius.button,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'Keluar',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileSkeletonItem extends StatelessWidget {
  const _ProfileSkeletonItem({required this.height, required this.width});
  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: KaryawanColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KaryawanColors.border),
      ),
    );
  }
}
