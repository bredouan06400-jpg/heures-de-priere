import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/l10n_extensions.dart';
import '../../../shared/utils/geo_math.dart';
import '../../location/application/location_controller.dart';
import '../domain/qibla_calculator.dart';

/// Mode de secours sans capteur : la route la plus courte vers la Kaaba
/// tracée sur une carte OpenStreetMap.
class QiblaMapScreen extends ConsumerWidget {
  const QiblaMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final place = ref.watch(currentPlaceProvider);
    final theme = Theme.of(context);
    if (place == null) return const Scaffold();

    final user = LatLng(place.latitude, place.longitude);
    const kaaba = LatLng(kaabaLatitude, kaabaLongitude);
    final route = splitAtAntimeridian(
      greatCirclePoints(
        place.latitude,
        place.longitude,
        kaabaLatitude,
        kaabaLongitude,
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.qiblaMapTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(l.qiblaMapExplanation, textAlign: TextAlign.center),
          ),
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                // On démarre centré sur l'utilisateur : c'est la direction
                // locale qui compte pour se repérer.
                initialCenter: user,
                initialZoom: 16,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.heuresdepriere.heures_de_priere',
                ),
                PolylineLayer(
                  polylines: [
                    for (final segment in route)
                      Polyline(
                        points: [for (final p in segment) LatLng(p.lat, p.lng)],
                        strokeWidth: 5,
                        color: AppColors.green,
                        borderStrokeWidth: 2,
                        borderColor: Colors.white,
                      ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: user,
                      width: 44,
                      height: 44,
                      child: Semantics(
                        label: l.yourPosition,
                        child: Icon(
                          Icons.my_location,
                          color: theme.colorScheme.primary,
                          size: 32,
                        ),
                      ),
                    ),
                    Marker(
                      point: kaaba,
                      width: 44,
                      height: 44,
                      child: Semantics(
                        label: l.kaaba,
                        child: const _KaabaMarker(),
                      ),
                    ),
                  ],
                ),
                // Attribution exigée par la licence ODbL d'OpenStreetMap.
                SimpleAttributionLayer.singleLink(
                  text: '© OpenStreetMap contributors',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              l.qiblaMapPrivacy,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _KaabaMarker extends StatelessWidget {
  const _KaabaMarker();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        border: Border.all(color: AppColors.gold, width: 3),
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );
}
