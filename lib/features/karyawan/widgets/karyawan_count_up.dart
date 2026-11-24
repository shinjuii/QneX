import 'package:flutter/material.dart';

import '../theme/karyawan_theme.dart';

class KaryawanCountUp extends StatefulWidget {
  const KaryawanCountUp({
    super.key,
    required this.value,
    required this.builder,
  });

  final num value;
  final Widget Function(BuildContext context, num value) builder;

  @override
  State<KaryawanCountUp> createState() => _KaryawanCountUpState();
}

class _KaryawanCountUpState extends State<KaryawanCountUp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _animation = ConstantTween<double>(0).animate(_controller);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _start();
  }

  @override
  void didUpdateWidget(covariant KaryawanCountUp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _start();
    }
  }

  void _start() {
    final duration = KaryawanMotion.duration(context, KaryawanMotion.countUp);
    _controller.duration = duration;
    _animation = Tween<double>(begin: 0, end: widget.value.toDouble()).animate(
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
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) => widget.builder(context, _animation.value),
    );
  }
}
