import 'places.dart';

/// Routes nationales, villes dans l'ordre de la route (de bout en bout).
const List<List<String>> _roads = [
  // RN7
  [
    'antananarivo', 'behenjy', 'ambatolampy', 'antsirabe', 'ambositra',
    'ambohimahasoa', 'fianarantsoa', 'ambalavao', 'ankaramena', 'ihosy',
    'isalo', 'sakaraha', 'andranovory', 'toliara',
  ],
  // RN2
  [
    'antananarivo', 'manjakandriana', 'moramanga', 'andasibe', 'beforona',
    'brickaville', 'toamasina',
  ],
  // RN4
  [
    'antananarivo', 'ankazobe', 'andriba', 'maevatanana', 'ambondromamy',
    'marovoay', 'mahajanga',
  ],
  // RN6
  [
    'ambondromamy', 'mampikony', 'portberge', 'antsohihy', 'maromandia',
    'ambanja', 'ambilobe', 'antsiranana',
  ],
];

Map<String, List<String>>? _adjacency;

Map<String, List<String>> _graph() {
  final cached = _adjacency;
  if (cached != null) return cached;
  final g = <String, List<String>>{};
  for (final road in _roads) {
    for (var i = 0; i + 1 < road.length; i++) {
      g.putIfAbsent(road[i], () => []).add(road[i + 1]);
      g.putIfAbsent(road[i + 1], () => []).add(road[i]);
    }
  }
  return _adjacency = g;
}

/// Trajet par la route entre deux villes (le réseau est un arbre : un seul chemin).
List<String>? _path(String from, String to) {
  final g = _graph();
  if (!g.containsKey(from) || !g.containsKey(to)) return null;
  final parent = <String, String?>{from: null};
  final queue = <String>[from];
  for (var i = 0; i < queue.length; i++) {
    final cur = queue[i];
    if (cur == to) break;
    for (final n in g[cur]!) {
      if (!parent.containsKey(n)) {
        parent[n] = cur;
        queue.add(n);
      }
    }
  }
  if (!parent.containsKey(to)) return null;
  final path = <String>[];
  String? c = to;
  while (c != null) {
    path.add(c);
    c = parent[c];
  }
  return path.reversed.toList();
}

/// Parcours : 7 lieux A, B, C, D, E, F, G (6 étapes) qui suivent la route.
/// A et G sont des chefs-lieux de province ; B à F sont les 5 villes les plus
/// marquantes rencontrées sur le trajet, dans l'ordre de la route.
/// Les règles du jeu ne changent pas.
class RouteConfig {
  RouteConfig._(List<String> ids) : ids = List.unmodifiable(ids);

  final List<String> ids;

  /// Parcours utilisé par la partie en cours (et proposé par défaut).
  static RouteConfig current = RouteConfig.defaultRoute();

  static RouteConfig defaultRoute() => between('antananarivo', 'toliara')!;

  /// Parcours routier entre deux chefs-lieux différents (sinon null).
  static RouteConfig? between(String from, String to) {
    if (from == to) return null;
    final a = placeById(from);
    final b = placeById(to);
    if (a == null || b == null || !a.capital || !b.capital) return null;
    final path = _path(from, to);
    if (path == null || path.length < 7) return null;
    final inner = path.sublist(1, path.length - 1);
    final order = List<int>.generate(inner.length, (i) => i)
      ..sort((x, y) {
        final byImportance = placeById(inner[y])!.importance
            .compareTo(placeById(inner[x])!.importance);
        return byImportance != 0 ? byImportance : x.compareTo(y);
      });
    final keep = order.take(5).toList()..sort();
    return RouteConfig._([from, for (final i in keep) inner[i], to]);
  }

  /// Relit « départ,arrivée » enregistré ; parcours par défaut si invalide.
  static RouteConfig parse(String? raw) {
    if (raw == null || raw.isEmpty) return defaultRoute();
    final parts = raw.split(',');
    if (parts.length < 2) return defaultRoute();
    return between(parts.first, parts.last) ?? defaultRoute();
  }

  String encode() => '${ids.first},${ids.last}';

  bool get isValid =>
      ids.length == 7 &&
      ids.toSet().length == 7 &&
      ids.every((id) => placeById(id) != null) &&
      placeById(ids.first)!.capital &&
      placeById(ids.last)!.capital;

  Place place(int i) => placeById(ids[i])!;

  /// Décor de l'étape [segment] (0 = A→B … 5 = F→G) : celui du lieu d'arrivée.
  int biomeOfSegment(int segment) => place(segment + 1).biome;

  /// Rangée du plateau (0 = tout en haut = F→G, 5 = A→B, 6 = garage).
  int biomeOfRow(int row) => row == 6 ? place(0).biome : biomeOfSegment(5 - row);
}
