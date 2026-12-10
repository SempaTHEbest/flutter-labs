import 'package:flutter/material.dart';

import '../theme.dart';

class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _BrandPainter()),
  );
}

class _BrandPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final bg = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(s * 0.26),
    );
    canvas.drawRRect(
      bg,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Brand.teal, Brand.tealDark],
        ).createShader(Offset.zero & size),
    );
    final steps = Path()
      ..moveTo(s * 0.20, s * 0.76)
      ..lineTo(s * 0.20, s * 0.62)
      ..lineTo(s * 0.40, s * 0.62)
      ..lineTo(s * 0.40, s * 0.48)
      ..lineTo(s * 0.60, s * 0.48)
      ..lineTo(s * 0.60, s * 0.34)
      ..lineTo(s * 0.80, s * 0.34)
      ..lineTo(s * 0.80, s * 0.76)
      ..close();
    canvas.drawPath(steps, Paint()..color = Colors.white);
    canvas.drawCircle(
      Offset(s * 0.70, s * 0.21),
      s * 0.085,
      Paint()..color = Brand.amber,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
