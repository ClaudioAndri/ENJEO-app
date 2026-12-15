import 'package:flutter_test/flutter_test.dart';
import 'package:enjeo/route/places.dart';
import 'package:enjeo/route/route_config.dart';

void main() {
  test('catalogue : identifiants uniques, 6 chefs-lieux', () {
    expect(kPlaces.map((p) => p.id).toSet().length, kPlaces.length);
    expect(kPlaces.where((p) => p.capital).length, 6);
    for (final p in kPlaces) {
      expect(p.biome, inInclusiveRange(0, 5));
    }
  });

  test('parcours par défaut valide, G = chef-lieu', () {
    final r = RouteConfig.defaultRoute();
    expect(r.isValid, isTrue);
    expect(r.place(6).capital, isTrue);
    expect(RouteConfig.parse(r.encode()).ids, r.ids);
  });

  test('parcours invalides refusés', () {
    final r = RouteConfig.defaultRoute();
    expect(r.withPlace(6, 'isalo').isValid, isFalse); // G non chef-lieu
    expect(r.withPlace(1, 'antananarivo').isValid, isFalse); // doublon
    // un parcours enregistré invalide est remplacé par le parcours par défaut
    expect(RouteConfig.parse('x,y').ids, r.ids);
    expect(RouteConfig.parse(null).ids, r.ids);
  });

  test('décor lié au lieu d\'arrivée de chaque étape', () {
    final r = RouteConfig.defaultRoute();
    for (var seg = 0; seg < 6; seg++) {
      expect(r.biomeOfRow(5 - seg), r.place(seg + 1).biome);
    }
  });
}
