import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dummy_data/karyawan_dummy.dart';
import '../theme/karyawan_theme.dart';
import '../widgets/karyawan_empty_state.dart';
import '../widgets/karyawan_icon_box.dart';
import '../widgets/karyawan_pressable.dart';

enum KaryawanNotifikasiFilter { semua, belumDibaca }

class KaryawanNotifikasiScreen extends StatefulWidget {
  const KaryawanNotifikasiScreen({super.key});

  @override
  State<KaryawanNotifikasiScreen> createState() =>
      KaryawanNotifikasiScreenState();
}

class KaryawanNotifikasiScreenState extends State<KaryawanNotifikasiScreen>
    with SingleTickerProviderStateMixin {
  final List<KaryawanNotifItem> _items = List<KaryawanNotifItem>.generate(
    KaryawanDummy.notifikasi.length,
    (index) => KaryawanNotifItem(
      judul: KaryawanDummy.notifikasi[index].judul,
      isi: KaryawanDummy.notifikasi[index].isi,
      waktu: KaryawanDummy.notifikasi[index].waktu,
      belumDibaca: KaryawanDummy.statusNotifikasi[index],
      kategori: KaryawanDummy.notifikasi[index].kategori,
    ),
  );
  KaryawanNotifikasiFilter _filter = KaryawanNotifikasiFilter.semua;
  bool _loading = true;
  late final AnimationController _loadingController;

  @override
  void initState() {
    super.initState();
    _loadingController = AnimationController(
      vsync: this,
      duration: KaryawanMotion.normal,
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

  List<KaryawanNotifItem> get _filteredItems {
    if (_filter == KaryawanNotifikasiFilter.semua) return _items;
    return _items.where((item) => item.belumDibaca).toList();
  }

  void _markRead(int index) {
    if (!_items[index].belumDibaca) return;
    HapticFeedback.selectionClick();
    KaryawanDummy.statusNotifikasi[index] = false;
    setState(() {
      _items[index] = KaryawanNotifItem(
        judul: _items[index].judul,
        isi: _items[index].isi,
        waktu: _items[index].waktu,
        belumDibaca: false,
        kategori: _items[index].kategori,
      );
    });
  }

  void _markAllRead() {
    HapticFeedback.selectionClick();
    for (var i = 0; i < KaryawanDummy.statusNotifikasi.length; i++) {
      KaryawanDummy.statusNotifikasi[i] = false;
    }
    setState(() {
      for (var i = 0; i < _items.length; i++) {
        _items[i] = KaryawanNotifItem(
          judul: _items[i].judul,
          isi: _items[i].isi,
          waktu: _items[i].waktu,
          belumDibaca: false,
          kategori: _items[i].kategori,
        );
      }
    });
  }

  void _changeFilter(KaryawanNotifikasiFilter filter) {
    if (_filter == filter) return;
    HapticFeedback.selectionClick();
    setState(() => _filter = filter);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: KaryawanTheme.light,
      child: Scaffold(
        backgroundColor: KaryawanColors.backgroundTop,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: Padding(
            padding: const EdgeInsets.all(6),
            child: KaryawanPressable(
              onTap: () => Navigator.pop(context),
              borderRadius: 999,
              child: Container(
                decoration: const BoxDecoration(
                  color: KaryawanColors.card,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: KaryawanColors.title,
                ),
              ),
            ),
          ),
          title: Text('Notifikasi', style: KaryawanTextStyles.sectionTitle),
          actions: [
            TextButton(
              onPressed: _markAllRead,
              child: const Text(
                'Tandai semua dibaca',
                style: TextStyle(
                  color: KaryawanColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [KaryawanColors.backgroundTop, KaryawanColors.background],
            ),
          ),
          child: _loading
              ? ListView(
                  padding: const EdgeInsets.all(20),
                  children: const [
                    _KaryawanNotifSkeleton(),
                    SizedBox(height: 12),
                    _KaryawanNotifSkeleton(),
                    SizedBox(height: 12),
                    _KaryawanNotifSkeleton(),
                  ],
                )
              : _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    final items = _filteredItems;

    return AnimatedSwitcher(
      duration: KaryawanMotion.normal,
      switchInCurve: KaryawanMotion.enter,
      switchOutCurve: KaryawanMotion.exit,
      child: items.isEmpty
          ? const KeyedSubtree(
              key: ValueKey('empty-notif'),
              child: KaryawanEmptyState(
                icon: Icons.notifications_none_rounded,
                title: 'Semua sudah terbaca',
                message: 'Notifikasi baru akan muncul di sini.',
              ),
            )
          : KeyedSubtree(
              key: ValueKey(_filter),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  _buildFilters(),
                  const SizedBox(height: 16),
                  for (var i = 0; i < items.length; i++) ...[
                    _buildNotificationTile(items[i]),
                    if (i != items.length - 1) const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildFilters() {
    final width = (MediaQuery.sizeOf(context).width - 40 - 8) / 2;
    final selected = _filter == KaryawanNotifikasiFilter.semua ? 0 : 1;

    return SizedBox(
      height: 44,
      child: Stack(
        children: [
          AnimatedPositioned(
            duration: KaryawanMotion.normal,
            curve: KaryawanMotion.enter,
            left: selected * (width + 8),
            width: width,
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
              SizedBox(
                width: width,
                height: 44,
                child: KaryawanPressable(
                  onTap: () => _changeFilter(KaryawanNotifikasiFilter.semua),
                  borderRadius: KaryawanRadius.button,
                  haptic: false,
                  child: Center(
                    child: Text(
                      'Semua',
                      style: KaryawanTextStyles.label.copyWith(
                        color: _filter == KaryawanNotifikasiFilter.semua
                            ? Colors.white
                            : KaryawanColors.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: width,
                height: 44,
                child: KaryawanPressable(
                  onTap: () =>
                      _changeFilter(KaryawanNotifikasiFilter.belumDibaca),
                  borderRadius: KaryawanRadius.button,
                  haptic: false,
                  child: Center(
                    child: Text(
                      'Belum dibaca',
                      style: KaryawanTextStyles.label.copyWith(
                        color: _filter == KaryawanNotifikasiFilter.belumDibaca
                            ? Colors.white
                            : KaryawanColors.secondary,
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
    );
  }

  Widget _buildNotificationTile(KaryawanNotifItem item) {
    final originalIndex = _items.indexOf(item);
    final category = switch (item.kategori) {
      KaryawanNotifKategori.stok => (
        Icons.inventory_2_rounded,
        KaryawanColors.warningBackground,
        KaryawanColors.warningAccent,
      ),
      KaryawanNotifKategori.transaksi => (
        Icons.receipt_long_rounded,
        KaryawanColors.successBackground,
        KaryawanColors.successAccent,
      ),
      KaryawanNotifKategori.sistem => (
        Icons.settings_outlined,
        KaryawanColors.ownerHeaderGrey,
        KaryawanColors.neutralIcon,
      ),
    };

    return Dismissible(
      key: ValueKey(item),
      direction: DismissDirection.startToEnd,
      confirmDismiss: (direction) async {
        if (!item.belumDibaca) return false;
        _markRead(originalIndex);
        return false;
      },
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        decoration: BoxDecoration(
          color: KaryawanColors.successBackground,
          borderRadius: BorderRadius.circular(KaryawanRadius.card),
        ),
        child: const Icon(
          Icons.check_rounded,
          color: KaryawanColors.successText,
        ),
      ),
      child: AnimatedScale(
        scale: item.belumDibaca ? 1 : 0.985,
        duration: KaryawanMotion.normal,
        curve: KaryawanMotion.bidirectional,
        child: KaryawanPressable(
          onTap: () => _markRead(originalIndex),
          borderRadius: KaryawanRadius.card,
          child: Container(
            constraints: const BoxConstraints(minHeight: 112),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: KaryawanColors.card,
              borderRadius: BorderRadius.circular(KaryawanRadius.card),
              border: Border.all(color: KaryawanColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KaryawanIconBox(
                  icon: category.$1,
                  background: category.$2,
                  color: category.$3,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: KaryawanTextStyles.cardTitle,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.isi,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: KaryawanTextStyles.label,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.waktu,
                        style: KaryawanTextStyles.label.copyWith(
                          color: KaryawanColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedScale(
                  scale: item.belumDibaca ? 1 : 0,
                  duration: KaryawanMotion.normal,
                  curve: KaryawanMotion.bidirectional,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: KaryawanColors.primary,
                      shape: BoxShape.circle,
                    ),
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

class _KaryawanNotifSkeleton extends StatelessWidget {
  const _KaryawanNotifSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 112,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KaryawanColors.card,
        borderRadius: BorderRadius.circular(KaryawanRadius.card),
        border: Border.all(color: KaryawanColors.border),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: ColoredBox(color: KaryawanColors.ownerNavGrey),
          ),
        ],
      ),
    );
  }
}
