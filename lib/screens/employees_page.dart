import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/helpers.dart';
import '../data/employee_store.dart';
import '../models/employee.dart';
import '../widgets/employee_actions.dart';
import '../widgets/employee_avatar.dart';
import 'employee_detail_page.dart';
import 'employee_form_page.dart';

/// Daftar karyawan (khusus owner): tambah, hapus, dan atur hak akses.
class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  final _store = EmployeeStore.instance;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _add() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const EmployeeFormPage()));

  void _open(Employee e) => Navigator.push(context,
      MaterialPageRoute(builder: (_) => EmployeeDetailPage(employee: e)));

  void _afterDelete(Employee e) {
    _store.remove(e);
    showSnack(context, '${e.name} dihapus');
  }

  @override
  Widget build(BuildContext context) {
    final list = _store.employees;
    final activeCount = list.where((e) => e.active).length;

    return Scaffold(
      backgroundColor: AppColors.cream,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        backgroundColor: AppColors.orange,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Tambah Karyawan',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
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
                        child: Text('Kelola Karyawan',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 18)),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.group_outlined,
                              size: 54, color: AppColors.muted),
                          SizedBox(height: 10),
                          Text('Belum ada karyawan',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 16)),
                          SizedBox(height: 4),
                          Text(
                              'Tambahkan karyawan untuk membantumu berjualan di kasir.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: AppColors.muted, fontSize: 12.5)),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 100),
                    children: [
                      Row(
                        children: [
                          Expanded(
                              child: _Count(
                                  label: 'Total karyawan',
                                  value: '${list.length}')),
                          const SizedBox(width: 12),
                          Expanded(
                              child: _Count(
                                  label: 'Akun aktif', value: '$activeCount')),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                            'Ketuk karyawan untuk mengatur hak akses • geser kiri untuk hapus',
                            style: TextStyle(
                                color: AppColors.muted, fontSize: 11)),
                      ),
                      for (final e in list)
                        Dismissible(
                          key: ValueKey(e.id),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (_) => confirmDeleteEmployee(context, e),
                          onDismissed: (_) => _afterDelete(e),
                          background: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.only(right: 24),
                            alignment: Alignment.centerRight,
                            decoration: BoxDecoration(
                              color: AppColors.danger,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(Icons.delete_outline,
                                color: Colors.white),
                          ),
                          child: _EmployeeCard(
                            employee: e,
                            onTap: () => _open(e),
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

class _Count extends StatelessWidget {
  final String label;
  final String value;
  const _Count({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  color: AppColors.orange)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _EmployeeCard extends StatelessWidget {
  final Employee employee;
  final VoidCallback onTap;
  const _EmployeeCard({required this.employee, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final e = employee;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EmployeeAvatar(employee: e, size: 50),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(e.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 14.5)),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: e.active
                                  ? AppColors.okBg
                                  : const Color(0xFFECECEC),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(e.active ? 'Aktif' : 'Nonaktif',
                                style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: e.active
                                        ? AppColors.ok
                                        : AppColors.muted)),
                          ),
                        ],
                      ),
                      Text(e.identifier,
                          style: const TextStyle(
                              color: AppColors.muted, fontSize: 11.5)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          const _Tag(
                              icon: Icons.point_of_sale, text: 'Kasir'),
                          if (e.perms.manageStock)
                            const _Tag(
                                icon: Icons.add_box_outlined, text: 'Atur stok'),
                          if (e.perms.manageProducts)
                            const _Tag(
                                icon: Icons.edit_outlined, text: 'Kelola produk'),
                          if (e.perms.viewReports)
                            const _Tag(
                                icon: Icons.bar_chart_rounded, text: 'Laporan'),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Tag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.orange),
          const SizedBox(width: 4),
          Text(text,
              style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF8A5A00))),
        ],
      ),
    );
  }
}
