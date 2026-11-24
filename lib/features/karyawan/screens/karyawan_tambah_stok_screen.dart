import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dummy_data/karyawan_dummy.dart';
import '../theme/karyawan_theme.dart';
import '../widgets/karyawan_icon_box.dart';
import '../widgets/karyawan_pressable.dart';
import '../widgets/karyawan_soft_card.dart';
import '../widgets/karyawan_status_badge.dart';
import '../widgets/karyawan_stock_tile.dart';

class KaryawanTambahStokScreen extends StatefulWidget {
  const KaryawanTambahStokScreen({super.key});

  @override
  State<KaryawanTambahStokScreen> createState() =>
      KaryawanTambahStokScreenState();
}

class KaryawanTambahStokScreenState extends State<KaryawanTambahStokScreen>
    with TickerProviderStateMixin {
  KaryawanStokItem? _selected;
  int _quantity = 1;
  final TextEditingController _noteController = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _saved = false;
  String? _error;
  late final AnimationController _loadingController;
  late final AnimationController _errorController;
  late final Animation<double> _errorAnimation;

  @override
  void initState() {
    super.initState();
    _loadingController = AnimationController(
      vsync: this,
      duration: KaryawanMotion.normal,
    );
    _errorController = AnimationController(
      vsync: this,
      duration: KaryawanMotion.fast,
      lowerBound: 0,
      upperBound: 1,
    );
    _errorAnimation = CurvedAnimation(
      parent: _errorController,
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
    _noteController.dispose();
    _loadingController.dispose();
    _errorController.dispose();
    super.dispose();
  }

  void _openItemPicker() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: KaryawanColors.title.withValues(alpha: 0.24),
      builder: (sheetContext) {
        return _KaryawanBarangPicker(
          onSelected: (item) {
            Navigator.pop(sheetContext);
            setState(() {
              _selected = item;
              _error = null;
            });
          },
        );
      },
    );
  }

  void _changeQuantity(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      _quantity = (_quantity + delta).clamp(1, 9999);
      if (_quantity > 0) _error = null;
    });
  }

  Future<void> _save() async {
    if (_saving) return;

    if (_selected == null) {
      _showError('Pilih barang dulu');
      return;
    }
    if (_quantity < 1) {
      _showError('Jumlah minimal 1');
      return;
    }

    setState(() {
      _saving = true;
      _saved = false;
      _error = null;
    });
    await Future<void>.delayed(
      KaryawanMotion.duration(context, const Duration(milliseconds: 600)),
    ); // simulasi tampilan
    if (!mounted) return;

    setState(() {
      _saving = false;
      _saved = true;
    });
    await Future<void>.delayed(
      KaryawanMotion.duration(context, const Duration(milliseconds: 700)),
    ); // simulasi tampilan
    if (!mounted) return;

    setState(() {
      _saved = false;
      _selected = null;
      _quantity = 1;
      _noteController.clear();
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Stok berhasil ditambahkan'),
          backgroundColor: KaryawanColors.successAccent,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(20, 12, 20, 108),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  void _showError(String message) {
    HapticFeedback.lightImpact();
    setState(() => _error = message);
    _errorController.forward(from: 0);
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
            ? ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
                children: const [
                  SizedBox(
                    width: 220,
                    height: 26,
                    child: ColoredBox(color: KaryawanColors.ownerNavGrey),
                  ),
                  SizedBox(height: 16),
                  SizedBox(
                    height: 300,
                    child: ColoredBox(color: KaryawanColors.card),
                  ),
                ],
              )
            : FadeTransition(
                opacity: _loadingController,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
                  children: [
                    Text(
                      'Tambah stok masuk',
                      style: KaryawanTextStyles.headline,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Catat barang yang baru datang.',
                      style: KaryawanTextStyles.label,
                    ),
                    const SizedBox(height: 16),
                    _buildForm(),
                    const SizedBox(height: 24),
                    Text(
                      'Perlu restock',
                      style: KaryawanTextStyles.sectionTitle,
                    ),
                    const SizedBox(height: 12),
                    KaryawanSoftCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (
                            var i = 0;
                            i < KaryawanDummy.stokMenipis.length;
                            i++
                          ) ...[
                            KaryawanStockTile(
                              item: KaryawanDummy.stokMenipis[i],
                            ),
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
                ),
              ),
      ),
    );
  }

  Widget _buildForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KaryawanColors.card,
        borderRadius: BorderRadius.circular(KaryawanRadius.card),
        border: Border.all(
          color: _error == null
              ? KaryawanColors.border
              : KaryawanColors.dangerBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Barang', style: KaryawanTextStyles.cardTitle),
          const SizedBox(height: 8),
          KaryawanPressable(
            onTap: _openItemPicker,
            borderRadius: KaryawanRadius.button,
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(KaryawanRadius.button),
                border: Border.all(color: KaryawanColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _selected?.nama ?? 'Pilih barang',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KaryawanTextStyles.body.copyWith(
                        color: _selected == null
                            ? KaryawanColors.muted
                            : KaryawanColors.title,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: KaryawanColors.secondary,
                  ),
                ],
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            FadeTransition(
              opacity: _errorAnimation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.18),
                  end: Offset.zero,
                ).animate(_errorAnimation),
                child: Text(
                  _error!,
                  style: KaryawanTextStyles.label.copyWith(
                    color: KaryawanColors.dangerText,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text('Jumlah', style: KaryawanTextStyles.cardTitle),
          const SizedBox(height: 8),
          Row(
            children: [
              _KaryawanHoldButton(
                icon: Icons.remove_rounded,
                onChanged: () => _changeQuantity(-1),
              ),
              Expanded(
                child: Center(
                  child: AnimatedSwitcher(
                    duration: KaryawanMotion.normal,
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Text(
                      '$_quantity',
                      key: ValueKey(_quantity),
                      style: KaryawanTextStyles.statistic,
                    ),
                  ),
                ),
              ),
              _KaryawanHoldButton(
                icon: Icons.add_rounded,
                onChanged: () => _changeQuantity(1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Catatan', style: KaryawanTextStyles.cardTitle),
          const SizedBox(height: 8),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Contoh: kiriman supplier pagi',
              hintStyle: KaryawanTextStyles.label,
              filled: true,
              fillColor: KaryawanColors.card,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(KaryawanRadius.button),
                borderSide: const BorderSide(color: KaryawanColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(KaryawanRadius.button),
                borderSide: const BorderSide(
                  color: KaryawanColors.amber,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          KaryawanPressable(
            onTap: _saving ? null : _save,
            borderRadius: KaryawanRadius.button,
            child: AnimatedContainer(
              duration: KaryawanMotion.normal,
              curve: KaryawanMotion.bidirectional,
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                gradient: _saved
                    ? null
                    : const LinearGradient(
                        colors: [
                          KaryawanColors.primaryLight,
                          KaryawanColors.primary,
                        ],
                      ),
                color: _saved ? KaryawanColors.successAccent : null,
                borderRadius: BorderRadius.circular(KaryawanRadius.button),
              ),
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: KaryawanMotion.normal,
                child: _saving
                    ? const SizedBox(
                        key: ValueKey('loading'),
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : _saved
                    ? const Icon(
                        key: ValueKey('saved'),
                        Icons.check_rounded,
                        color: Colors.white,
                      )
                    : Text(
                        'Simpan stok masuk',
                        key: const ValueKey('normal'),
                        style: KaryawanTextStyles.cardTitle.copyWith(
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KaryawanHoldButton extends StatefulWidget {
  const _KaryawanHoldButton({required this.icon, required this.onChanged});

  final IconData icon;
  final VoidCallback onChanged;

  @override
  State<_KaryawanHoldButton> createState() => _KaryawanHoldButtonState();
}

class _KaryawanHoldButtonState extends State<_KaryawanHoldButton> {
  bool _holding = false;
  int _stepDelay = 320;
  int _tick = 0;

  Future<void> _holdLoop() async {
    _holding = true;
    while (mounted && _holding) {
      await Future<void>.delayed(
        Duration(milliseconds: _stepDelay),
      ); // simulasi tampilan
      if (!mounted || !_holding) return;
      widget.onChanged();
      _tick++;
      if (_tick > 5) {
        _stepDelay = 160;
      }
      if (_tick > 10) {
        _stepDelay = 80;
      }
    }
  }

  void _stop() {
    _holding = false;
    _stepDelay = 320;
    _tick = 0;
  }

  void _pressAndHold() {
    widget.onChanged();
    _holdLoop();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _pressAndHold(),
      onTapUp: (_) => _stop(),
      onTapCancel: _stop,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: KaryawanColors.warningBackground,
          borderRadius: BorderRadius.circular(999),
        ),
        alignment: Alignment.center,
        child: Icon(widget.icon, color: KaryawanColors.brownDark),
      ),
    );
  }
}

class _KaryawanBarangPicker extends StatefulWidget {
  const _KaryawanBarangPicker({required this.onSelected});

  final ValueChanged<KaryawanStokItem> onSelected;

  @override
  State<_KaryawanBarangPicker> createState() => _KaryawanBarangPickerState();
}

class _KaryawanBarangPickerState extends State<_KaryawanBarangPicker> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = KaryawanDummy.semuaBarang.where(
      (item) => item.nama.toLowerCase().contains(_query.toLowerCase()),
    );

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      decoration: const BoxDecoration(
        color: KaryawanColors.card,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KaryawanRadius.bottomSheet),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: KaryawanColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Cari barang',
                  prefixIcon: const Icon(Icons.search_rounded),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(KaryawanRadius.button),
                    borderSide: const BorderSide(color: KaryawanColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(KaryawanRadius.button),
                    borderSide: const BorderSide(
                      color: KaryawanColors.amber,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: results.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: KaryawanColors.border),
                  itemBuilder: (context, index) {
                    final item = results.elementAt(index);
                    return KaryawanPressable(
                      onTap: () => widget.onSelected(item),
                      borderRadius: 12,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            const KaryawanIconBox(
                              icon: Icons.inventory_2_outlined,
                              size: 44,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.nama,
                                style: KaryawanTextStyles.cardTitle,
                              ),
                            ),
                            KaryawanStatusBadge(
                              label: item.status == KaryawanStokStatus.habis
                                  ? 'Habis'
                                  : item.status == KaryawanStokStatus.menipis
                                  ? 'Menipis'
                                  : 'Aman',
                              tone: item.status == KaryawanStokStatus.habis
                                  ? KaryawanBadgeTone.danger
                                  : item.status == KaryawanStokStatus.menipis
                                  ? KaryawanBadgeTone.warning
                                  : KaryawanBadgeTone.success,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
