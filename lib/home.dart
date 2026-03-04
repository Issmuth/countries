import 'package:flutter/material.dart';
import 'package:countries/models.dart';
import 'package:countries/utils.dart';

List<CountrySummary> countries = const [
  CountrySummary(
    name: "Spain",
    flagUrl: "https://flagcdn.com/w320/es.png",
    population: 47100000,
    cca2: "ES",
    capital: "Madrid",
  ),
  CountrySummary(
    name: "United Kingdom",
    flagUrl: "https://flagcdn.com/w320/gb.png",
    population: 65200000,
    cca2: "GB",
    capital: "London",
  ),
  CountrySummary(
    name: "Germany",
    flagUrl: "https://flagcdn.com/w320/de.png",
    population: 83200000,
    cca2: "DE",
    capital: "Berlin",
  ),
  CountrySummary(
    name: "Italy",
    flagUrl: "https://flagcdn.com/w320/it.png",
    population: 60500000,
    cca2: "IT",
    capital: "Rome",
  ),
  CountrySummary(
    name: "France",
    flagUrl: "https://flagcdn.com/w320/fr.png",
    population: 67400000,
    cca2: "FR",
    capital: "Paris",
  ),
  CountrySummary(
    name: "Canada",
    flagUrl: "https://flagcdn.com/w320/ca.png",
    population: 38000000,
    cca2: "CA",
    capital: "Ottawa",
  ),
  CountrySummary(
    name: "United States",
    flagUrl: "https://flagcdn.com/w320/us.png",
    population: 331000000,
    cca2: "US",
    capital: "Washington, D.C.",
  ),
  CountrySummary(
    name: "Brazil",
    flagUrl: "https://flagcdn.com/w320/br.png",
    population: 212600000,
    cca2: "BR",
    capital: "Brasilia",
  ),
  CountrySummary(
    name: "Japan",
    flagUrl: "https://flagcdn.com/w320/jp.png",
    population: 126500000,
    cca2: "JP",
    capital: "Tokyo",
  ),
  CountrySummary(
    name: "India",
    flagUrl: "https://flagcdn.com/w320/in.png",
    population: 1380000000,
    cca2: "IN",
    capital: "New Delhi",
  ),
];

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            decoration: InputDecoration(
              hintText: "Search for a country",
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
          child: ListView.builder(
            itemCount: countries.length,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemBuilder: (context, index) {
              final country = countries[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        country.flagUrl,
                        width: 60,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 60,
                            height: 40,
                            color: Colors.grey,
                            child: const Icon(Icons.error, size: 20),
                          );
                        },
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
                          Text(
                            "Population: ${formatPopulation(country.population)}",
                            style: TextStyle(
                              color: isDark ? Colors.grey[400] : Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.favorite_border),
                      onPressed: () {},
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
