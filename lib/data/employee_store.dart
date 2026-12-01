import 'package:flutter/material.dart';
import '../models/employee.dart';

/// Daftar karyawan yang dikelola owner. Nanti diganti database.
///
/// Untuk halaman login karyawan: cari akun lewat [byIdentifier], cek
/// [Employee.active] dan [Employee.password], lalu baca hak aksesnya dari
/// [Employee.perms].
class EmployeeStore extends ChangeNotifier {
  EmployeeStore._() {
    _seed();
  }
  static final EmployeeStore instance = EmployeeStore._();

  final List<Employee> _items = [];
  List<Employee> get employees => List.unmodifiable(_items);

  String newId() => 'e${DateTime.now().microsecondsSinceEpoch}';

  Employee? byIdentifier(String identifier) {
    final t = identifier.trim().toLowerCase();
    for (final e in _items) {
      if (e.identifier.trim().toLowerCase() == t) return e;
    }
    return null;
  }

  bool identifierTaken(String identifier, {String? exceptId}) {
    final e = byIdentifier(identifier);
    return e != null && e.id != exceptId;
  }

  void add(Employee e) {
    _items.add(e);
    notifyListeners();
  }

  /// Panggil setelah mengubah field karyawan secara langsung.
  void update() => notifyListeners();

  void remove(Employee e) {
    _items.remove(e);
    notifyListeners();
  }

  void _seed() {
    // id 'e1' dan 'e2' sama dengan kasir pada data transaksi contoh
    _items.addAll([
      Employee(
        id: 'e1',
        name: 'Sari Wulandari',
        identifier: 'sari@qnex.id',
        password: 'sari123',
        perms: Privileges(manageStock: true),
      ),
      Employee(
        id: 'e2',
        name: 'Budi Santoso',
        identifier: 'budi@qnex.id',
        password: 'budi123',
      ),
    ]);
  }
}
