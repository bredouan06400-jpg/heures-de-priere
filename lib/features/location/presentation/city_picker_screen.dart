import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/l10n_extensions.dart';
import '../application/location_controller.dart';
import '../data/cities_database.dart';
import '../domain/place.dart';

/// Recherche de ville avec autocomplétion (dans un pays ou dans le monde).
class CityPickerScreen extends ConsumerStatefulWidget {
  const CityPickerScreen({required this.country, super.key});

  /// null = recherche dans tous les pays.
  final Country? country;

  @override
  ConsumerState<CityPickerScreen> createState() => _CityPickerScreenState();
}

class _CityPickerScreenState extends ConsumerState<CityPickerScreen> {
  Timer? _debounce;
  List<Place>? _results;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () => _search(value));
  }

  Future<void> _search(String query) async {
    final id = ++_requestId;
    final results = await ref
        .read(citiesDatabaseProvider)
        .searchCities(query: query, countryCode: widget.country?.code);
    // On ignore les réponses arrivées dans le désordre.
    if (!mounted || id != _requestId) return;
    setState(() => _results = results);
  }

  Future<void> _select(Place place) async {
    await ref.read(locationControllerProvider.notifier).select(place);
    if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final results = _results;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.country?.localizedName(lang) ?? l.chooseCity),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: widget.country == null
                    ? l.searchCityAllCountries
                    : l.searchCity,
                border: const OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
            ),
          ),
          Expanded(
            child: results == null
                ? const Center(child: CircularProgressIndicator())
                : results.isEmpty
                ? Center(child: Text(l.noResults))
                : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, i) {
                      final p = results[i];
                      final subtitle = [
                        if (p.admin1 != null) p.admin1!,
                        if (widget.country == null) countryFlag(p.countryCode),
                      ].join(' · ');
                      return ListTile(
                        leading: const Icon(Icons.location_city),
                        title: Text(p.localizedName(lang)),
                        subtitle: subtitle.isEmpty ? null : Text(subtitle),
                        onTap: () => _select(p),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
