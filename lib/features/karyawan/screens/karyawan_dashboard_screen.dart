import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dummy_data/karyawan_dummy.dart';
import '../theme/karyawan_theme.dart';
import '../widgets/karyawan_alert_card.dart';
import '../widgets/karyawan_hero_card.dart';
import '../widgets/karyawan_primary_button.dart';
import '../widgets/karyawan_outline_button.dart';
import '../widgets/karyawan_pressable.dart';
import '../widgets/karyawan_soft_card.dart';
import '../widgets/karyawan_skeleton.dart';
import '../widgets/karyawan_stat_card.dart';
import '../widgets/karyawan_status_badge.dart';
import '../widgets/karyawan_stock_tile.dart';
import '../widgets/karyawan_target_card.dart';

class KaryawanDashboardScreen extends StatefulWidget {
  const KaryawanDashboardScreen({
    super.key,
    required this.onOpenNotifikasi,
    required this.onOpenTransaksi,
    required this.onOpenStok,
  });

  final VoidCallback onOpenNotifikasi;
  final VoidCallback onOpenTransaksi;
  final VoidCallback onOpenStok;

  @override
  State<KaryawanDashboardScreen> createState() =>
      KaryawanDashboardScreenState();
}

class KaryawanDashboardScreenState extends State<KaryawanDashboardScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late final AnimationController _entryController;
  bool _headerScrolled = false;
  bool _bellAnimated = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(
        KaryawanMotion.duration(context, const Duration(milliseconds: 600)),
      ); // simulasi tampilan
      if (!mounted) return;
      setState(() => _loading = false);
      _entryController.forward();
      if (KaryawanDummy.notifikasiBelumDibaca > 0 && !_bellAnimated) {
        _bellAnimated = true;
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final scrolled = _scrollController.offset > 32;
    if (scrolled != _headerScrolled) {
      setState(() => _headerScrolled = scrolled);
    }
  }

  void scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: KaryawanMotion.normal,
      curve: KaryawanMotion.enter,
    );
  }

  Future<void> _refresh() async {
    HapticFeedback.selectionClick();
    await Future<void>.delayed(
      KaryawanMotion.duration(context, const Duration(milliseconds: 800)),
    ); // simulasi tampilan
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [KaryawanColors.backgroundTop, KaryawanColors.background],
          ),
        ),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
          children: const [
            KaryawanSkeleton(width: double.infinity, height: 44),
            SizedBox(height: 16),
            KaryawanSkeleton(width: 220, height: 24),
            SizedBox(height: 16),
            KaryawanSkeleton(width: double.infinity, height: 166),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: KaryawanSkeleton(height: 168)),
                SizedBox(width: 12),
                Expanded(child: KaryawanSkeleton(height: 168)),
              ],
            ),
            SizedBox(height: 16),
            KaryawanSkeleton(width: double.infinity, height: 132),
            SizedBox(height: 16),
            KaryawanSkeleton(width: double.infinity, height: 52),
          ],
        ),
      );
    }

    final blocks = <Widget>[
      _buildHeader(context),
      const SizedBox(height: 16),
      _buildGreeting(),
      const SizedBox(height: 16),
      KaryawanHeroCard(
        title: 'Shift pagi kamu berjalan lancar',
        subtitle: '37 transaksi sudah masuk sejak 08.00',
        buttonLabel: 'Buka Kasir',
        onPressed: widget.onOpenTransaksi,
      ),
      const SizedBox(height: 16),
      _buildStats(),
      const SizedBox(height: 16),
      const KaryawanTargetCard(percent: KaryawanDummy.targetPenjualan),
      const SizedBox(height: 16),
      _buildActions(),
      const SizedBox(height: 24),
      _buildRestock(),
      const SizedBox(height: 32),
    ];

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [KaryawanColors.backgroundTop, KaryawanColors.background],
        ),
      ),
      child: RefreshIndicator(
        color: KaryawanColors.primary,
        onRefresh: _refresh,
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 112),
          children: [
            for (var i = 0; i < blocks.length; i++)
              AnimatedBuilder(
                animation: _entryController,
                builder: (context, child) {
                  final delay = i * KaryawanMotion.stagger.inMilliseconds / 500;
                  final interval = Interval(
                    delay.clamp(0.0, 0.84),
                    (0.5 + delay).clamp(0.5, 1.0),
                    curve: KaryawanMotion.enter,
                  );
                  final progress = interval.transform(_entryController.value);
                  return FadeTransition(
                    opacity: AlwaysStoppedAnimation(progress),
                    child: Transform.translate(
                      offset: Offset(0, 12 * (1 - progress)),
                      child: child,
                    ),
                  );
                },
                child: blocks[i],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return AnimatedContainer(
      duration: KaryawanMotion.normal,
      curve: KaryawanMotion.bidirectional,
      padding: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: _headerScrolled ? KaryawanColors.border : Colors.transparent,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: KaryawanColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: const Text(
              'Q',
              style: TextStyle(
                color: KaryawanColors.title,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'QNEX',
            style: KaryawanTextStyles.sectionTitle.copyWith(fontSize: 18),
          ),
          const Spacer(),
          KaryawanPressable(
            onTap: widget.onOpenNotifikasi,
            borderRadius: 999,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: KaryawanColors.card,
                shape: BoxShape.circle,
                border: Border.all(color: KaryawanColors.border),
              ),
              alignment: Alignment.center,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    color: KaryawanColors.title,
                    size: 22,
                  ),
                  if (KaryawanDummy.notifikasiBelumDibaca > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: KaryawanColors.dangerAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGreeting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Halo, ${KaryawanDummy.kasir}',
          style: KaryawanTextStyles.label.copyWith(
            color: KaryawanColors.brown,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text('Semangat melayani hari ini!', style: KaryawanTextStyles.headline),
      ],
    );
  }

  Widget _buildStats() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: KaryawanStatCard(
              title: 'Total stok',
              value: KaryawanDummy.totalStok,
              icon: Icons.inventory_2_rounded,
              badgeLabel: '4 barang menipis',
              badgeTone: KaryawanBadgeTone.warning,
              onTap: widget.onOpenStok,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: KaryawanStatCard(
              title: 'Transaksi hari ini',
              value: KaryawanDummy.totalTransaksi,
              icon: Icons.receipt_long_rounded,
              badgeLabel: 'Naik 12% dari kemarin',
              badgeTone: KaryawanBadgeTone.success,
              onTap: widget.onOpenTransaksi,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Column(
      children: [
        KaryawanPrimaryButton(
          label: 'Transaksi Baru',
          icon: Icons.shopping_basket_rounded,
          onPressed: widget.onOpenTransaksi,
        ),
        const SizedBox(height: 12),
        KaryawanOutlineButton(
          label: 'Tambah Stok Masuk',
          icon: Icons.add_box_rounded,
          onPressed: widget.onOpenStok,
        ),
      ],
    );
  }

  Widget _buildRestock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Perlu restock',
                style: KaryawanTextStyles.sectionTitle,
              ),
            ),
            KaryawanPressable(
              onTap: widget.onOpenStok,
              borderRadius: 12,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                child: Text(
                  'Lihat stok',
                  style: TextStyle(
                    color: KaryawanColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        KaryawanAlertCard(
          title: '4 barang perlu restock',
          subtitle: 'Tambah stok sebelum kehabisan',
          onTap: widget.onOpenStok,
        ),
        const SizedBox(height: 12),
        KaryawanSoftCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < KaryawanDummy.stokMenipis.length; i++) ...[
                KaryawanStockTile(item: KaryawanDummy.stokMenipis[i]),
                if (i != KaryawanDummy.stokMenipis.length - 1)
                  const Divider(
                    height: 1,
                    indent: 16,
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
}
