import 'dart:typed_data';

/// Hak akses tambahan yang bisa diberikan owner ke karyawan.
/// Kasir dan riwayat transaksi milik sendiri selalu boleh diakses.
class Privileges {
  bool manageStock; // boleh menambah stok (Stok Masuk)
  bool manageProducts; // boleh tambah/ubah/hapus produk dan foto
  bool viewReports; // boleh membuka Laporan Profit

  Privileges({
    this.manageStock = false,
    this.manageProducts = false,
    this.viewReports = false,
  });

  int get count =>
      (manageStock ? 1 : 0) + (manageProducts ? 1 : 0) + (viewReports ? 1 : 0);

  void setAll({
    required bool stock,
    required bool products,
    required bool reports,
  }) {
    manageStock = stock;
    manageProducts = products;
    viewReports = reports;
  }
}

class Employee {
  final String id;
  String name;
  String identifier; // email atau nomor HP untuk login
  String password; // di backend nanti disimpan sebagai hash, bukan teks biasa
  bool active; // akun nonaktif tidak boleh login
  Uint8List? photo;
  final Privileges perms;

  Employee({
    required this.id,
    required this.name,
    required this.identifier,
    required this.password,
    this.active = true,
    this.photo,
    Privileges? perms,
  }) : perms = perms ?? Privileges();
}
