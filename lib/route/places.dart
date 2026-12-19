import '../l10n/strings.dart';

/// Un lieu situé sur une route nationale.
/// [biome] = décor utilisé pour la route qui mène à ce lieu :
/// 0 Hautes Terres · 1 forêt de l'Est · 2 grès / massifs · 3 tsingy ·
/// 4 côte et îles · 5 savane et baobabs.
/// [importance] sert à choisir les 5 étapes les plus marquantes d'un trajet.
class Place {
  const Place(this.id, this.mg, this.fr, this.biome, this.importance,
      {this.capital = false});

  /// Identifiant stable (nom du fichier photo : assets/places/<id>.jpg).
  final String id;
  final String mg;
  final String fr;
  final int biome;
  final int importance;

  /// Chef-lieu de province : seuls ces lieux peuvent être départ (A) ou arrivée (G).
  final bool capital;

  String get name => L10n.locale == 'fr' ? fr : mg;
  String get photoAsset => 'assets/places/$id.jpg';
}

const List<Place> kPlaces = [
  // chefs-lieux de province
  Place('antananarivo', 'Antananarivo', 'Antananarivo', 0, 10, capital: true),
  Place('mahajanga', 'Mahajanga', 'Mahajanga', 5, 10, capital: true),
  Place('antsiranana', 'Antsiranana', 'Antsiranana', 4, 10, capital: true),
  Place('fianarantsoa', 'Fianarantsoa', 'Fianarantsoa', 0, 10, capital: true),
  Place('toliara', 'Toliara', 'Toliara', 2, 10, capital: true),
  Place('toamasina', 'Toamasina', 'Toamasina', 4, 10, capital: true),
  // RN7 : Antananarivo – Toliara
  Place('behenjy', 'Behenjy', 'Behenjy', 0, 1),
  Place('ambatolampy', 'Ambatolampy', 'Ambatolampy', 0, 3),
  Place('antsirabe', 'Antsirabe', 'Antsirabe', 0, 6),
  Place('ambositra', 'Ambositra', 'Ambositra', 0, 5),
  Place('ambohimahasoa', 'Ambohimahasoa', 'Ambohimahasoa', 0, 3),
  Place('ambalavao', 'Ambalavao', 'Ambalavao', 2, 4),
  Place('ankaramena', 'Ankaramena', 'Ankaramena', 2, 2),
  Place('ihosy', 'Ihosy', 'Ihosy', 2, 5),
  Place('isalo', 'Isalo', 'Isalo (Ranohira)', 2, 6),
  Place('sakaraha', 'Sakaraha', 'Sakaraha', 2, 3),
  Place('andranovory', 'Andranovory', 'Andranovory', 2, 1),
  // RN2 : Antananarivo – Toamasina
  Place('manjakandriana', 'Manjakandriana', 'Manjakandriana', 0, 2),
  Place('moramanga', 'Moramanga', 'Moramanga', 1, 6),
  Place('andasibe', 'Andasibe', 'Andasibe', 1, 5),
  Place('beforona', 'Beforona', 'Beforona', 1, 3),
  Place('brickaville', 'Brickaville', 'Brickaville', 1, 4),
  // RN4 : Antananarivo – Mahajanga
  Place('ankazobe', 'Ankazobe', 'Ankazobe', 0, 3),
  Place('andriba', 'Andriba', 'Andriba', 5, 2),
  Place('maevatanana', 'Maevatanana', 'Maevatanana', 5, 5),
  Place('ambondromamy', 'Ambondromamy', 'Ambondromamy', 5, 4),
  Place('marovoay', 'Marovoay', 'Marovoay', 5, 4),
  // RN6 : Ambondromamy – Antsiranana
  Place('mampikony', 'Mampikony', 'Mampikony', 5, 3),
  Place('portberge', 'Boriziny', 'Port-Bergé', 5, 3),
  Place('antsohihy', 'Antsohihy', 'Antsohihy', 5, 5),
  Place('maromandia', 'Maromandia', 'Maromandia', 1, 2),
  Place('ambanja', 'Ambanja', 'Ambanja', 1, 5),
  Place('ambilobe', 'Ambilobe', 'Ambilobe', 3, 4),
];

Place? placeById(String id) {
  for (final p in kPlaces) {
    if (p.id == id) return p;
  }
  return null;
}
