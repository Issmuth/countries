import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:countries/services/api.dart';
import 'package:countries/services/favorites_storage.dart';
import 'package:countries/models/models.dart';

class FavoritesState extends Equatable {
  final List<CountryDetails> favorites;
  final Set<String> pendingFavoriteCodes;
  final String? errorMessage;

  const FavoritesState({
    required this.favorites,
    required this.pendingFavoriteCodes,
    required this.errorMessage,
  });

  const FavoritesState.initial()
      : favorites = const [],
        pendingFavoriteCodes = const <String>{},
        errorMessage = null;

  FavoritesState copyWith({
    List<CountryDetails>? favorites,
    Set<String>? pendingFavoriteCodes,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FavoritesState(
      favorites: favorites ?? this.favorites,
      pendingFavoriteCodes: pendingFavoriteCodes ?? this.pendingFavoriteCodes,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [favorites, pendingFavoriteCodes, errorMessage];
}

class FavoritesCubit extends Cubit<FavoritesState> {
  final FavoritesStorage _storage;
  final CountriesApi _api;

  FavoritesCubit({required FavoritesStorage storage, required CountriesApi api})
      : _storage = storage,
        _api = api,
        super(const FavoritesState.initial());

  Future<void> loadFavorites() async {
    try {
      final favorites = _storage.loadFavorites();
      emit(
        FavoritesState(
          favorites: favorites,
          pendingFavoriteCodes: const <String>{},
          errorMessage: null,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          errorMessage: 'Failed to load favorites. Please try again.',
        ),
      );
    }
  }

  bool isFavorite(String cca2) {
    return state.favorites.any((country) => country.cca2 == cca2);
  }

  Future<void> toggleFavorite(CountrySummary country) async {
    if (isFavorite(country.cca2)) {
      await removeFavorite(country.cca2);
      return;
    }

    if (state.pendingFavoriteCodes.contains(country.cca2)) {
      return;
    }

    // Optimistically update the UI to instantly show a loading/pending state
    emit(
      state.copyWith(
        pendingFavoriteCodes: {...state.pendingFavoriteCodes, country.cca2},
        clearError: true,
      ),
    );

    try {
      var details = await _api.getCountryByCode(country.cca2);

      // Manually fetch and convert the remote image into a byte array
      // so it can be cached offline inside Hive along with the JSON data
      try {
        final imageResponse = await http.get(Uri.parse(details.flagUrl));
        if (imageResponse.statusCode == 200) {
          details = details.copyWith(cachedFlagBytes: imageResponse.bodyBytes);
        }
      } catch (_) {}

      final updated = [...state.favorites, details];
      final pending = {...state.pendingFavoriteCodes}..remove(country.cca2);
      emit(
        state.copyWith(
          favorites: updated,
          pendingFavoriteCodes: pending,
          clearError: true,
        ),
      );
      await _storage.saveFavorites(updated);
    } catch (_) {
      final pending = {...state.pendingFavoriteCodes}..remove(country.cca2);
      emit(
        state.copyWith(
          pendingFavoriteCodes: pending,
          errorMessage: 'Could not update favorites. Please try again.',
        ),
      );
    }
  }

  Future<void> removeFavorite(String cca2) async {
    final updated =
        state.favorites.where((country) => country.cca2 != cca2).toList();
    final pending = {...state.pendingFavoriteCodes}..remove(cca2);
    try {
      emit(
        state.copyWith(
          favorites: updated,
          pendingFavoriteCodes: pending,
          clearError: true,
        ),
      );
      await _storage.saveFavorites(updated);
    } catch (_) {
      emit(
        state.copyWith(
          errorMessage: 'Could not update favorites. Please try again.',
        ),
      );
    }
  }
}
