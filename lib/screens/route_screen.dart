import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../models.dart';
import '../route/places.dart';
import '../route/route_config.dart';
import '../storage/settings_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/place_photo.dart';
import 'game_screen.dart';

/// Choix du parcours : 7 lieux de A à G. G est obligatoirement un chef-lieu
/// de province. Les règles du jeu ne changent pas.
class RouteScreen extends StatefulWidget {
  const RouteScreen({super.key, required this.players});
  final List<PlayerConfig> players;

  @override
  State<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends State<RouteScreen> {
  late RouteConfig route = RouteConfig.current;

  static const _letters = 'ABCDEFG';

  /// Lieux proposés pour l'emplacement [slot].
  List<Place> _options(int slot) {
    final usedElsewhere = <String>{
      for (var i = 0; i < 7; i++)
        if (i != slot) route.ids[i],
    };
    if (slot == 6) {
      return kPlaces
          .where((p) => p.capital && !usedElsewhere.contains(p.id))
          .toList();
    }
    // Les emplacements A..F ne peuvent pas occuper tous les chefs-lieux :
    // il en faut au moins un de libre pour G.
    var capitalsBefore = 0;
    for (var i = 0; i < 6; i++) {
      if (i != slot && placeById(route.ids[i])!.capital) capitalsBefore++;
    }
    final capitalsTotal = kPlaces.where((p) => p.capital).length;
    final canUseCapital = capitalsBefore < capitalsTotal - 1;
    return kPlaces
        .where((p) =>
            !usedElsewhere.contains(p.id) && (!p.capital || canUseCapital))
        .toList();
  }

  Future<void> _pick(int slot) async {
    final options = _options(slot);
    final chosen = await showModalBottomSheet<Place>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (ctx, scroll) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Text(
                    slot == 6 ? L10n.tr('pick_capital') : L10n.tr('pick_place'),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.ink),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    controller: scroll,
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.35,
                    ),
                    itemCount: options.length,
                    itemBuilder: (ctx, i) {
                      final p = options[i];
                      final selected = p.id == route.ids[slot];
                      return GestureDetector(
                        onTap: () => Navigator.of(ctx).pop(p),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? AppColors.orange : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              PlacePhoto(place: p, radius: 11),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 5),
                                  decoration: const BoxDecoration(
                                    color: Color(0xAA12302A),
                                    borderRadius: BorderRadius.vertical(
                                        bottom: Radius.circular(11)),
                                  ),
                                  child: Text(
                                    p.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
    if (chosen != null) {
      setState(() => route = route.withPlace(slot, chosen.id));
    }
  }

  void _reset() => setState(() => route = RouteConfig.defaultRoute());

  void _random() {
    final rnd = Random();
    final capitals = kPlaces.where((p) => p.capital).toList();
    final others = kPlaces.where((p) => !p.capital).toList()..shuffle(rnd);
    final goal = capitals[rnd.nextInt(capitals.length)];
    setState(() {
      route = RouteConfig([
        ...others.take(6).map((p) => p.id),
        goal.id,
      ]);
    });
  }

  void _play() {
    if (!route.isValid) return;
    RouteConfig.current = route;
    SettingsStore.setRoute(route.encode());
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => GameScreen(players: widget.players)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Backdrop(
        child: Column(
          children: [
            ScreenHeader(title: L10n.tr('route_title')),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                L10n.tr('route_hint'),
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [for (var i = 0; i < 7; i++) _slot(i)],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _reset,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                      child: Text(L10n.tr('route_default'),
                          textAlign: TextAlign.center),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _random,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                      child: Text(L10n.tr('route_random'),
                          textAlign: TextAlign.center),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 10, 28, 18),
              child: BigButton(label: L10n.tr('start'), onTap: _play),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slot(int i) {
    final place = route.place(i);
    final isGoal = i == 6;
    return GestureDetector(
      onTap: () => _pick(i),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isGoal ? AppColors.orange : Colors.transparent,
            width: 2.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isGoal ? AppColors.orange : AppColors.green,
                shape: BoxShape.circle,
              ),
              child: Text(
                _letters[i],
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(width: 84, height: 54, child: PlacePhoto(place: place)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: AppColors.ink),
                  ),
                  Text(
                    i == 0
                        ? L10n.tr('slot_start')
                        : (isGoal ? L10n.tr('slot_goal') : L10n.tr('slot_stage')),
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
            const Icon(Icons.edit_rounded, color: AppColors.green),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}
