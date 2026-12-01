import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/helpers.dart';
import '../data/employee_store.dart';
import '../data/transaction_store.dart';
import '../models/employee.dart';
import '../models/transaction.dart';
import '../widgets/employee_actions.dart';
import '../widgets/employee_avatar.dart';
import 'employee_form_page.dart';

/// Detail karyawan: atur hak akses, aktif/nonaktif, edit, dan hapus.
class EmployeeDetailPage extends StatefulWidget {
  final Employee employee;
  const EmployeeDetailPage({super.key, required this.employee});

  @override
  State<EmployeeDetailPage> createState() => _EmployeeDetailPageState();
}

class _EmployeeDetailPageState extends State<EmployeeDetailPage> {
  final _store = EmployeeStore.instance;
  final _trx = TransactionStore.instance;

  Employee get _e => widget.employee;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onChanged);
    _trx.addListener(_onChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onChanged);
    _trx.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _edit() => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EmployeeFormPage(employee: _e)));

  void _setActive(bool v) {
    _e.active = v;
    _store.update();
    showSnack(context, v ? '${_e.name} diaktifkan' : '${_e.name} dinonaktifkan');
  }

  Future<void> _delete() async {
    final ok = await confirmDeleteEmployee(context, _e);
    if (!ok || !mounted) return;
    final name = _e.name;
    _store.remove(_e);
    showSnack(context, '$name dihapus');
    Navigator.pop(context);
  }

  void _setPerms(bool stock, bool products, bool reports) {
    _e.perms.setAll(stock: stock, products: products, reports: reports);
    _store.update();
  }

  @override
  Widget build(BuildContext context) {
    final e = _e;
    final p = e.perms;
    final mine = _trx.items
        .where((t) => t.cashierId == e.id && t.status == TrxStatus.berhasil)
        .toList();
    final sales = mine.fold<int>(0, (a, t) => a + t.amount);

    final isNone = !p.manageStock && !p.manageProducts && !p.viewReports;
    final isStockOnly = p.manageStock && !p.manageProducts && !p.viewReports;
    final isAll = p.manageStock && p.manageProducts && p.viewReports;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient:
                  LinearGradient(colors: [AppColors.orange, AppColors.yellow]),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 60,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text('Detail Karyawan',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 18)),
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: Colors.white),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      onSelected: (v) {
                        if (v == 'edit') _edit();
                        if (v == 'delete') _delete();
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(children: [
                            Icon(Icons.edit_outlined, size: 20),
                            SizedBox(width: 10),
                            Text('Edit data'),
                          ]),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(children: [
                            Icon(Icons.person_remove_outlined,
                                size: 20, color: AppColors.danger),
                            SizedBox(width: 10),
                            Text('Hapus karyawan',
                                style: TextStyle(color: AppColors.danger)),
                          ]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                // Profil + status akun
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: [
                      EmployeeAvatar(employee: e, size: 58),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 16)),
                            Text(e.identifier,
                                style: const TextStyle(
                                    color: AppColors.muted, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(e.active ? 'Akun aktif' : 'Akun nonaktif',
                                style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: e.active
                                        ? AppColors.ok
                                        : AppColors.muted)),
                          ],
                        ),
                      ),
                      Switch(
                        value: e.active,
                        onChanged: _setActive,
                        activeColor: Colors.white,
                        activeTrackColor: AppColors.orange,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: _MiniStat(
                            label: 'Transaksi', value: '${mine.length}')),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _MiniStat(
                            label: 'Penjualan', value: formatRupiah(sales))),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _MiniStat(
                            label: 'Hak akses', value: '${p.count} dari 3')),
                  ],
                ),
                const SizedBox(height: 22),

                // Hak akses
                const Text('Hak Akses',
                    style:
                        TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.verified_user_outlined,
                          size: 18, color: AppColors.orange),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Kasir dan riwayat transaksi milik sendiri selalu bisa dipakai karyawan. '
                          'Hak akses di bawah ini tambahan yang kamu berikan.',
                          style: TextStyle(fontSize: 11.5, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Pilihan cepat',
                    style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _PresetChip(
                      label: 'Kasir biasa',
                      selected: isNone,
                      onTap: () => _setPerms(false, false, false),
                    ),
                    _PresetChip(
                      label: 'Pengelola stok',
                      selected: isStockOnly,
                      onTap: () => _setPerms(true, false, false),
                    ),
                    _PresetChip(
                      label: 'Manajer (semua)',
                      selected: isAll,
                      onTap: () => _setPerms(true, true, true),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _PrivTile(
                  icon: Icons.add_box_outlined,
                  title: 'Atur jumlah stok',
                  subtitle:
                      'Boleh menambah stok lewat tombol Stok Masuk di Inventori.',
                  value: p.manageStock,
                  onChanged: (v) => _setPerms(v, p.manageProducts, p.viewReports),
                ),
                _PrivTile(
                  icon: Icons.edit_outlined,
                  title: 'Kelola produk',
                  subtitle:
                      'Boleh menambah, mengubah, menghapus produk, dan mengganti foto.',
                  value: p.manageProducts,
                  onChanged: (v) => _setPerms(p.manageStock, v, p.viewReports),
                ),
                _PrivTile(
                  icon: Icons.bar_chart_rounded,
                  title: 'Lihat laporan',
                  subtitle: 'Boleh membuka Laporan Profit Mingguan seluruh usaha.',
                  value: p.viewReports,
                  onChanged: (v) => _setPerms(p.manageStock, p.manageProducts, v),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: _delete,
                  icon: const Icon(Icons.person_remove_outlined, size: 20),
                  label: const Text('Hapus Karyawan',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger, width: 1.5),
                    minimumSize: const Size(0, 50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 14.5)),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(color: AppColors.muted, fontSize: 10.5)),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PresetChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.orange : Colors.white,
      animationDuration: const Duration(milliseconds: 200),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: selected ? AppColors.orange : AppColors.line),
          ),
          child: Text(label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.ink,
              )),
        ),
      ),
    );
  }
}

class _PrivTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PrivTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: value ? AppColors.orange : AppColors.line,
            width: value ? 1.4 : 1),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.orange, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppColors.muted, fontSize: 11.5, height: 1.35)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: AppColors.orange,
          ),
        ],
      ),
    );
  }
}
