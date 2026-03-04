import 'package:equatable/equatable.dart';

class CountrySummary extends Equatable {
  final String name;
  final String flagUrl;
  final int population;
  final String cca2;
  final String? capital;

  const CountrySummary({
    required this.name,
    required this.flagUrl,
    required this.population,
    required this.cca2,
    this.capital,
  });

  @override
  List<Object?> get props => [name, flagUrl, population, cca2, capital];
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