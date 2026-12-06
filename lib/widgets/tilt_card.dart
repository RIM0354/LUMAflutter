import 'package:flutter/material.dart';

class TiltCard extends StatefulWidget {
  final Widget child;
  final double maxAngle;

  const TiltCard({super.key, required this.child, this.maxAngle = 0.14});

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard> {
  Offset _tilt = Offset.zero;
  bool _hover = false;

  void _onHover(PointerEvent event) {
    final size = context.size;
    if (size == null || size.isEmpty) return;
    setState(() {
      _hover = true;
      _tilt = Offset(
        (event.localPosition.dx / size.width) * 2 - 1,
        (event.localPosition.dy / size.height) * 2 - 1,
      );
    });
  }

  void _onExit(PointerEvent event) => setState(() {
    _hover = false;
    _tilt = Offset.zero;
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: _onHover,
      onExit: _onExit,
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(end: _tilt),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        builder: (context, tilt, child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(-tilt.dy * widget.maxAngle)
            ..rotateY(tilt.dx * widget.maxAngle),
          child: child,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            boxShadow: [
              if (_hover)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
