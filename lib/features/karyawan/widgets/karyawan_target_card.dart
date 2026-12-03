import 'package:flutter/material.dart';

import '../theme/karyawan_theme.dart';
import 'karyawan_status_badge.dart';

class KaryawanTargetCard extends StatefulWidget {
  const KaryawanTargetCard({super.key, required this.percent});

  final int percent;

  @override
  State<KaryawanTargetCard> createState() => _KaryawanTargetCardState();
}

class _KaryawanTargetCardState extends State<KaryawanTargetCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _start();
  }

  @override
  void didUpdateWidget(covariant KaryawanTargetCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.percent != widget.percent) {
      _start();
    }
  }

  void _start() {
    final duration = KaryawanMotion.duration(context, KaryawanMotion.progress);
    _controller.duration = duration;
    _progress = Tween<double>(begin: 0, end: widget.percent.clamp(0, 100) / 100)
        .animate(
          CurvedAnimation(parent: _controller, curve: KaryawanMotion.enter),
        );
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 148,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KaryawanColors.card,
        borderRadius: BorderRadius.circular(KaryawanRadius.card),
        border: Border.all(color: KaryawanColors.border),
      ),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _progress,
            builder: (context, child) {
              return SizedBox(
                width: 92,
                height: 92,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    RepaintBoundary(
                      child: SizedBox.square(
                        dimension: 92,
                        child: CircularProgressIndicator(
                          value: _progress.value,
                          strokeWidth: 9,
                          backgroundColor: KaryawanColors.successBackground,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            KaryawanColors.successAccent,
                          ),
                        ),
                      ),
                    ),
                    Text(
                      '${widget.percent}',
                      style: KaryawanTextStyles.statistic,
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Usaha kamu sehat', style: KaryawanTextStyles.cardTitle),
                const SizedBox(height: 4),
                Text('Target hari ini', style: KaryawanTextStyles.label),
                const SizedBox(height: 4),
                Text(
                  'Tinggal sedikit lagi. Pertahankan ya!',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: KaryawanTextStyles.label.copyWith(
                    color: KaryawanColors.secondary,
                  ),
                ),
                const SizedBox(height: 6),
                const KaryawanStatusBadge(
                  label: 'Hampir tercapai',
                  tone: KaryawanBadgeTone.success,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
