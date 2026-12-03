import 'package:flutter/material.dart';

import '../theme/karyawan_theme.dart';
import 'karyawan_empty_state.dart';
import 'karyawan_primary_button.dart';

class KaryawanPlaceholderPage extends StatelessWidget {
  const KaryawanPlaceholderPage({
    super.key,
    required this.title,
    this.message = 'Halaman kasir sedang disiapkan',
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(title, style: KaryawanTextStyles.sectionTitle),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KaryawanEmptyState(
                icon: Icons.shopping_basket_rounded,
                title: title,
                message: message,
              ),
              const SizedBox(height: 8),
              KaryawanPrimaryButton(
                label: 'Kembali',
                onPressed: () => Navigator.pop(context),
                icon: Icons.arrow_back_rounded,
                expanded: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
