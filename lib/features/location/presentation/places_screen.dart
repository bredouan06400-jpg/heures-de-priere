import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/l10n_extensions.dart';
import '../application/location_controller.dart';
import '../domain/place.dart';
import 'country_picker_screen.dart';
import 'gps_feedback.dart';

/// Gestion des lieux favoris et passage de l'un à l'autre.
class PlacesScreen extends ConsumerStatefulWidget {
  const PlacesScreen({super.key});

  @override
  ConsumerState<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends ConsumerState<PlacesScreen> {
  bool _locating = false;

  Future<void> _locate() async {
    setState(() => _locating = true);
    try {
      await locateWithFeedback(context, ref);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _confirmRemove(Place place) async {
    final l = context.l10n;
    final name = place.localizedName(context.languageCode);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l.removePlaceConfirm(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.removePlace),
          ),
        ],
      ),
    );
    if (ok ?? false) {
      await ref.read(locationControllerProvider.notifier).removeFavorite(place);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final state = ref.watch(locationControllerProvider);
    final controller = ref.read(locationControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l.myPlaces)),
      body: ListView(
        children: [
          for (final p in state.favorites)
            ListTile(
              leading: Icon(
                p.key == state.current?.key
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(p.localizedName(lang)),
              subtitle: Text(
                [
                  if (p.admin1 != null) p.admin1!,
                  countryFlag(p.countryCode),
                  if (p.fromGps) l.detectedByGps,
                ].join(' · '),
              ),
              selected: p.key == state.current?.key,
              onTap: () async {
                await controller.select(p);
                if (context.mounted) Navigator.of(context).pop();
              },
              trailing: IconButton(
                tooltip: l.removePlace,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmRemove(p),
              ),
            ),
          const Divider(),
          ListTile(
            leading: _locating
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            title: Text(_locating ? l.locating : l.useMyLocation),
            onTap: _locating ? null : _locate,
          ),
          ListTile(
            leading: const Icon(Icons.add_location_alt_outlined),
            title: Text(l.addPlace),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CountryPickerScreen(),
              ),
            ),
          ),
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.flight_takeoff),
            title: Text(l.autoUpdateLocation),
            subtitle: Text(l.autoUpdateLocationSubtitle),
            value: state.autoUpdate,
            onChanged: controller.setAutoUpdate,
          ),
        ],
      ),
    );
  }
}
