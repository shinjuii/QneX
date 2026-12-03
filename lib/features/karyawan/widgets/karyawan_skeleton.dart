import 'package:flutter/material.dart';

import '../theme/karyawan_theme.dart';

class KaryawanSkeleton extends StatefulWidget {
  const KaryawanSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius = 10,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  State<KaryawanSkeleton> createState() => _KaryawanSkeletonState();
}

class _KaryawanSkeletonState extends State<KaryawanSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: KaryawanMotion.slow,
    );
    _opacity = Tween<double>(begin: 0.45, end: 0.82).animate(
      CurvedAnimation(parent: _controller, curve: KaryawanMotion.bidirectional),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _controller.duration = KaryawanMotion.duration(
      context,
      KaryawanMotion.slow,
    );

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _opacity,
        builder: (context, child) {
          return Opacity(
            opacity: _opacity.value,
            child: Container(
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                color: KaryawanColors.ownerNavGrey,
                borderRadius: BorderRadius.circular(widget.borderRadius),
              ),
            ),
          );
        },
      ),
    );
  }
}
