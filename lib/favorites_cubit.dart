import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:countries/api.dart';
import 'package:countries/favorites_storage.dart';
import 'package:countries/models.dart';

class FavoritesState extends Equatable {
  final List<CountryDetails> favorites;

  const FavoritesState({required this.favorites});

  const FavoritesState.initial() : favorites = const [];

  @override
  List<Object?> get props => [favorites];
}

class FavoritesCubit extends Cubit<FavoritesState> {
  final FavoritesStorage _storage;
  final CountriesApi _api;

  FavoritesCubit({required FavoritesStorage storage, required CountriesApi api})
      : _storage = storage,
        _api = api,
        super(const FavoritesState.initial());

  Future<void> loadFavorites() async {
    final favorites = _storage.loadFavorites();
    emit(FavoritesState(favorites: favorites));
  }

  bool isFavorite(String cca2) {
    return state.favorites.any((country) => country.cca2 == cca2);
  }

  Future<void> toggleFavorite(CountrySummary country) async {
    if (isFavorite(country.cca2)) {
      await removeFavorite(country.cca2);
      return;
    }

    final details = await _api.getCountryByCode(country.cca2);
    final updated = [...state.favorites, details];
    emit(FavoritesState(favorites: updated));
    await _storage.saveFavorites(updated);
  }

  Future<void> removeFavorite(String cca2) async {
    final updated =
        state.favorites.where((country) => country.cca2 != cca2).toList();
    emit(FavoritesState(favorites: updated));
    await _storage.saveFavorites(updated);
  }
}
