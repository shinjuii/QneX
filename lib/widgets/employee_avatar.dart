import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/employee.dart';

/// Foto karyawan, atau huruf pertama namanya kalau belum ada foto.
class EmployeeAvatar extends StatelessWidget {
  final Employee employee;
  final double size;
  const EmployeeAvatar({super.key, required this.employee, this.size = 50});

  @override
  Widget build(BuildContext context) {
    final initial = employee.name.trim().isEmpty
        ? '?'
        : employee.name.trim()[0].toUpperCase();

    return Opacity(
      opacity: employee.active ? 1 : 0.5,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.orange, AppColors.yellow],
          ),
        ),
        child: ClipOval(
          child: employee.photo != null
              ? Image.memory(employee.photo!,
                  width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true)
              : Center(
                  child: Text(initial,
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: size * 0.42)),
                ),
        ),
      ),
    );
  }
}
