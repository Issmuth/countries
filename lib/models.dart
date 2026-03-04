import 'package:equatable/equatable.dart';

class CountrySummary extends Equatable {
  final String name;
  final String flagUrl;
  final int population;
  final String cca2;

  const CountrySummary({
    required this.name,
    required this.flagUrl,
    required this.population,
    required this.cca2,
  });

  factory CountrySummary.fromJson(Map<String, dynamic> json) {
    return CountrySummary(
      name: json['name']['common'] ?? '',
      flagUrl: json['flags']['png'] ?? '',
      population: json['population'] ?? 0,
      cca2: json['cca2'] ?? '',
    );
  }

  @override
  List<Object?> get props => [name, flagUrl, population, cca2];
}

class CountryDetails extends Equatable {
  final String name;
  final String flagUrl;
  final int population;
  final List<String> capital;
  final String region;
  final String subregion;
  final double area;
  final List<String> timezones;

  const CountryDetails({
    required this.name,
    required this.flagUrl,
    required this.population,
    required this.capital,
    required this.region,
    required this.subregion,
    required this.area,
    required this.timezones,
  });

  factory CountryDetails.fromJson(Map<String, dynamic> json) {
    return CountryDetails(
      name: json['name']['common'] ?? '',
      flagUrl: json['flags']['png'] ?? '',
      population: json['population'] ?? 0,
      capital: json['capital'] != null
          ? List<String>.from(json['capital'])
          : [],
      region: json['region'] ?? '',
      subregion: json['subregion'] ?? '',
      area: (json['area'] ?? 0).toDouble(),
      timezones: json['timezones'] != null
          ? List<String>.from(json['timezones'])
          : [],
    );
  }

  @override
  List<Object?> get props => [
        name,
        flagUrl,
        population,
        capital,
        region,
        subregion,
        area,
        timezones,
      ];
}