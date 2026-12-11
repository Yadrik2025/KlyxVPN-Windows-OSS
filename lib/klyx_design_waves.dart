// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Decorative glows have transparent edges; they never end as hard stripes.
class KlyxBackgroundWaves extends CustomPainter {
  const KlyxBackgroundWaves();

  @override
  void paint(Canvas canvas, Size size) {
    // Keep all drawing away from the window boundaries and rounded corners.
    final topGlow = Rect.fromCenter(
      center: Offset(size.width * .84, size.height * .085),
      width: size.width * .35,
      height: size.height * .30,
    );
    canvas.drawOval(
      topGlow,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x148AC8FD), Color(0x078AC8FD), Color(0x008AC8FD)],
          stops: [0, .48, 1],
        ).createShader(topGlow),
    );
    final bottomGlow = Rect.fromCenter(
      center: Offset(size.width * .72, size.height * .86),
      width: size.width * .38,
      height: size.height * .18,
    );
    canvas.drawOval(
      bottomGlow,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x1384C7F6), Color(0x0484C7F6), Color(0x0084C7F6)],
          stops: [0, .45, 1],
        ).createShader(bottomGlow),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class KlyxSidebarWaves extends CustomPainter {
  const KlyxSidebarWaves();

  @override
  void paint(Canvas canvas, Size size) {
    // Soft inner glow instead of a curved polygon cut off behind the version card.
    final glow = Rect.fromCenter(
      center: Offset(size.width * .55, size.height * .73),
      width: size.width * .82,
      height: size.height * .26,
    );
    canvas.drawOval(
      glow,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x104B9CE9), Color(0x064B9CE9), Color(0x004B9CE9)],
          stops: [0, .48, 1],
        ).createShader(glow),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class KlyxConnectionSheen extends CustomPainter {
  const KlyxConnectionSheen();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final inner = Rect.fromLTWH(w * .04, h * .04, w * .92, h * .92);
    canvas.drawOval(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = const Color(0x72FFFFFF),
    );
    final gloss = Rect.fromLTWH(w * .10, -h * .16, w * .83, h * .78);
    canvas.drawOval(
      gloss,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x28FFFFFF), Color(0x03FFFFFF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(gloss),
    );
    final wave = Path()
      ..moveTo(0, h * .79)
      ..cubicTo(w * .24, h * .67, w * .50, h * 1.00, w, h * .68)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      wave,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x138BFEFF), Color(0x4C6FE7FF)],
        ).createShader(Rect.fromLTWH(0, h * .65, w, h * .35)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
