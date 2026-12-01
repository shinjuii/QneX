import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/employee.dart';

/// Dialog konfirmasi hapus karyawan. Mengembalikan true kalau owner memilih Hapus.
Future<bool> confirmDeleteEmployee(BuildContext context, Employee e) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      icon: const Icon(Icons.person_remove_outlined,
          color: AppColors.danger, size: 32),
      title: const Text('Hapus karyawan?',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
      content: Text(
        '${e.name} tidak akan bisa masuk ke aplikasi lagi. '
        'Riwayat penjualannya tetap tersimpan.',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 13, height: 1.4),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return ok ?? false;
}
