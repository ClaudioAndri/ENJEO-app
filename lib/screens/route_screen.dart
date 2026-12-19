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

  /// Seuls les chefs-lieux de province sont proposés (départ A et arrivée G).
  List<Place> _options(int slot) {
    final other = slot == 0 ? route.ids.last : route.ids.first;
    return kPlaces.where((p) => p.capital && p.id != other).toList();
  }

  Future<void> _pick(int slot) async {
    if (slot != 0 && slot != 6) return; // les étapes suivent la route
    final options = _options(slot);
    final chosen = await showModalBottomSheet<Place>(
      context: context,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Text(
                  L10n.tr('pick_capital'),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.ink),
                ),
              ),
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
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
          ),
        );
      },
    );
    if (chosen == null) return;
    final from = slot == 0 ? chosen.id : route.ids.first;
    final to = slot == 6 ? chosen.id : route.ids.last;
    final next = RouteConfig.between(from, to);
    if (next != null) setState(() => route = next);
  }

  void _reset() => setState(() => route = RouteConfig.defaultRoute());

  /// Inverse le sens du trajet (G devient le départ).
  void _swap() {
    final next = RouteConfig.between(route.ids.last, route.ids.first);
    if (next != null) setState(() => route = next);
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
                      onPressed: _swap,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                      child: Text(L10n.tr('route_swap'),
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
      onTap: (i == 0 || isGoal) ? () => _pick(i) : null,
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
            if (i == 0 || isGoal)
              const Icon(Icons.edit_rounded, color: AppColors.green),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}
