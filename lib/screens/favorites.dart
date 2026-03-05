import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:typed_data';
import 'package:countries/widgets/app_empty_state.dart';
import 'package:countries/widgets/app_error_state.dart';
import 'package:countries/screens/country_details.dart';
import 'package:countries/state/favorites_cubit.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, state) {
        if (state.errorMessage != null && state.favorites.isEmpty) {
          return AppErrorState(
            message: state.errorMessage!,
            onRetry: () => context.read<FavoritesCubit>().loadFavorites(),
          );
        }

        if (state.favorites.isEmpty) {
          return const AppEmptyState(
            icon: Icons.favorite_border_rounded,
            message: 'No favorites yet',
          );
        }

        return ListView.builder(
          itemCount: state.favorites.length,
          padding: const EdgeInsets.all(16),
          itemBuilder: (context, index) {
            final country = state.favorites[index];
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
                        initialDetails: country,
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
                        child: country.cachedFlagBytes != null
                            ? Image.memory(
                                Uint8List.fromList(country.cachedFlagBytes!),
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              )
                            : Image.network(
                                country.flagUrl,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 60,
                                  height: 60,
                                  color: Colors.grey,
                                  child: const Icon(Icons.error, size: 20),
                                ),
                              ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              country.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Capital: ${country.capital.isNotEmpty ? country.capital.first : 'N/A'}',
                              style: TextStyle(
                                color: isDark ? Colors.grey[400] : Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.favorite),
                        onPressed: () {
                          context
                              .read<FavoritesCubit>()
                              .removeFavorite(country.cca2);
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
    );
  }
}
