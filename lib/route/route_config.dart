import 'places.dart';

/// Parcours choisi : 7 lieux A, B, C, D, E, F, G (6 étapes).
/// Les règles du jeu ne changent pas : seuls les noms et les décors dépendent
/// du parcours. G doit être un chef-lieu de province.
class RouteConfig {
  RouteConfig(List<String> ids) : ids = List.unmodifiable(ids);

  final List<String> ids;

  /// Parcours utilisé par la partie en cours (et proposé par défaut).
  static RouteConfig current = RouteConfig.defaultRoute();

  static RouteConfig defaultRoute() => RouteConfig(const [
        'antananarivo',
        'andasibe',
        'isalo',
        'bemaraha',
        'nosybe',
        'baobabs',
        'mahajanga',
      ]);

  /// Lit un parcours enregistré ; retourne le parcours par défaut si invalide.
  static RouteConfig parse(String? raw) {
    if (raw == null || raw.isEmpty) return defaultRoute();
    final r = RouteConfig(raw.split(','));
    return r.isValid ? r : defaultRoute();
  }

  String encode() => ids.join(',');

  bool get isValid {
    if (ids.length != 7) return false;
    if (ids.toSet().length != 7) return false;
    for (final id in ids) {
      if (placeById(id) == null) return false;
    }
    return placeById(ids.last)!.capital;
  }

  Place place(int i) => placeById(ids[i])!;

  /// Décor de l'étape [segment] (0 = A→B … 5 = F→G) : celui du lieu d'arrivée.
  int biomeOfSegment(int segment) => place(segment + 1).biome;

  /// Rangée du plateau (0 = tout en haut = F→G, 5 = A→B, 6 = garage).
  int biomeOfRow(int row) => row == 6 ? place(0).biome : biomeOfSegment(5 - row);

  RouteConfig withPlace(int index, String id) {
    final next = List<String>.from(ids);
    next[index] = id;
    return RouteConfig(next);
  }
}
