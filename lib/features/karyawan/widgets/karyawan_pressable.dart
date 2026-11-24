import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/karyawan_theme.dart';

class KaryawanPressable extends StatefulWidget {
  const KaryawanPressable({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = 16,
    this.haptic = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final bool haptic;

  @override
  State<KaryawanPressable> createState() => _KaryawanPressableState();
}

class _KaryawanPressableState extends State<KaryawanPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: KaryawanMotion.fast,
      lowerBound: 0.97,
      upperBound: 1,
      value: 1,
    );
    _scale = CurvedAnimation(
      parent: _controller,
      curve: KaryawanMotion.bidirectional,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _press() async {
    if (widget.onTap == null) return;
    await _controller.reverse();
  }

  Future<void> _release() async {
    if (widget.onTap == null) return;
    await _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    final duration = KaryawanMotion.duration(context, KaryawanMotion.fast);
    _controller.duration = duration;

    return ScaleTransition(
      scale: _scale,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap == null
              ? null
              : () {
                  if (widget.haptic) {
                    HapticFeedback.lightImpact();
                  }
                  widget.onTap!();
                },
          onTapDown: (_) => _press(),
          onTapCancel: _release,
          onTapUp: (_) => _release(),
          borderRadius: BorderRadius.circular(widget.borderRadius),
          splashColor: KaryawanColors.primary.withValues(alpha: 0.10),
          highlightColor: KaryawanColors.primary.withValues(alpha: 0.04),
          child: widget.child,
        ),
      ),
    );
  }
}
