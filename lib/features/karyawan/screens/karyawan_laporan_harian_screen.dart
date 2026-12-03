import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dummy_data/karyawan_dummy.dart';
import '../theme/karyawan_theme.dart';
import '../utils/karyawan_format.dart';
import '../widgets/karyawan_count_up.dart';
import '../widgets/karyawan_detail_sheet.dart';
import '../widgets/karyawan_empty_state.dart';
import '../widgets/karyawan_pressable.dart';
import '../widgets/karyawan_transaction_tile.dart';

enum KaryawanLaporanFilter { semua, tunai, qris, transfer }

class KaryawanLaporanHarianScreen extends StatefulWidget {
  const KaryawanLaporanHarianScreen({super.key});

  @override
  State<KaryawanLaporanHarianScreen> createState() =>
      KaryawanLaporanHarianScreenState();
}

class KaryawanLaporanHarianScreenState
    extends State<KaryawanLaporanHarianScreen>
    with SingleTickerProviderStateMixin {
  KaryawanLaporanFilter _filter = KaryawanLaporanFilter.semua;
  bool _loading = true;
  late final AnimationController _loadingController;
  late final Animation<double> _loadingFade;

  @override
  void initState() {
    super.initState();
    _loadingController = AnimationController(
      vsync: this,
      duration: KaryawanMotion.normal,
    );
    _loadingFade = CurvedAnimation(
      parent: _loadingController,
      curve: KaryawanMotion.enter,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(
        KaryawanMotion.duration(context, const Duration(milliseconds: 600)),
      ); // simulasi tampilan
      if (mounted) {
        setState(() => _loading = false);
        _loadingController.forward();
      }
    });
  }

  @override
  void dispose() {
    _loadingController.dispose();
    super.dispose();
  }

  List<KaryawanTransaksiItem> get _filteredTransactions {
    if (_filter == KaryawanLaporanFilter.semua) {
      return KaryawanDummy.transaksi;
    }

    final method = switch (_filter) {
      KaryawanLaporanFilter.tunai => KaryawanMetodePembayaran.tunai,
      KaryawanLaporanFilter.qris => KaryawanMetodePembayaran.qris,
      KaryawanLaporanFilter.transfer => KaryawanMetodePembayaran.transfer,
      KaryawanLaporanFilter.semua => null,
    };

    return KaryawanDummy.transaksi
        .where((item) => item.metode == method)
        .toList();
  }

  int get _total {
    return _filteredTransactions.fold(0, (total, item) => total + item.nominal);
  }

  int get _average {
    if (_filteredTransactions.isEmpty) return 0;
    return (_total / _filteredTransactions.length).round();
  }

  String _filterLabel(KaryawanLaporanFilter filter) {
    return switch (filter) {
      KaryawanLaporanFilter.semua => 'Semua',
      KaryawanLaporanFilter.tunai => 'Tunai',
      KaryawanLaporanFilter.qris => 'QRIS',
      KaryawanLaporanFilter.transfer => 'Transfer',
    };
  }

  void _changeFilter(KaryawanLaporanFilter filter) {
    if (_filter == filter) return;
    HapticFeedback.selectionClick();
    setState(() => _filter = filter);
  }

  void _showDetail(KaryawanTransaksiItem transaction) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: KaryawanColors.title.withValues(alpha: 0.24),
      builder: (context) => ScaleTransition(
        scale: Tween<double>(begin: 0.95, end: 1).animate(
          CurvedAnimation(
            parent:
                ModalRoute.of(context)?.animation ??
                const AlwaysStoppedAnimation(1),
            curve: KaryawanMotion.enter,
          ),
        ),
        child: FadeTransition(
          opacity:
              ModalRoute.of(context)?.animation ??
              const AlwaysStoppedAnimation(1),
          child: KaryawanDetailSheet(transaction: transaction),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
            ? const _KaryawanLaporanSkeleton()
            : FadeTransition(
                opacity: _loadingFade,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
                  children: [
                    Text(
                      'Laporan hari ini',
                      style: KaryawanTextStyles.headline,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      KaryawanDummy.tanggalLaporan,
                      style: KaryawanTextStyles.label,
                    ),
                    const SizedBox(height: 16),
                    _buildTotalCard(),
                    const SizedBox(height: 16),
                    _buildFilters(),
                    const SizedBox(height: 20),
                    _buildTransactionList(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildTotalCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [KaryawanColors.primary, KaryawanColors.brownDark],
        ),
        borderRadius: BorderRadius.circular(KaryawanRadius.hero),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total pemasukan',
            style: KaryawanTextStyles.body.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          KaryawanCountUp(
            value: _total,
            builder: (context, value) => Text(
              KaryawanFormat.rupiah(value.round()),
              style: KaryawanTextStyles.headline.copyWith(
                color: Colors.white,
                fontSize: 28,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMiniStat(
                  'Transaksi',
                  KaryawanFormat.angka(_filteredTransactions.length),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMiniStat(
                  'Rata-rata per transaksi',
                  KaryawanFormat.rupiah(_average),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value) {
    return Container(
      height: 72,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: KaryawanTextStyles.label.copyWith(
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: KaryawanTextStyles.cardTitle.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final filters = KaryawanLaporanFilter.values;
    final selectedIndex = filters.indexOf(_filter);

    return SizedBox(
      height: 44,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 8.0;
          final itemWidth =
              (constraints.maxWidth - gap * (filters.length - 1)) /
              filters.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: KaryawanMotion.normal,
                curve: KaryawanMotion.enter,
                left: selectedIndex * (itemWidth + gap),
                width: itemWidth,
                height: 44,
                child: Container(
                  decoration: BoxDecoration(
                    color: KaryawanColors.primary,
                    borderRadius: BorderRadius.circular(KaryawanRadius.button),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < filters.length; i++) ...[
                    SizedBox(
                      width: itemWidth,
                      height: 44,
                      child: KaryawanPressable(
                        onTap: () => _changeFilter(filters[i]),
                        borderRadius: KaryawanRadius.button,
                        haptic: false,
                        child: Center(
                          child: Text(
                            _filterLabel(filters[i]),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KaryawanTextStyles.label.copyWith(
                              color: _filter == filters[i]
                                  ? Colors.white
                                  : KaryawanColors.secondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (i != filters.length - 1) const SizedBox(width: gap),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTransactionList() {
    final transactions = _filteredTransactions;

    if (transactions.isEmpty) {
      return const SizedBox(
        height: 320,
        child: KaryawanEmptyState(
          icon: Icons.receipt_long_rounded,
          title: 'Belum ada transaksi',
          message: 'Transaksi pertamamu hari ini akan muncul di sini.',
        ),
      );
    }

    final sections = <KaryawanSesi, List<KaryawanTransaksiItem>>{};
    for (final transaction in transactions) {
      sections.putIfAbsent(transaction.sesi, () => []).add(transaction);
    }

    return AnimatedSwitcher(
      duration: KaryawanMotion.normal,
      switchInCurve: KaryawanMotion.enter,
      switchOutCurve: KaryawanMotion.exit,
      child: Column(
        key: ValueKey(_filter),
        children: [
          for (final entry in sections.entries) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Text(switch (entry.key) {
                KaryawanSesi.pagi => 'Pagi',
                KaryawanSesi.siang => 'Siang',
                KaryawanSesi.sore => 'Sore',
              }, style: KaryawanTextStyles.sectionTitle),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < entry.value.length; i++) ...[
              KaryawanTransactionTile(
                item: entry.value[i],
                onTap: () => _showDetail(entry.value[i]),
              ),
              if (i != entry.value.length - 1) const SizedBox(height: 8),
            ],
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

class _KaryawanLaporanSkeleton extends StatelessWidget {
  const _KaryawanLaporanSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
      children: const [SizedBox(width: 180, height: 26, child: Text(''))],
    );
  }
}
