// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Painted flags: Windows does not consistently render regional-indicator
/// emoji and may show country letters instead of flag glyphs.
class CountryFlag extends StatelessWidget {
  const CountryFlag({
    super.key,
    required this.countryCode,
    this.width = 29,
    this.height = 20,
  });

  final String countryCode;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final code = countryCode.toUpperCase();
    if (!const {'PL', 'NL', 'US', 'UA', 'DE', 'FR', 'GB'}.contains(code)) {
      final label = RegExp(r'^[A-Z]{2}$').hasMatch(code) ? code : '🌐';
      return Semantics(
        label: 'Location $code',
        image: true,
        child: Container(
          width: width,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xffe9f2ff),
            border: Border.all(color: const Color(0xffb8cbed)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xff174475),
              fontSize: width <= 25 ? 10 : 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
    }
    return Semantics(
      label: 'Flag $code',
      image: true,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0x28718a9e)),
          borderRadius: BorderRadius.circular(3),
        ),
        clipBehavior: Clip.antiAlias,
        child: CustomPaint(
          key: ValueKey('country-flag-$code'),
          painter: CountryFlagPainter(code),
        ),
      ),
    );
  }
}

class CountryFlagPainter extends CustomPainter {
  const CountryFlagPainter(this.code);
  final String code;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    void rect(Color color, double x, double y, double width, double height) {
      canvas.drawRect(
        Rect.fromLTWH(x, y, width, height),
        Paint()..color = color,
      );
    }

    rect(Colors.white, 0, 0, w, h);
    switch (code) {
      case 'UA':
        rect(const Color(0xff0057b7), 0, 0, w, h / 2);
        rect(const Color(0xffffd700), 0, h / 2, w, h / 2);
      case 'DE':
        rect(Colors.black, 0, 0, w, h / 3);
        rect(const Color(0xffdd0000), 0, h / 3, w, h / 3);
        rect(const Color(0xffffce00), 0, h * 2 / 3, w, h / 3);
      case 'FR':
        rect(const Color(0xff0055a4), 0, 0, w / 3, h);
        rect(const Color(0xffef4135), w * 2 / 3, 0, w / 3, h);
      case 'GB':
        rect(const Color(0xff012169), 0, 0, w, h);
        for (final width in [h * .22, h * .08]) {
          final pen = Paint()
            ..color = (width > h * .1 ? Colors.white : const Color(0xffc8102e))
            ..strokeWidth = width;
          canvas.drawLine(Offset.zero, Offset(w, h), pen);
          canvas.drawLine(Offset(w, 0), Offset(0, h), pen);
        }
        rect(Colors.white, 0, h * .35, w, h * .3);
        rect(Colors.white, w * .4, 0, w * .2, h);
        rect(const Color(0xffc8102e), 0, h * .41, w, h * .18);
        rect(const Color(0xffc8102e), w * .44, 0, w * .12, h);
      case 'PL':
        rect(const Color(0xffdc143c), 0, h / 2, w, h / 2);
      case 'NL':
        rect(const Color(0xffae1c28), 0, 0, w, h / 3);
        rect(const Color(0xff21468b), 0, h * 2 / 3, w, h / 3);
      case 'US':
        const stripe = Color(0xffb22234);
        const navy = Color(0xff3c3b6e);
        for (var i = 0; i < 13; i++) {
          if (i.isEven) rect(stripe, 0, i * h / 13, w, h / 13 + 0.08);
        }
        const cantonWidth = 0.4;
        const cantonHeight = 7 / 13;
        rect(navy, 0, 0, w * cantonWidth, h * cantonHeight);
        // 50 stars, simplified to sharp white dots at icon scale.
        final paint = Paint()..color = Colors.white;
        for (var row = 0; row < 9; row++) {
          final count = row.isEven ? 6 : 5;
          for (var col = 0; col < count; col++) {
            final x =
                w * cantonWidth * (col + 0.5 + (row.isEven ? 0 : 0.5)) / 6;
            final y = h * cantonHeight * (row + 0.5) / 9;
            canvas.drawCircle(Offset(x, y), h * 0.011, paint);
          }
        }
    }
  }

  @override
  bool shouldRepaint(covariant CountryFlagPainter oldDelegate) =>
      code != oldDelegate.code;
}
