import 'package:flutter/material.dart';

/// Subtle dark code-editor grid background with soft top-center glow.
class TerminalBackground extends StatelessWidget {
  const TerminalBackground({
    super.key,
    required this.child,
    this.errorFlash = 0.0,
  });

  final Widget child;

  /// Opacity [0..1] for red error flash overlay when hitting a bug.
  final double errorFlash;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xFF0B0F17)),
        const CustomPaint(painter: _TerminalGridPainter()),
        if (errorFlash > 0)
          IgnorePointer(
            child: ColoredBox(
              color: Color.fromRGBO(255, 70, 70, errorFlash * 0.25),
            ),
          ),
        child,
      ],
    );
  }
}

class _TerminalGridPainter extends CustomPainter {
  const _TerminalGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bgShader = RadialGradient(
      center: const Alignment(0, -0.65),
      radius: 1.1,
      colors: [
        const Color(0xFF132238).withValues(alpha: 0.75),
        const Color(0xFF0B0F17),
      ],
    ).createShader(Offset.zero & size);

    canvas.drawRect(Offset.zero & size, Paint()..shader = bgShader);

    final linePaint = Paint()
      ..color = const Color(0xFF1E293B).withValues(alpha: 0.35)
      ..strokeWidth = 1.0;

    const step = 32.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TerminalGridPainter oldDelegate) => false;
}
