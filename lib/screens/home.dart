import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:countries/services/api.dart';
import 'package:countries/widgets/app_error_state.dart';
import 'package:countries/screens/country_details.dart';
import 'package:countries/state/favorites_cubit.dart';
import 'package:countries/models/models.dart';
import 'package:countries/utils/utils.dart';
import 'package:countries/widgets/shimmer_loading.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static List<CountrySummary>? _cachedCountries;

  List<CountrySummary> _countries = [];
  List<CountrySummary> _filteredCountries = [];
  bool _isLoading = true;
  String? _errorMessage;
  final TextEditingController _searchController = TextEditingController();
  
  // Delays API calls while user is actively typing to prevent spamming the endpoint.
  Timer? _searchDebounce;
  
  // Tracks the ID of the latest search to prevent race conditions (stale data overwriting new).
  int _searchRequestId = 0;

  @override
  void initState() {
    super.initState();
    _fetchCountries();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchCountries({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedCountries != null) {
      _countries = _cachedCountries!;
      setState(() {
        _filteredCountries = _countries;
        _isLoading = false;
        _errorMessage = null;
      });

      final query = _searchController.text.trim();
      if (query.isNotEmpty) {
        await _searchCountriesByName(query);
      }
      return;
    }

    if (_countries.isEmpty) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final countries = await CountriesApi().getAllCountries();
      if (!mounted) return;

      final query = _searchController.text.trim();
      setState(() {
        _cachedCountries = countries;
        _countries = countries;
        _filteredCountries = query.isEmpty ? countries : _filteredCountries;
        _isLoading = false;
        _errorMessage = null;
      });

      if (query.isNotEmpty) {
        await _searchCountriesByName(query);
      }
    } catch (_) {
      if (!mounted) return;
      if (_countries.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Refresh failed. Please try again.')),
        );
        return;
      }
      setState(() {
        _errorMessage = 'Failed to load countries. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshCountries() async {
    await _fetchCountries(forceRefresh: true);
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      _searchCountriesByName(query.trim());
    });
  }

  Future<void> _searchCountriesByName(String query) async {
    final currentRequestId = ++_searchRequestId;

    if (query.isEmpty) {
      if (!mounted || currentRequestId != _searchRequestId) return;
      setState(() {
        _filteredCountries = _countries;
      });
      return;
    }

    try {
      final results = await CountriesApi().getCountryByName(query);
      if (!mounted || currentRequestId != _searchRequestId) return;
      setState(() {
        _filteredCountries = results;
      });
    } catch (_) {
      if (!mounted || currentRequestId != _searchRequestId) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Search failed. Please try again.')),
      );
    }
  }

  Widget _buildShimmerLoading(bool isDark) {
    return ListView.builder(
      itemCount: 10,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              const ShimmerBox(width: 60, height: 40),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    ShimmerBox(width: 120, height: 16),
                    SizedBox(height: 8),
                    ShimmerBox(width: 80, height: 12),
                  ],
                ),
              ),
              const ShimmerBox(width: 24, height: 24, borderRadius: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              enabled: false,
              decoration: InputDecoration(
                hintText: 'Search for a country',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          Expanded(child: _buildShimmerLoading(isDark)),
        ],
      );
    }

    if (_errorMessage != null) {
      return AppErrorState(
        message: _errorMessage!,
        onRetry: () => _fetchCountries(forceRefresh: true),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search for a country',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refreshCountries,
            child: _filteredCountries.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 160),
                      Center(child: Text('No countries found')),
                    ],
                  )
                : BlocBuilder<FavoritesCubit, FavoritesState>(
                    builder: (context, favoritesState) {
                      return ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _filteredCountries.length,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemBuilder: (context, index) {
                          final country = _filteredCountries[index];
                          final isFavoritePersisted = favoritesState.favorites
                              .any((item) => item.cca2 == country.cca2);
                          final isPending = favoritesState.pendingFavoriteCodes
                              .contains(country.cca2);
                          final isFavorite = isFavoritePersisted || isPending;

                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CountryDetailsPage(
                                      title: country.name,
                                      countryCode: country.cca2,
                                    ),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        country.flagUrl,
                                        width: 60,
                                        height: 40,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          width: 60,
                                          height: 40,
                                          color: Colors.grey,
                                          child:
                                              const Icon(Icons.error, size: 20),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            country.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          Text(
                                            'Population: ${formatPopulation(country.population)}',
                                            style: TextStyle(
                                              color: isDark
                                                  ? Colors.grey[400]
                                                  : Colors.grey,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        isFavorite
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                      ),
                                      onPressed: isPending
                                          ? null
                                          : () {
                                        context
                                            .read<FavoritesCubit>()
                                            .toggleFavorite(country);
                                      },
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
