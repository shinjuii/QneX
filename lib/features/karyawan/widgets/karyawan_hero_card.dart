import 'package:flutter/material.dart';

import '../theme/karyawan_theme.dart';
import 'karyawan_pressable.dart';

class KaryawanHeroCard extends StatelessWidget {
  const KaryawanHeroCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 166,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [KaryawanColors.primaryLight, KaryawanColors.primary],
        ),
        borderRadius: BorderRadius.circular(KaryawanRadius.hero),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 12,
            bottom: 10,
            width: 112,
            height: 112,
            child: _KaryawanHeroIllustration(),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 210),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: KaryawanTextStyles.cardTitle.copyWith(
                      color: KaryawanColors.white,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: KaryawanTextStyles.label.copyWith(
                      color: KaryawanColors.white.withValues(alpha: 0.90),
                    ),
                  ),
                  const Spacer(),
                  KaryawanPressable(
                    onTap: onPressed,
                    borderRadius: 999,
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: KaryawanColors.title,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            buttonLabel,
                            style: KaryawanTextStyles.label.copyWith(
                              color: KaryawanColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: KaryawanColors.white,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KaryawanHeroIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          right: 4,
          bottom: 8,
          child: Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              color: KaryawanColors.amber,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.check_rounded,
              color: KaryawanColors.title,
              size: 30,
            ),
          ),
        ),
        Positioned(
          left: 4,
          top: 12,
          child: Transform.rotate(
            angle: -0.12,
            child: Container(
              width: 64,
              height: 82,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: KaryawanColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 5,
                    decoration: BoxDecoration(
                      color: KaryawanColors.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(
                    4,
                    (index) => Container(
                      width: 36 - index * 4,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 5),
                      decoration: BoxDecoration(
                        color: KaryawanColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
