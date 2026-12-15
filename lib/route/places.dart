import '../l10n/strings.dart';

/// Un lieu que l'on peut choisir comme étape du parcours.
/// [biome] = décor utilisé pour la route qui mène à ce lieu :
/// 0 Hautes Terres · 1 forêt de l'Est · 2 grès / massifs · 3 tsingy ·
/// 4 côte et îles · 5 savane et baobabs.
class Place {
  const Place(this.id, this.mg, this.fr, this.biome, {this.capital = false});

  /// Identifiant stable (nom du fichier photo : assets/places/<id>.jpg).
  final String id;
  final String mg;
  final String fr;
  final int biome;

  /// Chef-lieu de province : seul type de lieu permis pour l'arrivée G.
  final bool capital;

  String get name => L10n.locale == 'fr' ? fr : mg;
  String get photoAsset => 'assets/places/$id.jpg';
}

const List<Place> kPlaces = [
  // chefs-lieux de province
  Place('antananarivo', 'Antananarivo', 'Antananarivo', 0, capital: true),
  Place('mahajanga', 'Mahajanga', 'Mahajanga', 5, capital: true),
  Place('antsiranana', 'Antsiranana', 'Antsiranana', 4, capital: true),
  Place('fianarantsoa', 'Fianarantsoa', 'Fianarantsoa', 0, capital: true),
  Place('toliara', 'Toliara', 'Toliara', 2, capital: true),
  Place('toamasina', 'Toamasina', 'Toamasina', 1, capital: true),
  // autres lieux
  Place('ambohimanga', 'Ambohimanga', 'Ambohimanga', 0),
  Place('ampefy', 'Ampefy', 'Ampefy', 0),
  Place('antsirabe', 'Antsirabe', 'Antsirabe', 0),
  Place('ambositra', 'Ambositra', 'Ambositra', 0),
  Place('ranomafana', 'Ranomafana', 'Ranomafana', 1),
  Place('andasibe', 'Andasibe', 'Andasibe', 1),
  Place('ambre', 'Ambohitra', 'Montagne d’Ambre', 1),
  Place('andringitra', 'Andringitra', 'Andringitra', 2),
  Place('isalo', 'Tendrombohitra Isalo', 'Massif de l’Isalo', 2),
  Place('bemaraha', 'Tsingin’i Bemaraha', 'Tsingy de Bemaraha', 3),
  Place('ankarana', 'Ankarana', 'Ankarana', 3),
  Place('nosybe', 'Nosy Be', 'Nosy Be', 4),
  Place('nosyboraha', 'Nosy Boraha', 'Sainte-Marie', 4),
  Place('iranja', 'Nosy Iranja', 'Nosy Iranja', 4),
  Place('ifaty', 'Ifaty', 'Ifaty', 4),
  Place('tolagnaro', 'Tolagnaro', 'Fort-Dauphin', 4),
  Place('morondava', 'Morondava', 'Morondava', 5),
  Place('baobabs', 'Lalan’ny Renala', 'Allée des Baobabs', 5),
];

Place? placeById(String id) {
  for (final p in kPlaces) {
    if (p.id == id) return p;
  }
  return null;
}
