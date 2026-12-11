// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Soft layered wallpaper matching the Android visual identity.
/// Pure canvas painting — no downloaded assets or additional GPU textures.
class KlyxPastelBackground extends CustomPainter {
  const KlyxPastelBackground({required this.dark});
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Offset.zero & size;
    canvas.drawRect(
      full,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xff111a33), Color(0xff162542), Color(0xff192750)]
              : const [Color(0xfffcfbff), Color(0xfff0f3ff), Color(0xffe6ebff)],
        ).createShader(full),
    );

    void wave({
      required double startY,
      required double ctrlY,
      required double endY,
      required Color start,
      required Color end,
    }) {
      final path = Path()
        ..moveTo(0, startY)
        ..cubicTo(
          size.width * .32,
          ctrlY,
          size.width * .68,
          endY + size.height * .18,
          size.width,
          endY,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: [start, end],
          ).createShader(full),
      );
    }

    wave(
      startY: size.height * .94,
      ctrlY: size.height * .81,
      endY: size.height * .88,
      start: dark ? const Color(0x20404e9a) : const Color(0x1e667bef),
      end: dark ? const Color(0x181b80e4) : const Color(0x2867b8ff),
    );
    wave(
      startY: size.height * .98,
      ctrlY: size.height * .90,
      endY: size.height * .95,
      start: dark ? const Color(0x22245a95) : const Color(0x20b1bbff),
      end: dark ? const Color(0x223447bd) : const Color(0x1867a4fb),
    );

    final glow = Rect.fromCenter(
      center: Offset(size.width * .80, size.height * .30),
      width: size.width * .75,
      height: size.height * .65,
    );
    canvas.drawOval(
      glow,
      Paint()
        ..shader = RadialGradient(
          colors: dark
              ? const [Color(0x2a6478c9), Color(0x006478c9)]
              : const [Color(0x24b8bfff), Color(0x00b8bfff)],
        ).createShader(glow),
    );
  }

  @override
  bool shouldRepaint(covariant KlyxPastelBackground oldDelegate) =>
      dark != oldDelegate.dark;
}
