import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:countries/api.dart';
import 'package:countries/country_details.dart';
import 'package:countries/favorites_cubit.dart';
import 'package:countries/models.dart';
import 'package:countries/utils.dart';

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

  @override
  void initState() {
    super.initState();
    _fetchCountries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchCountries({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedCountries != null) {
      _countries = _cachedCountries!;
      _filterCountries(_searchController.text);
      setState(() {
        _isLoading = false;
        _errorMessage = null;
      });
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
      setState(() {
        _cachedCountries = countries;
        _countries = countries;
        _filteredCountries = _searchController.text.isEmpty
            ? countries
            : countries
                .where(
                  (country) => country.name
                      .toLowerCase()
                      .contains(_searchController.text.toLowerCase()),
                )
                .toList();
        _isLoading = false;
        _errorMessage = null;
      });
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

  void _filterCountries(String query) {
    if (query.isEmpty) {
      setState(() => _filteredCountries = _countries);
      return;
    }

    setState(() {
      _filteredCountries = _countries
          .where(
            (country) =>
                country.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _fetchCountries(forceRefresh: true),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            onChanged: _filterCountries,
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
