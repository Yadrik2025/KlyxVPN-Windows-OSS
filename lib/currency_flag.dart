import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class CurrencyFlag extends StatelessWidget {
  const CurrencyFlag(this.code, {super.key});
  final String code;
  @override
  Widget build(BuildContext context) => Semantics(
    label: code,
    image: true,
    child: ClipRRect(
    borderRadius: BorderRadius.circular(3),
    child: CustomPaint(size: const Size(25, 17), painter: _FlagPainter(code.toUpperCase())),
    ),
  );
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter(this.code);
  final String code;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 30, size.height / 20);
    void rect(double x, double y, double w, double h, Color c) =>
        canvas.drawRect(Rect.fromLTWH(x, y, w, h), Paint()..color = c);
    const white = Colors.white,
        red = Color(0xffc81e3a),
        blue = Color(0xff164b9b);
    switch (code) {
      case 'UAH':
        rect(0, 0, 30, 10, const Color(0xff1765c1));
        rect(0, 10, 30, 10, const Color(0xffffd84a));
      case 'PLN':
        rect(0, 0, 30, 10, white);
        rect(0, 10, 30, 10, red);
      case 'USD':
        rect(0, 0, 30, 20, white);
        for (var i = 0; i < 13; i += 2) {
          rect(0, i * 20 / 13, 30, 20 / 13, red);
        }
        rect(0, 0, 13, 11, blue);
        for (var y = 0; y < 9; y++) {
          final n = y.isEven ? 6 : 5;
          for (var x = 0; x < n; x++) {
            canvas.drawCircle(
              Offset(((y.isEven ? 1 : 2) + x * 2).toDouble(), 0.7 + y * 1.2),
              .35,
              Paint()..color = white,
            );
          }
        }
      case 'GBP':
        rect(0, 0, 30, 20, blue);
        for (final width in [4.0, 1.5]) {
          final pen = Paint()
            ..color = (width == 4 ? white : red)
            ..strokeWidth = width;
          canvas.drawLine(Offset.zero, const Offset(30, 20), pen);
          canvas.drawLine(const Offset(0, 20), const Offset(30, 0), pen);
        }
        rect(0, 7, 30, 6, white);
        rect(12, 0, 6, 20, white);
        rect(0, 8.5, 30, 3, red);
        rect(13.5, 0, 3, 20, red);
      case 'EUR':
        rect(0, 0, 30, 20, blue);
        for (var i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          final center = Offset(15 + 6 * math.cos(a), 10 + 6 * math.sin(a));
          final star = Path();
          for (var j = 0; j < 10; j++) {
            final theta = j * math.pi / 5 - math.pi / 2;
            final r = j.isEven ? 1.05 : .45;
            final x = center.dx + r * math.cos(theta),
                y = center.dy + r * math.sin(theta);
            if (j == 0) {
              star.moveTo(x, y);
            } else {
              star.lineTo(x, y);
            }
          }
          canvas.drawPath(
            star..close(),
            Paint()..color = const Color(0xffffd84a),
          );
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FlagPainter oldDelegate) =>
      code != oldDelegate.code;
}
