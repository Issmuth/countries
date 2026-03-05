import 'package:countries/api.dart';
import 'package:countries/app_error_state.dart';
import 'package:countries/models.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart';

class CountryDetailsPage extends StatefulWidget {
  final String title;
  final String countryCode;
  final CountryDetails? initialDetails;

  const CountryDetailsPage({
    super.key,
    required this.title,
    required this.countryCode,
    this.initialDetails,
  });

  @override
  State<CountryDetailsPage> createState() => _CountryDetailsPageState();
}

class _CountryDetailsPageState extends State<CountryDetailsPage> {
  CountryDetails? _countryDetails;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.initialDetails != null) {
      _countryDetails = widget.initialDetails;
      _isLoading = false;
      return;
    }
    _fetchCountryDetails();
  }

  Future<void> _fetchCountryDetails() async {
    try {
      final details = await CountriesApi().getCountryByCode(widget.countryCode);
      if (mounted) {
        setState(() {
          _countryDetails = details;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to load country details';
          _isLoading = false;
        });
      }
    }
  }

  String _formatArea(double area) {
    // Format area with commas
    final formatted = area.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
    return "$formatted sq km";
  }

  String _formatPopulationFull(int population) {
    if (population >= 1000000000) {
      return "${(population / 1000000000).toStringAsFixed(2)} billion";
    } else if (population >= 1000000) {
      return "${(population / 1000000).toStringAsFixed(2)} million";
    } else {
      // formatted with commas
      return population.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        // Make sure back button is visible and works automatically
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? AppErrorState(
                  message: _errorMessage!,
                  onRetry: _fetchCountryDetails,
                )
              : _countryDetails == null
                  ? const Center(child: Text("No data available"))
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 250,
                            child: _countryDetails!.cachedFlagBytes != null
                                ? Image.memory(
                                    Uint8List.fromList(
                                      _countryDetails!.cachedFlagBytes!,
                                    ),
                                    fit: BoxFit.cover,
                                  )
                                : Image.network(
                                    _countryDetails!.flagUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) {
                                      return Container(
                                        color: Colors.grey,
                                        child:
                                            const Icon(Icons.error, size: 50),
                                      );
                                    },
                                  ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Key Statistics",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                _buildStatisticRow("Area", _formatArea(_countryDetails!.area), isDark),
                                const SizedBox(height: 16),
                                _buildStatisticRow("Population", _formatPopulationFull(_countryDetails!.population), isDark),
                                const SizedBox(height: 16),
                                _buildStatisticRow("Region", _countryDetails!.region, isDark),
                                const SizedBox(height: 16),
                                _buildStatisticRow("Sub Region", _countryDetails!.subregion, isDark),
                                const SizedBox(height: 48), // Spacing before Timezone
                                const Text(
                                  "Timezone",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 12.0,
                                  runSpacing: 12.0,
                                  children: _countryDetails!.timezones.map((tz) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: isDark ? Colors.grey[800]! : Colors.grey[300]!),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        tz,
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
    );
  }

  Widget _buildStatisticRow(String label, String value, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
