import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:countries/models/models.dart';

class CountriesApi {
  static const String _baseUrl = 'https://restcountries.com/v3.1';

  Future<List<CountrySummary>> getAllCountries() async {
    const String url = '$_baseUrl/all?fields=name,flags,population,cca2';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => CountrySummary.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load countries');
    }
  }

  Future<List<CountrySummary>> getCountryByName(String name) async {
    final String url = '$_baseUrl/name/$name?fields=name,flags,population,cca2';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => CountrySummary.fromJson(json)).toList();
    } else if (response.statusCode == 404) {
      return [];
    } else {
      throw Exception('Failed to load country');
    }
  }

  Future<CountryDetails> getCountryByCode(String code) async {
    final String url = '$_baseUrl/alpha/$code?fields=name,flags,population,capital,region,subregion,area,timezones,cca2';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final dynamic data = json.decode(response.body);
      return CountryDetails.fromJson(data);
    } else {
      throw Exception('Failed to load country details');
    }
  }
}
