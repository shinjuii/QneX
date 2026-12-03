import 'package:flutter/material.dart';

import '../theme/karyawan_theme.dart';

class KaryawanPageTransitionsBuilder extends PageTransitionsBuilder {
  const KaryawanPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return const CupertinoPageTransitionsBuilder().buildTransitions(
        route,
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }

    final fade = CurvedAnimation(
      parent: animation,
      curve: KaryawanMotion.enter,
    );
    final offset = Tween<Offset>(
      begin: const Offset(24 / 360, 0),
      end: Offset.zero,
    ).animate(fade);
    final scale = Tween<double>(begin: 0.98, end: 1).animate(fade);

    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: offset,
        child: ScaleTransition(scale: scale, child: child),
      ),
    );
  }
}

Route<T> karyawanRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: KaryawanMotion.normal,
    reverseTransitionDuration: KaryawanMotion.normal,
    pageBuilder: (context, animation, secondaryAnimation) {
      return Theme(data: KaryawanTheme.light, child: page);
    },
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (Theme.of(context).platform == TargetPlatform.iOS) {
        return const CupertinoPageTransitionsBuilder().buildTransitions(
          PageRouteBuilder<T>(pageBuilder: (_, __, ___) => child),
          context,
          animation,
          secondaryAnimation,
          child,
        );
      }

      final fade = CurvedAnimation(
        parent: animation,
        curve: KaryawanMotion.enter,
      );
      final offset = Tween<Offset>(
        begin: const Offset(24 / 360, 0),
        end: Offset.zero,
      ).animate(fade);
      final scale = Tween<double>(begin: 0.98, end: 1).animate(fade);

      return FadeTransition(
        opacity: fade,
        child: SlideTransition(
          position: offset,
          child: ScaleTransition(scale: scale, child: child),
        ),
      );
    },
  );
}
