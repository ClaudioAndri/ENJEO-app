import 'package:flutter/material.dart';

import '../route/places.dart';

/// Photo d'un lieu (assets/places/<id>.jpg). Si la photo n'est pas encore
/// ajoutée au projet, un paysage dessiné par code s'affiche à la place.
class PlacePhoto extends StatelessWidget {
  const PlacePhoto({super.key, required this.place, this.radius = 12});

  final Place place;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.expand(
        child: Image.asset(
          place.photoAsset,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => BiomeArt(biome: place.biome),
        ),
      ),
    );
  }
}

class _Palette {
  const _Palette(this.skyTop, this.skyBottom, this.hillA, this.hillB);
  final Color skyTop;
  final Color skyBottom;
  final Color hillA;
  final Color hillB;
}

const List<_Palette> _palettes = [
  _Palette(Color(0xFF8FD3F4), Color(0xFFE8F6D0), Color(0xFF88C558), Color(0xFF6BAF47)),
  _Palette(Color(0xFF9AD6C0), Color(0xFFD8F0D0), Color(0xFF3F8F5B), Color(0xFF1F5A3B)),
  _Palette(Color(0xFFF6C78A), Color(0xFFFFE9C0), Color(0xFFD98B45), Color(0xFFC27237)),
  _Palette(Color(0xFFB8D0D6), Color(0xFFE6EEE8), Color(0xFF93A08A), Color(0xFF627059)),
  _Palette(Color(0xFF35C4DC), Color(0xFFBFF0F0), Color(0xFFF0DCA8), Color(0xFF7BE3E6)),
  _Palette(Color(0xFFF08A5D), Color(0xFFFFE0A0), Color(0xFFD98A3E), Color(0xFFB9692D)),
];

/// Paysage simple dessiné par code (remplace une photo manquante).
class BiomeArt extends StatelessWidget {
  const BiomeArt({super.key, required this.biome});
  final int biome;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(painter: _BiomePainter(_palettes[biome % _palettes.length])),
    );
  }
}

class _BiomePainter extends CustomPainter {
  _BiomePainter(this.pal);
  final _Palette pal;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final h = s.height;
    final sky = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [pal.skyTop, pal.skyBottom],
        ).createShader(sky),
    );
    canvas.drawCircle(
      Offset(w * 0.72, h * 0.3),
      h * 0.16,
      Paint()..color = const Color(0xCCFFF3B0),
    );
    canvas.drawOval(
      Rect.fromLTWH(-w * 0.2, h * 0.55, w * 0.9, h * 0.8),
      Paint()..color = pal.hillA,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.3, h * 0.65, w * 0.95, h * 0.8),
      Paint()..color = pal.hillB,
    );
  }

  @override
  bool shouldRepaint(covariant _BiomePainter old) => old.pal != pal;
}
