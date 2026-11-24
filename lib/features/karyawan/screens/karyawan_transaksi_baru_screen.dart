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
import '../widgets/karyawan_empty_state.dart';
import '../widgets/karyawan_pressable.dart';
import '../widgets/karyawan_soft_card.dart';

class KaryawanTransaksiBaruScreen extends StatefulWidget {
  const KaryawanTransaksiBaruScreen({super.key});

  @override
  State<KaryawanTransaksiBaruScreen> createState() =>
      _KaryawanTransaksiBaruScreenState();
}

class _KaryawanTransaksiBaruScreenState
    extends State<KaryawanTransaksiBaruScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final Map<KaryawanKasirProduk, int> _cart = {};
  KaryawanKasirKategori _category = KaryawanKasirKategori.semua;
  String _query = '';
  late final AnimationController _cartController;
  late final Animation<double> _cartScale;
  late final Animation<double> _cartGlow;

  int get _itemCount => _cart.values.fold(0, (total, count) => total + count);

  int get _total => _cart.entries.fold(
    0,
    (total, entry) => total + entry.key.harga * entry.value,
  );

  List<KaryawanKasirProduk> get _visibleProducts {
    return KaryawanDummy.produkKasir.where((product) {
      final matchesCategory =
          _category == KaryawanKasirKategori.semua ||
          product.kategori == _category;
      final matchesQuery = product.nama.toLowerCase().contains(
        _query.toLowerCase(),
      );
      return matchesCategory && matchesQuery && product.sisa > 0;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _cartController = AnimationController(
      vsync: this,
      duration: KaryawanMotion.normal,
    );
    _cartScale = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _cartController, curve: Curves.easeOutCubic),
    );
    _cartGlow = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _cartController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _cartController.dispose();
    super.dispose();
  }

  void _setCategory(KaryawanKasirKategori category) {
    if (_category == category) return;
    HapticFeedback.selectionClick();
    setState(() => _category = category);
  }

  void _addProduct(KaryawanKasirProduk product) {
    final quantity = _cart[product] ?? 0;
    if (quantity >= product.sisa) {
      _showMessage('Stok barang tidak mencukupi');
      return;
    }

    HapticFeedback.lightImpact();
    setState(() => _cart[product] = quantity + 1);
    _cartController.forward(from: 0).then((_) => _cartController.reverse());
  }

  void _removeProduct(KaryawanKasirProduk product) {
    final quantity = _cart[product] ?? 0;
    if (quantity <= 1) {
      setState(() => _cart.remove(product));
      return;
    }
    setState(() => _cart[product] = quantity - 1);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: KaryawanColors.title,
          margin: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  Future<void> _openCart() async {
    if (_cart.isEmpty) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: KaryawanColors.transparent,
      barrierColor: KaryawanColors.title.withValues(alpha: 0.28),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KaryawanRadius.bottomSheet),
        ),
      ),
      builder: (context) => _buildCartSheet(context),
    );
  }

  Widget _buildCartSheet(BuildContext sheetContext) {
    return StatefulBuilder(
      builder: (context, setSheetState) {
        final entries = _cart.entries.toList();

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.82,
          ),
          decoration: const BoxDecoration(
            color: KaryawanColors.backgroundTop,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(KaryawanRadius.bottomSheet),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: KaryawanColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Keranjang Belanja',
                          style: KaryawanTextStyles.headline.copyWith(
                            fontSize: 20,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(Icons.close_rounded, size: 24),
                        style: IconButton.styleFrom(
                          backgroundColor: KaryawanColors.card,
                          foregroundColor: KaryawanColors.title,
                          shape: const CircleBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    itemCount: entries.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return _CartItemTile(
                        product: entry.key,
                        quantity: entry.value,
                        onDecrease: () {
                          _removeProduct(entry.key);
                          setSheetState(() {});
                        },
                        onIncrease: () {
                          _addProduct(entry.key);
                          setSheetState(() {});
                        },
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  decoration: BoxDecoration(
                    color: KaryawanColors.card,
                    border: Border(
                      top: BorderSide(color: KaryawanColors.border, width: 1),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            'Subtotal',
                            style: KaryawanTextStyles.body.copyWith(
                              fontSize: 15,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            KaryawanFormat.rupiah(_total),
                            style: KaryawanTextStyles.sectionTitle.copyWith(
                              fontSize: 18,
                              color: KaryawanColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _KaryawanActionButton(
                        label: 'Lanjut ke Pembayaran',
                        icon: Icons.arrow_forward_rounded,
                        onTap: () async {
                          Navigator.pop(sheetContext);
                          await _choosePayment();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _choosePayment() async {
    final method = await showModalBottomSheet<KaryawanMetodePembayaran>(
      context: context,
      backgroundColor: KaryawanColors.transparent,
      barrierColor: KaryawanColors.title.withValues(alpha: 0.28),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KaryawanRadius.bottomSheet),
        ),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          decoration: const BoxDecoration(
            color: KaryawanColors.backgroundTop,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(KaryawanRadius.bottomSheet),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Metode Pembayaran',
                        style: KaryawanTextStyles.headline.copyWith(
                          fontSize: 20,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: KaryawanColors.card,
                        foregroundColor: KaryawanColors.title,
                        shape: const CircleBorder(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Total: ${KaryawanFormat.rupiah(_total)}',
                  style: KaryawanTextStyles.label.copyWith(
                    color: KaryawanColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                _KaryawanPaymentOption(
                  label: 'Tunai',
                  description: 'Bayar langsung di kasir',
                  icon: Icons.payments_rounded,
                  iconColor: KaryawanColors.successAccent,
                  iconBg: KaryawanColors.successBackground,
                  onTap: () =>
                      Navigator.pop(context, KaryawanMetodePembayaran.tunai),
                ),
                const SizedBox(height: 12),
                _KaryawanPaymentOption(
                  label: 'QRIS',
                  description: 'Scan kode QR untuk bayar',
                  icon: Icons.qr_code_rounded,
                  iconColor: KaryawanColors.primary,
                  iconBg: KaryawanColors.warningBackground,
                  onTap: () =>
                      Navigator.pop(context, KaryawanMetodePembayaran.qris),
                ),
                const SizedBox(height: 12),
                _KaryawanPaymentOption(
                  label: 'Transfer',
                  description: 'Transfer bank / e-wallet',
                  icon: Icons.account_balance_rounded,
                  iconColor: KaryawanColors.amber,
                  iconBg: KaryawanColors.amber.withValues(alpha: 0.15),
                  onTap: () =>
                      Navigator.pop(context, KaryawanMetodePembayaran.transfer),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (method != null && mounted) {
      await _showSuccess(method);
    }
  }

  Future<void> _showSuccess(KaryawanMetodePembayaran method) async {
    final methodName = switch (method) {
      KaryawanMetodePembayaran.tunai => 'Tunai',
      KaryawanMetodePembayaran.qris => 'QRIS',
      KaryawanMetodePembayaran.transfer => 'Transfer',
    };

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: KaryawanColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KaryawanRadius.dialog),
        ),
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 400),
              curve: Curves.elasticOut,
              builder: (context, value, child) =>
                  Transform.scale(scale: value, child: child),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      KaryawanColors.successAccent,
                      KaryawanColors.successText,
                    ],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: KaryawanColors.successAccent.withValues(
                        alpha: 0.3,
                      ),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Transaksi Berhasil',
              textAlign: TextAlign.center,
              style: KaryawanTextStyles.headline,
            ),
            const SizedBox(height: 8),
            Text(
              '${KaryawanDummy.nomorStruk} • $methodName',
              textAlign: TextAlign.center,
              style: KaryawanTextStyles.label,
            ),
            const SizedBox(height: 12),
            Text(
              KaryawanFormat.rupiah(_total),
              style: KaryawanTextStyles.statistic.copyWith(
                color: KaryawanColors.primary,
                fontSize: 32,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(
              foregroundColor: KaryawanColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(KaryawanRadius.button),
              ),
            ),
            child: const Text(
              'Selesai',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
        ],
      ),
    );

    if (!mounted) return;
    setState(_cart.clear);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: KaryawanTheme.light,
      child: Scaffold(
        backgroundColor: KaryawanColors.backgroundTop,
        extendBody: true,
        appBar: AppBar(
          backgroundColor: KaryawanColors.backgroundTop,
          surfaceTintColor: KaryawanColors.transparent,
          elevation: 0,
          leadingWidth: 56,
          leading: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: KaryawanPressable(
              onTap: () => Navigator.maybePop(context),
              borderRadius: 999,
              child: Container(
                decoration: BoxDecoration(
                  color: KaryawanColors.card,
                  shape: BoxShape.circle,
                  border: Border.all(color: KaryawanColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: KaryawanColors.title.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: KaryawanColors.title,
                  size: 22,
                ),
              ),
            ),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kasir', style: KaryawanTextStyles.sectionTitle),
              Text(
                '${KaryawanDummy.toko}  •  ${KaryawanDummy.kasir}',
                style: KaryawanTextStyles.label.copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [KaryawanColors.backgroundTop, KaryawanColors.background],
            ),
          ),
          child: Column(
            children: [
              _buildShiftBanner(),
              _buildSearchField(),
              _buildCategories(context),
              Expanded(
                child: _visibleProducts.isEmpty
                    ? const KaryawanEmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'Barang tidak ditemukan',
                        message: 'Coba kata kunci atau kategori lain.',
                      )
                    : _buildProductGrid(),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomCartBar(),
      ),
    );
  }

  Widget _buildShiftBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: KaryawanColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: KaryawanColors.border),
        boxShadow: [
          BoxShadow(
            color: KaryawanColors.title.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: KaryawanColors.warningBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.schedule_rounded,
              color: KaryawanColors.brownDark,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              KaryawanDummy.shift,
              style: KaryawanTextStyles.label.copyWith(
                color: KaryawanColors.brown,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: KaryawanColors.successBackground,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Aktif',
              style: KaryawanTextStyles.label.copyWith(
                color: KaryawanColors.successText,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _query = value),
        style: KaryawanTextStyles.body,
        decoration: InputDecoration(
          hintText: 'Cari nama barang...',
          hintStyle: KaryawanTextStyles.label.copyWith(
            color: KaryawanColors.muted,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.all(14),
            child: Icon(
              Icons.search_rounded,
              color: KaryawanColors.muted,
              size: 22,
            ),
          ),
          suffixIcon: _query.isEmpty
              ? null
              : Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: IconButton(
                    tooltip: 'Hapus pencarian',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close_rounded, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: KaryawanColors.warningBackground,
                      foregroundColor: KaryawanColors.brownDark,
                      shape: const CircleBorder(),
                    ),
                  ),
                ),
          filled: true,
          fillColor: KaryawanColors.card,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: KaryawanColors.border, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: KaryawanColors.primary, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildCategories(BuildContext context) {
    const categories = KaryawanKasirKategori.values;
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final active = _category == category;
          final catData = _categoryData(category);

          return AnimatedBuilder(
            animation: _cartController,
            builder: (context, child) {
              return KaryawanPressable(
                onTap: () => _setCategory(category),
                borderRadius: 14,
                haptic: true,
                child: AnimatedContainer(
                  duration: KaryawanMotion.fast,
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    gradient: active
                        ? LinearGradient(
                            colors: [
                              KaryawanColors.primary,
                              KaryawanColors.primaryLight,
                            ],
                          )
                        : null,
                    color: active ? null : KaryawanColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: active
                          ? KaryawanColors.primary
                          : KaryawanColors.border,
                      width: active ? 0 : 1.5,
                    ),
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color: KaryawanColors.primary.withValues(
                                alpha: 0.25,
                              ),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: KaryawanColors.title.withValues(
                                alpha: 0.03,
                              ),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        catData.$1,
                        size: 18,
                        color: active ? KaryawanColors.white : catData.$2,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        catData.$3,
                        style: KaryawanTextStyles.label.copyWith(
                          color: active
                              ? KaryawanColors.white
                              : KaryawanColors.body,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildProductGrid() {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      itemCount: _visibleProducts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final product = _visibleProducts[index];
        return _KaryawanProductTile(
          product: product,
          quantity: _cart[product] ?? 0,
          onAdd: () => _addProduct(product),
          onRemove: () => _removeProduct(product),
        );
      },
    );
  }

  Widget _buildBottomCartBar() {
    return SafeArea(
      top: false,
      child: AnimatedBuilder(
        animation: _cartController,
        builder: (context, child) {
          if (_cart.isEmpty) {
            return AnimatedContainer(
              duration: KaryawanMotion.normal,
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: KaryawanColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: KaryawanColors.border),
                boxShadow: [
                  BoxShadow(
                    color: KaryawanColors.title.withValues(alpha: 0.05),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: KaryawanColors.warningBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.shopping_basket_outlined,
                      color: KaryawanColors.brownDark,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Keranjang kosong',
                          style: KaryawanTextStyles.cardTitle,
                        ),
                        Text(
                          'Pilih barang untuk mulai transaksi',
                          style: KaryawanTextStyles.label.copyWith(
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return Transform.scale(
            scale: _cartScale.value,
            child: Container(
              margin: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [KaryawanColors.primary, KaryawanColors.primaryLight],
                ),
                boxShadow: [
                  BoxShadow(
                    color: KaryawanColors.primary.withValues(
                      alpha: 0.3 + 0.15 * _cartGlow.value,
                    ),
                    blurRadius: 16 + 8 * _cartGlow.value,
                    spreadRadius: 2 * _cartGlow.value,
                    offset: const Offset(0, -4),
                  ),
                  BoxShadow(
                    color: KaryawanColors.title.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: KaryawanPressable(
                onTap: _openCart,
                borderRadius: 16,
                child: Container(
                  height: 72,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: KaryawanColors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$_itemCount',
                          style: KaryawanTextStyles.badge.copyWith(
                            color: KaryawanColors.white,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Keranjang ($_itemCount item)',
                              style: KaryawanTextStyles.label.copyWith(
                                color: KaryawanColors.white.withValues(
                                  alpha: 0.9,
                                ),
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              KaryawanFormat.rupiah(_total),
                              style: KaryawanTextStyles.cardTitle.copyWith(
                                color: KaryawanColors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: KaryawanColors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          color: KaryawanColors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  (IconData, Color, String) _categoryData(KaryawanKasirKategori category) {
    return switch (category) {
      KaryawanKasirKategori.semua => (
        Icons.grid_view_rounded,
        KaryawanColors.secondary,
        'Semua',
      ),
      KaryawanKasirKategori.sembako => (
        Icons.grain_rounded,
        KaryawanColors.primary,
        'Sembako',
      ),
      KaryawanKasirKategori.minuman => (
        Icons.local_drink_rounded,
        KaryawanColors.primary,
        'Minuman',
      ),
      KaryawanKasirKategori.makanan => (
        Icons.restaurant_rounded,
        KaryawanColors.amber,
        'Makanan',
      ),
    };
  }
}

class _KaryawanProductTile extends StatelessWidget {
  const _KaryawanProductTile({
    required this.product,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  final KaryawanKasirProduk product;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isLowStock = product.sisa <= 5;
    final iconData = _productIcon(product);
    final iconBg = _iconBackground(product.ikon);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: KaryawanSoftCard(
        padding: EdgeInsets.zero,
        borderRadius: 18,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isLowStock
                  ? KaryawanColors.warningAccent.withValues(alpha: 0.3)
                  : KaryawanColors.border,
              width: isLowStock ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      iconBg.withValues(alpha: 0.3),
                      iconBg.withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(18),
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(iconData, color: iconBg, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.nama,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: KaryawanTextStyles.cardTitle.copyWith(
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            KaryawanFormat.rupiah(product.harga),
                            style: KaryawanTextStyles.cardTitle.copyWith(
                              color: KaryawanColors.primary,
                              fontSize: 15,
                            ),
                          ),
                          if (isLowStock)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: KaryawanColors.warningBackground,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Sisa ${product.sisa}',
                                style: KaryawanTextStyles.label.copyWith(
                                  color: KaryawanColors.warningText,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          else
                            Text(
                              '${product.sisa} ${product.satuan} tersedia',
                              style: KaryawanTextStyles.label.copyWith(
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: quantity == 0
                      ? _AddButton(onTap: onAdd)
                      : _QuantityControl(
                          quantity: quantity,
                          onDecrease: onRemove,
                          onIncrease: onAdd,
                          maxStock: product.sisa,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _iconBackground(int ikon) {
    return switch (ikon) {
      0 => KaryawanColors.primary,
      1 => KaryawanColors.primary,
      2 => KaryawanColors.amber,
      3 => KaryawanColors.amber,
      4 => KaryawanColors.primary,
      _ => KaryawanColors.primary,
    };
  }

  IconData _productIcon(KaryawanKasirProduk product) {
    return switch (product.ikon) {
      0 => Icons.grain_rounded,
      1 => Icons.oil_barrel_rounded,
      2 => Icons.egg_alt_rounded,
      3 => Icons.coffee_rounded,
      4 => Icons.ramen_dining_rounded,
      _ => Icons.water_drop_rounded,
    };
  }
}

class _AddButton extends StatefulWidget {
  const _AddButton({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<_AddButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: 0.85,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) => _controller.forward();
  void _onTapUp(TapUpDetails _) {
    _controller.reverse();
    widget.onTap();
  }

  void _onTapCancel() => _controller.reverse();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [KaryawanColors.primary, KaryawanColors.primaryLight],
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: KaryawanColors.primary.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

class _QuantityControl extends StatelessWidget {
  const _QuantityControl({
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
    required this.maxStock,
  });

  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final int maxStock;

  @override
  Widget build(BuildContext context) {
    final isMax = quantity >= maxStock;

    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: KaryawanColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isMax
              ? KaryawanColors.warningAccent.withValues(alpha: 0.3)
              : KaryawanColors.border,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyButton(
            icon: Icons.remove_rounded,
            onTap: onDecrease,
            enabled: quantity > 1,
            color: KaryawanColors.brownDark,
            bgColor: KaryawanColors.warningBackground,
            size: 36,
          ),
          Container(
            width: 40,
            alignment: Alignment.center,
            child: Text(
              '$quantity',
              style: KaryawanTextStyles.cardTitle.copyWith(
                fontSize: 15,
                color: isMax
                    ? KaryawanColors.warningText
                    : KaryawanColors.title,
              ),
            ),
          ),
          _QtyButton(
            icon: Icons.add_rounded,
            onTap: onIncrease,
            enabled: !isMax,
            color: isMax ? KaryawanColors.muted : KaryawanColors.white,
            bgColor: isMax
                ? KaryawanColors.warningBackground
                : KaryawanColors.primary,
            size: 36,
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({
    required this.icon,
    required this.onTap,
    required this.enabled,
    required this.color,
    required this.bgColor,
    this.size = 40,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;
  final Color color;
  final Color bgColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: size, maxWidth: size),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: enabled ? bgColor : bgColor.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            color: enabled ? color : color.withValues(alpha: 0.4),
            size: 18,
          ),
        ),
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({
    required this.product,
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
  });

  final KaryawanKasirProduk product;
  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final iconData = _productIcon(product);
    final iconBg = _iconBackground(product.ikon);

    return Container(
      decoration: BoxDecoration(
        color: KaryawanColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KaryawanColors.border),
        boxShadow: [
          BoxShadow(
            color: KaryawanColors.title.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 1),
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
                colors: [
                  iconBg.withValues(alpha: 0.25),
                  iconBg.withValues(alpha: 0.08),
                ],
              ),
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(16),
              ),
            ),
            alignment: Alignment.center,
            child: Icon(iconData, color: iconBg, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KaryawanTextStyles.cardTitle.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    KaryawanFormat.rupiah(product.harga),
                    style: KaryawanTextStyles.label.copyWith(
                      color: KaryawanColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: KaryawanColors.backgroundTop,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: KaryawanColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: onDecrease,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(12),
                  ),
                  child: Container(
                    width: 40,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.remove_rounded,
                      color: KaryawanColors.brownDark,
                      size: 20,
                    ),
                  ),
                ),
                Container(
                  width: 40,
                  alignment: Alignment.center,
                  child: Text(
                    '$quantity',
                    style: KaryawanTextStyles.cardTitle.copyWith(fontSize: 14),
                  ),
                ),
                InkWell(
                  onTap: onIncrease,
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(12),
                  ),
                  child: Container(
                    width: 40,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.add_rounded,
                      color: KaryawanColors.primary,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _iconBackground(int ikon) {
    return switch (ikon) {
      0 => KaryawanColors.primary,
      1 => KaryawanColors.primary,
      2 => KaryawanColors.amber,
      3 => KaryawanColors.amber,
      4 => KaryawanColors.primary,
      _ => KaryawanColors.primary,
    };
  }

  IconData _productIcon(KaryawanKasirProduk product) {
    return switch (product.ikon) {
      0 => Icons.grain_rounded,
      1 => Icons.oil_barrel_rounded,
      2 => Icons.egg_alt_rounded,
      3 => Icons.coffee_rounded,
      4 => Icons.ramen_dining_rounded,
      _ => Icons.water_drop_rounded,
    };
  }
}

class _KaryawanActionButton extends StatelessWidget {
  const _KaryawanActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return KaryawanPressable(
      onTap: onTap,
      borderRadius: KaryawanRadius.button,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [KaryawanColors.primaryLight, KaryawanColors.primary],
          ),
          borderRadius: BorderRadius.circular(KaryawanRadius.button),
          boxShadow: [
            BoxShadow(
              color: KaryawanColors.primary.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: KaryawanTextStyles.cardTitle.copyWith(
                color: KaryawanColors.white,
                fontSize: 15,
              ),
            ),
            const SizedBox(width: 8),
            Icon(icon, color: KaryawanColors.white, size: 20),
          ],
        ),
      ),
    );
  }
}

class _KaryawanPaymentOption extends StatelessWidget {
  const _KaryawanPaymentOption({
    required this.label,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.onTap,
  });

  final String label;
  final String description;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return KaryawanPressable(
      onTap: onTap,
      borderRadius: 16,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: KaryawanColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: KaryawanColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: KaryawanTextStyles.cardTitle.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: KaryawanTextStyles.label.copyWith(fontSize: 12),
                  ),
                ],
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
