import 'package:hive_flutter/hive_flutter.dart';
import 'package:countries/models/models.dart';

class FavoritesStorage {
  static const String boxName = 'favorites_box';
  static const String key = 'countries';

  Box<dynamic> get _box => Hive.box<dynamic>(boxName);

  List<CountryDetails> loadFavorites() {
    final raw = _box.get(key, defaultValue: <dynamic>[]);
    if (raw is! List) return [];

    return raw
        .whereType<Map>()
        .map((item) => CountryDetails.fromMap(item))
        .toList();
  }

  Future<void> saveFavorites(List<CountryDetails> favorites) async {
    final data = favorites.map((country) => country.toMap()).toList();
    await _box.put(key, data);
  }
}
