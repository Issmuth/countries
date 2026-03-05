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
  final String cca2;
  final String name;
  final String flagUrl;
  final List<int>? cachedFlagBytes;
  final int population;
  final List<String> capital;
  final String region;
  final String subregion;
  final double area;
  final List<String> timezones;

  const CountryDetails({
    required this.cca2,
    required this.name,
    required this.flagUrl,
    this.cachedFlagBytes,
    required this.population,
    required this.capital,
    required this.region,
    required this.subregion,
    required this.area,
    required this.timezones,
  });

  factory CountryDetails.fromJson(Map<String, dynamic> json) {
    return CountryDetails(
      cca2: json['cca2'] ?? '',
      name: json['name']['common'] ?? '',
      flagUrl: json['flags']['png'] ?? '',
      cachedFlagBytes: null,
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

  factory CountryDetails.fromMap(Map<dynamic, dynamic> map) {
    return CountryDetails(
      cca2: map['cca2'] ?? '',
      name: map['name'] ?? '',
      flagUrl: map['flagUrl'] ?? '',
      cachedFlagBytes: map['cachedFlagBytes'] != null
          ? List<int>.from(map['cachedFlagBytes'])
          : null,
      population: map['population'] ?? 0,
      capital: map['capital'] != null ? List<String>.from(map['capital']) : [],
      region: map['region'] ?? '',
      subregion: map['subregion'] ?? '',
      area: (map['area'] ?? 0).toDouble(),
      timezones: map['timezones'] != null
          ? List<String>.from(map['timezones'])
          : [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cca2': cca2,
      'name': name,
      'flagUrl': flagUrl,
      'cachedFlagBytes': cachedFlagBytes,
      'population': population,
      'capital': capital,
      'region': region,
      'subregion': subregion,
      'area': area,
      'timezones': timezones,
    };
  }

  CountryDetails copyWith({
    String? cca2,
    String? name,
    String? flagUrl,
    List<int>? cachedFlagBytes,
    int? population,
    List<String>? capital,
    String? region,
    String? subregion,
    double? area,
    List<String>? timezones,
  }) {
    return CountryDetails(
      cca2: cca2 ?? this.cca2,
      name: name ?? this.name,
      flagUrl: flagUrl ?? this.flagUrl,
      cachedFlagBytes: cachedFlagBytes ?? this.cachedFlagBytes,
      population: population ?? this.population,
      capital: capital ?? this.capital,
      region: region ?? this.region,
      subregion: subregion ?? this.subregion,
      area: area ?? this.area,
      timezones: timezones ?? this.timezones,
    );
  }

  @override
  List<Object?> get props => [
      cca2,
        name,
        flagUrl,
      cachedFlagBytes,
        population,
        capital,
        region,
        subregion,
        area,
        timezones,
      ];
}