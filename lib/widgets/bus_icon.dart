import 'package:flutter/material.dart';

/// Taxi-brousse « jouet » en 3D (projection oblique) dessiné par code :
/// face latérale, toit et face avant visibles, passagers sur le toit.
/// Le bus regarde vers la droite ; retourner horizontalement pour l'autre sens.
class BusIcon extends StatelessWidget {
  const BusIcon({
    super.key,
    required this.color,
    required this.dark,
    this.width = 44,
  });

  final Color color;
  final Color dark;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 0.72,
      child: CustomPaint(painter: _BusPainter(color, dark)),
    );
  }
}

const List<Color> _passengers = [
  Color(0xFFA05ADC),
  Color(0xFFE64646),
  Color(0xFF46C8E6),
  Color(0xFFFAC828),
  Color(0xFF5AC85A),
  Color(0xFFF06EAA),
];

class _BusPainter extends CustomPainter {
  _BusPainter(this.color, this.dark);
  final Color color;
  final Color dark;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final h = s.height;
    double x(double v) => v * w;
    double y(double v) => v * h;
    Offset p(double a, double b) => Offset(a * w, b * h);
    Path poly(List<Offset> pts) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        path.lineTo(pts[i].dx, pts[i].dy);
      }
      return path..close();
    }

    final light = Color.lerp(color, Colors.white, 0.4)!;
    final mid = Color.lerp(color, dark, 0.5)!;
    const glassColor = Color(0xFFBEE4F5);

    // ombre au sol
    canvas.drawOval(
      Rect.fromLTRB(x(0.02), y(0.86), x(0.96), y(0.99)),
      Paint()..color = const Color(0x46000000),
    );

    // face supérieure (toit)
    canvas.drawPath(
      poly([p(0.03, 0.40), p(0.69, 0.40), p(0.93, 0.28), p(0.27, 0.28)]),
      Paint()..color = light,
    );
    // face avant
    canvas.drawPath(
      poly([p(0.69, 0.40), p(0.93, 0.28), p(0.93, 0.72), p(0.69, 0.84)]),
      Paint()..color = mid,
    );

    // face latérale en dégradé
    final sideRect = Rect.fromLTRB(x(0.03), y(0.40), x(0.69), y(0.84));
    final side = RRect.fromRectAndRadius(sideRect, Radius.circular(x(0.05)));
    canvas.drawRRect(
      side,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [light, color, dark],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(sideRect),
    );
    canvas.drawRRect(
      side,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = x(0.012)
        ..color = dark,
    );

    // fenêtres latérales
    final glass = Paint()..color = glassColor;
    final glassEdge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = x(0.006)
      ..color = dark;
    for (var i = 0; i < 4; i++) {
      final r = RRect.fromRectAndRadius(
        Rect.fromLTRB(x(0.08 + i * 0.14), y(0.47), x(0.19 + i * 0.14), y(0.61)),
        Radius.circular(x(0.02)),
      );
      canvas.drawRRect(r, glass);
      canvas.drawRRect(r, glassEdge);
    }

    // bande blanche
    canvas.drawRect(
      Rect.fromLTRB(x(0.04), y(0.68), x(0.68), y(0.70)),
      Paint()..color = const Color(0xE6FFFFFF),
    );

    // pare-brise sur la face avant
    canvas.drawPath(
      poly([p(0.72, 0.435), p(0.90, 0.345), p(0.90, 0.52), p(0.72, 0.585)]),
      glass,
    );
    // pare-chocs et phares
    canvas.drawPath(
      poly([p(0.69, 0.80), p(0.93, 0.68), p(0.93, 0.72), p(0.69, 0.84)]),
      Paint()..color = const Color(0xFF96969E),
    );
    final lamp = Paint()..color = const Color(0xFFFFEC96);
    canvas.drawOval(Rect.fromLTRB(x(0.723), y(0.64), x(0.767), y(0.72)), lamp);
    canvas.drawOval(Rect.fromLTRB(x(0.843), y(0.58), x(0.887), y(0.66)), lamp);

    // roues
    final tyre = Paint()..color = const Color(0xFF19191E);
    final hub = Paint()..color = const Color(0xFFD0D0D6);
    for (final cx in [0.20, 0.52]) {
      canvas.drawOval(
          Rect.fromLTRB(x(cx - 0.095), y(0.71), x(cx + 0.095), y(0.97)), tyre);
      canvas.drawOval(
          Rect.fromLTRB(x(cx - 0.04), y(0.785), x(cx + 0.04), y(0.895)), hub);
    }

    // passagers sur le toit (bras en l'air)
    for (var i = 0; i < _passengers.length; i++) {
      final c = _passengers[i];
      final d = Color.lerp(c, Colors.black, 0.25)!;
      final cx = 0.20 + i * 0.105;
      const base = 0.355;
      final arm = Paint()
        ..color = c
        ..strokeWidth = x(0.018)
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(p(cx - 0.03, base - 0.13), p(cx - 0.062, base - 0.23), arm);
      canvas.drawLine(p(cx + 0.03, base - 0.13), p(cx + 0.062, base - 0.23), arm);
      final body = RRect.fromRectAndRadius(
        Rect.fromLTRB(x(cx - 0.032), y(base - 0.17), x(cx + 0.032), y(base)),
        Radius.circular(x(0.03)),
      );
      canvas.drawRRect(body, Paint()..color = c);
      canvas.drawRRect(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = x(0.005)
          ..color = d,
      );
      final head = Rect.fromLTRB(x(cx - 0.036), y(base - 0.29), x(cx + 0.036), y(base - 0.29 + 0.13));
      canvas.drawOval(head, Paint()..color = Color.lerp(c, Colors.white, 0.15)!);
      canvas.drawOval(
        head,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = x(0.005)
          ..color = d,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BusPainter old) =>
      old.color != color || old.dark != dark;
}
