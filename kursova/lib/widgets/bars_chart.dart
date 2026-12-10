import 'package:flutter/material.dart';

class Bar {
  final String label;
  final int value;
  const Bar(this.label, this.value);
}

class BarsChart extends StatelessWidget {
  final List<Bar> bars;
  final int? target;
  final Color color;
  final double height;

  const BarsChart({
    super.key,
    required this.bars,
    required this.color,
    this.target,
    this.height = 160,
  });

  @override
  Widget build(BuildContext context) {
    final values = bars.map((b) => b.value).join(', ');
    return Semantics(
      label: 'Діаграма: $values${target != null ? '; мета $target' : ''}',
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _BarsPainter(
            bars,
            target,
            color,
            Theme.of(context).textTheme.bodySmall!,
          ),
        ),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  final List<Bar> bars;
  final int? target;
  final Color color;
  final TextStyle textStyle;

  _BarsPainter(this.bars, this.target, this.color, this.textStyle);

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;
    const labelH = 20.0, valueH = 16.0;
    final plotH = size.height - labelH - valueH;
    var maxV = bars.map((b) => b.value).fold<int>(0, (a, b) => a > b ? a : b);
    if (target != null && target! > maxV) maxV = target!;
    if (maxV == 0) maxV = 1;

    final slot = size.width / bars.length;
    final barW = slot * 0.56;
    double y(num v) => valueH + plotH * (1 - v / maxV);

    for (final (i, b) in bars.indexed) {
      final x = slot * i + (slot - barW) / 2;
      final reached = target == null || b.value >= target!;
      final r = RRect.fromRectAndCorners(
        Rect.fromLTRB(x, y(b.value), x + barW, valueH + plotH),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      );
      canvas.drawRRect(
        r,
        Paint()..color = reached ? color : color.withValues(alpha: 0.35),
      );
      _text(
        canvas,
        '${b.value}',
        Offset(x + barW / 2, y(b.value) - 15),
        bold: true,
      );
      _text(canvas, b.label, Offset(x + barW / 2, size.height - labelH + 4));
    }

    canvas.drawLine(
      Offset(0, valueH + plotH),
      Offset(size.width, valueH + plotH),
      Paint()..color = Colors.black26,
    );

    if (target != null) {
      final ty = y(target!);
      final dash = Paint()
        ..color = Colors.black54
        ..strokeWidth = 1.2;
      for (var x = 0.0; x < size.width; x += 8) {
        canvas.drawLine(Offset(x, ty), Offset(x + 4, ty), dash);
      }
    }
  }

  void _text(Canvas c, String s, Offset center, {bool bold = false}) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: textStyle.copyWith(
          fontWeight: bold ? FontWeight.w600 : null,
          fontSize: 11,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, center - Offset(tp.width / 2, 0));
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.bars != bars || old.target != target || old.color != color;
}
