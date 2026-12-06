import 'package:flutter/material.dart';

class PageRoute3D<T> extends PageRouteBuilder<T> {
  PageRoute3D({required WidgetBuilder builder})
    : super(
        transitionDuration: const Duration(milliseconds: 450),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, _, _) => builder(context),
        transitionsBuilder: (context, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: AnimatedBuilder(
              animation: curved,
              child: child,
              builder: (context, child) {
                final t = 1 - curved.value;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(0.2 * t)
                    ..scaleByDouble(1 - 0.05 * t, 1 - 0.05 * t, 1, 1),
                  child: child,
                );
              },
            ),
          );
        },
      );
}
