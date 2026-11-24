class KaryawanStokItem {
  const KaryawanStokItem({
    required this.nama,
    required this.sisa,
    required this.satuan,
    required this.status,
  });

  final String nama;
  final int sisa;
  final String satuan;
  final KaryawanStokStatus status;
}

enum KaryawanStokStatus { aman, menipis, habis }

class KaryawanTransaksiItem {
  const KaryawanTransaksiItem({
    required this.nomor,
    required this.jam,
    required this.nominal,
    required this.metode,
    required this.sesi,
  });

  final String nomor;
  final String jam;
  final int nominal;
  final KaryawanMetodePembayaran metode;
  final KaryawanSesi sesi;
}

enum KaryawanMetodePembayaran { tunai, qris, transfer }

enum KaryawanSesi { pagi, siang, sore }

class KaryawanNotifItem {
  const KaryawanNotifItem({
    required this.judul,
    required this.isi,
    required this.waktu,
    required this.belumDibaca,
    required this.kategori,
  });

  final String judul;
  final String isi;
  final String waktu;
  final bool belumDibaca;
  final KaryawanNotifKategori kategori;
}

enum KaryawanNotifKategori { stok, transaksi, sistem }

class KaryawanKeranjangLine {
  const KaryawanKeranjangLine({
    required this.nama,
    required this.jumlah,
    required this.harga,
  });

  final String nama;
  final int jumlah;
  final int harga;
}

enum KaryawanKasirKategori { semua, sembako, minuman, makanan }

class KaryawanKasirProduk {
  const KaryawanKasirProduk({
    required this.nama,
    required this.harga,
    required this.sisa,
    required this.satuan,
    required this.kategori,
    required this.ikon,
  });

  final String nama;
  final int harga;
  final int sisa;
  final String satuan;
  final KaryawanKasirKategori kategori;
  final int ikon;
}

class KaryawanDummy {
  static const String kasir = 'Dewi';
  static const String toko = 'QNEX';
  static const String shift = 'Shift Pagi, 08.00 sampai 16.00';
  static const int totalStok = 1248;
  static const int totalTransaksi = 37;
  static const int targetPenjualan = 82;
  static List<bool> statusNotifikasi = [true, true, true];

  static int get notifikasiBelumDibaca =>
      statusNotifikasi.where((item) => item).length;
  static const String nomorStruk = 'TRX-0237';
  static const int nominalStruk = 482000;
  static const String tanggalLaporan = 'Senin, 23 November 2026';

  static const List<KaryawanStokItem> stokMenipis = [
    KaryawanStokItem(
      nama: 'Beras Premium 5 kg',
      sisa: 3,
      satuan: 'karung',
      status: KaryawanStokStatus.menipis,
    ),
    KaryawanStokItem(
      nama: 'Minyak Goreng 2 L',
      sisa: 2,
      satuan: 'botol',
      status: KaryawanStokStatus.menipis,
    ),
    KaryawanStokItem(
      nama: 'Gula Pasir 1 kg',
      sisa: 0,
      satuan: 'pak',
      status: KaryawanStokStatus.habis,
    ),
    KaryawanStokItem(
      nama: 'Telur Ayam 1 tray',
      sisa: 1,
      satuan: 'tray',
      status: KaryawanStokStatus.menipis,
    ),
  ];

  static const List<KaryawanStokItem> semuaBarang = [
    KaryawanStokItem(
      nama: 'Beras Premium 5 kg',
      sisa: 3,
      satuan: 'karung',
      status: KaryawanStokStatus.menipis,
    ),
    KaryawanStokItem(
      nama: 'Minyak Goreng 2 L',
      sisa: 2,
      satuan: 'botol',
      status: KaryawanStokStatus.menipis,
    ),
    KaryawanStokItem(
      nama: 'Gula Pasir 1 kg',
      sisa: 0,
      satuan: 'pak',
      status: KaryawanStokStatus.habis,
    ),
    KaryawanStokItem(
      nama: 'Telur Ayam 1 tray',
      sisa: 1,
      satuan: 'tray',
      status: KaryawanStokStatus.menipis,
    ),
    KaryawanStokItem(
      nama: 'Kopi Sachet',
      sisa: 48,
      satuan: 'sachet',
      status: KaryawanStokStatus.aman,
    ),
    KaryawanStokItem(
      nama: 'Mi Instan',
      sisa: 36,
      satuan: 'pak',
      status: KaryawanStokStatus.aman,
    ),
    KaryawanStokItem(
      nama: 'Air Mineral 600 ml',
      sisa: 72,
      satuan: 'botol',
      status: KaryawanStokStatus.aman,
    ),
  ];

  static const List<KaryawanTransaksiItem> transaksi = [
    KaryawanTransaksiItem(
      nomor: 'TRX-0237',
      jam: '08.42',
      nominal: 482000,
      metode: KaryawanMetodePembayaran.tunai,
      sesi: KaryawanSesi.pagi,
    ),
    KaryawanTransaksiItem(
      nomor: 'TRX-0236',
      jam: '08.28',
      nominal: 126500,
      metode: KaryawanMetodePembayaran.qris,
      sesi: KaryawanSesi.pagi,
    ),
    KaryawanTransaksiItem(
      nomor: 'TRX-0235',
      jam: '12.16',
      nominal: 218000,
      metode: KaryawanMetodePembayaran.transfer,
      sesi: KaryawanSesi.siang,
    ),
  ];

  static const List<KaryawanKeranjangLine> detailStruk = [
    KaryawanKeranjangLine(nama: 'Beras Premium 5 kg', jumlah: 1, harga: 85000),
    KaryawanKeranjangLine(nama: 'Minyak Goreng 2 L', jumlah: 2, harga: 36000),
    KaryawanKeranjangLine(nama: 'Gula Pasir 1 kg', jumlah: 2, harga: 19000),
    KaryawanKeranjangLine(nama: 'Telur Ayam 1 tray', jumlah: 1, harga: 48000),
  ];

  static const List<KaryawanKasirProduk> produkKasir = [
    KaryawanKasirProduk(
      nama: 'Beras Premium 5 kg',
      harga: 85000,
      sisa: 3,
      satuan: 'karung',
      kategori: KaryawanKasirKategori.sembako,
      ikon: 0,
    ),
    KaryawanKasirProduk(
      nama: 'Minyak Goreng 2 L',
      harga: 36000,
      sisa: 2,
      satuan: 'botol',
      kategori: KaryawanKasirKategori.sembako,
      ikon: 1,
    ),
    KaryawanKasirProduk(
      nama: 'Telur Ayam 1 tray',
      harga: 48000,
      sisa: 1,
      satuan: 'tray',
      kategori: KaryawanKasirKategori.sembako,
      ikon: 2,
    ),
    KaryawanKasirProduk(
      nama: 'Kopi Sachet',
      harga: 2500,
      sisa: 48,
      satuan: 'sachet',
      kategori: KaryawanKasirKategori.sembako,
      ikon: 3,
    ),
    KaryawanKasirProduk(
      nama: 'Mi Instan',
      harga: 3500,
      sisa: 36,
      satuan: 'pak',
      kategori: KaryawanKasirKategori.makanan,
      ikon: 4,
    ),
    KaryawanKasirProduk(
      nama: 'Air Mineral 600 ml',
      harga: 4000,
      sisa: 72,
      satuan: 'botol',
      kategori: KaryawanKasirKategori.minuman,
      ikon: 5,
    ),
  ];

  static const List<KaryawanNotifItem> notifikasi = [
    KaryawanNotifItem(
      judul: 'Gula Pasir 1 kg habis',
      isi: 'Segera tambah stok agar tidak mengecewakan pelanggan.',
      waktu: '5 menit lalu',
      belumDibaca: true,
      kategori: KaryawanNotifKategori.stok,
    ),
    KaryawanNotifItem(
      judul: 'Transaksi TRX-0237 berhasil',
      isi: 'Pembayaran tunai sebesar Rp 482.000 sudah tercatat.',
      waktu: '18 menit lalu',
      belumDibaca: true,
      kategori: KaryawanNotifKategori.transaksi,
    ),
    KaryawanNotifItem(
      judul: 'Shift pagi sudah dimulai',
      isi: 'Pastikan kasir siap melayani pelanggan.',
      waktu: '30 menit lalu',
      belumDibaca: true,
      kategori: KaryawanNotifKategori.sistem,
    ),
  ];
}
