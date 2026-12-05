import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/l10n_extensions.dart';
import '../data/cities_database.dart';
import '../domain/place.dart';
import 'city_picker_screen.dart';

/// Choix du pays (drapeaux + recherche), puis de la ville.
class CountryPickerScreen extends ConsumerStatefulWidget {
  const CountryPickerScreen({super.key});

  @override
  ConsumerState<CountryPickerScreen> createState() =>
      _CountryPickerScreenState();
}

class _CountryPickerScreenState extends ConsumerState<CountryPickerScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final db = ref.watch(citiesDatabaseProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.chooseCountry)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              autofocus: false,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l.searchCountry,
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.travel_explore),
            title: Text(l.searchCityAllCountries),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CityPickerScreen(country: null),
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: FutureBuilder<List<Country>>(
              future: db.searchCountries(_query, languageCode: lang),
              builder: (context, snapshot) {
                final countries = snapshot.data;
                if (countries == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (countries.isEmpty) {
                  return Center(child: Text(l.noResults));
                }
                return ListView.builder(
                  itemCount: countries.length,
                  itemBuilder: (context, i) {
                    final c = countries[i];
                    return ListTile(
                      leading: ExcludeSemantics(
                        child: Text(
                          c.flag,
                          style: const TextStyle(fontSize: 28),
                        ),
                      ),
                      title: Text(c.localizedName(lang)),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CityPickerScreen(country: c),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
