import 'package:flutter_test/flutter_test.dart';
import 'package:enjeo/route/places.dart';
import 'package:enjeo/route/route_config.dart';

void main() {
  final capitals = kPlaces.where((p) => p.capital).toList();

  test('catalogue : identifiants uniques, 6 chefs-lieux', () {
    expect(kPlaces.map((p) => p.id).toSet().length, kPlaces.length);
    expect(capitals.length, 6);
    for (final p in kPlaces) {
      expect(p.biome, inInclusiveRange(0, 5));
    }
  });

  test('Antananarivo → Toliara suit la RN7', () {
    final r = RouteConfig.between('antananarivo', 'toliara')!;
    expect(r.ids, [
      'antananarivo',
      'antsirabe',
      'ambositra',
      'fianarantsoa',
      'ihosy',
      'isalo',
      'toliara',
    ]);
  });

  test('chaque couple de chefs-lieux donne un parcours valide', () {
    for (final a in capitals) {
      for (final b in capitals) {
        final r = RouteConfig.between(a.id, b.id);
        if (a.id == b.id) {
          expect(r, isNull);
        } else {
          expect(r, isNotNull, reason: '${a.id} → ${b.id}');
          expect(r!.isValid, isTrue, reason: '${a.id} → ${b.id}');
          expect(r.ids.first, a.id);
          expect(r.ids.last, b.id);
        }
      }
    }
  });

  test('le sens inverse repasse par les mêmes villes si le trajet est court', () {
    final ab = RouteConfig.between('antananarivo', 'fianarantsoa')!;
    final ba = RouteConfig.between('fianarantsoa', 'antananarivo')!;
    expect(ba.ids, ab.ids.reversed.toList());
  });

  test('enregistrement et valeurs invalides', () {
    final r = RouteConfig.between('toamasina', 'mahajanga')!;
    expect(RouteConfig.parse(r.encode()).ids, r.ids);
    final d = RouteConfig.defaultRoute().ids;
    expect(RouteConfig.parse('x,y').ids, d);
    expect(RouteConfig.parse('isalo,toliara').ids, d); // A doit être un chef-lieu
    expect(RouteConfig.parse(null).ids, d);
    expect(RouteConfig.between('antananarivo', 'isalo'), isNull);
  });

  test('décor lié au lieu d\'arrivée de chaque étape', () {
    final r = RouteConfig.defaultRoute();
    for (var seg = 0; seg < 6; seg++) {
      expect(r.biomeOfRow(5 - seg), r.place(seg + 1).biome);
    }
  });
}
