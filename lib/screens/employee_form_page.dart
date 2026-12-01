import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/helpers.dart';
import '../data/employee_store.dart';
import '../models/employee.dart';
import '../widgets/auth_widgets.dart';

/// Tambah karyawan baru, atau edit data karyawan (employee != null).
class EmployeeFormPage extends StatefulWidget {
  final Employee? employee;
  const EmployeeFormPage({super.key, this.employee});

  @override
  State<EmployeeFormPage> createState() => _EmployeeFormPageState();
}

class _EmployeeFormPageState extends State<EmployeeFormPage> {
  final _form = GlobalKey<FormState>();
  final _store = EmployeeStore.instance;

  late final _name = TextEditingController(text: widget.employee?.name ?? '');
  late final _identifier =
      TextEditingController(text: widget.employee?.identifier ?? '');
  final _password = TextEditingController();

  // Hak akses awal untuk karyawan baru
  bool _stock = false;
  bool _products = false;
  bool _reports = false;

  bool get _isEdit => widget.employee != null;

  @override
  void dispose() {
    _name.dispose();
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;

    final name = _name.text.trim();
    final identifier = _identifier.text.trim();

    if (_isEdit) {
      final e = widget.employee!;
      e
        ..name = name
        ..identifier = identifier;
      if (_password.text.isNotEmpty) e.password = _password.text;
      _store.update();
      showSnack(context, 'Data karyawan diperbarui');
    } else {
      final e = Employee(
        id: _store.newId(),
        name: name,
        identifier: identifier,
        password: _password.text,
      );
      e.perms.setAll(stock: _stock, products: _products, reports: _reports);
      _store.add(e);
      showSnack(context, '$name ditambahkan sebagai karyawan');
    }
    Navigator.pop(context);
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t,
            style:
                const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
      );

  Widget _switchRow(String title, String sub, bool value, ValueChanged<bool> on) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: value ? AppColors.orange : AppColors.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13)),
                  Text(sub,
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 11)),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: on,
              activeColor: Colors.white,
              activeTrackColor: AppColors.orange,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        surfaceTintColor: AppColors.cream,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.ink),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(_isEdit ? 'Edit Karyawan' : 'Tambah Karyawan',
            style: const TextStyle(
                color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 18)),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 18, color: AppColors.orange),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Karyawan masuk ke aplikasi memakai email/nomor HP dan kata sandi ini. '
                      'Bagikan ke karyawan yang bersangkutan.',
                      style: TextStyle(fontSize: 11.5, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _label('Nama lengkap'),
            AuthField(
              controller: _name,
              hint: 'Nama karyawan',
              icon: Icons.person_outline,
              textInputAction: TextInputAction.next,
              validator: (v) => (v ?? '').trim().length < 3
                  ? 'Nama minimal 3 karakter'
                  : null,
            ),
            const SizedBox(height: 14),
            _label('Email atau nomor HP'),
            AuthField(
              controller: _identifier,
              hint: 'Untuk masuk ke aplikasi',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (v) {
                final err = validateIdentifier(v);
                if (err != null) return err;
                return _store.identifierTaken(v!, exceptId: widget.employee?.id)
                    ? 'Sudah dipakai karyawan lain'
                    : null;
              },
            ),
            const SizedBox(height: 14),
            _label(_isEdit
                ? 'Kata sandi baru (kosongkan jika tidak diubah)'
                : 'Kata sandi'),
            AuthField(
              controller: _password,
              hint: _isEdit ? 'Kata sandi baru' : 'Minimal 6 karakter',
              icon: Icons.lock_outline,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: (v) {
                if (_isEdit && (v ?? '').isEmpty) return null;
                return validatePassword(v);
              },
              onSubmitted: (_) => _save(),
            ),
            if (!_isEdit) ...[
              const SizedBox(height: 20),
              const Text('Hak akses awal (opsional)',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 2),
              const Text('Bisa diubah kapan saja dari halaman detail karyawan.',
                  style: TextStyle(color: AppColors.muted, fontSize: 11.5)),
              const SizedBox(height: 10),
              _switchRow('Atur jumlah stok', 'Boleh menambah stok masuk',
                  _stock, (v) => setState(() => _stock = v)),
              _switchRow('Kelola produk', 'Tambah, ubah, hapus produk',
                  _products, (v) => setState(() => _products = v)),
              _switchRow('Lihat laporan', 'Buka Laporan Profit Mingguan',
                  _reports, (v) => setState(() => _reports = v)),
            ],
            const SizedBox(height: 22),
            GradientButton(
              label: _isEdit ? 'Simpan Perubahan' : 'Simpan Karyawan',
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
