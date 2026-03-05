import 'package:countries/services/api.dart';
import 'package:countries/utils/utils.dart';
import 'package:countries/widgets/app_error_state.dart';
import 'package:countries/widgets/shimmer_loading.dart';
import 'package:countries/models/models.dart';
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
          ? _buildShimmerLoading()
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
                                _buildStatisticRow("Area", formatArea(_countryDetails!.area), isDark),
                                const SizedBox(height: 16),
                                _buildStatisticRow("Population", formatPopulationFull(_countryDetails!.population), isDark),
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

  Widget _buildShimmerLoading() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerBox(width: double.infinity, height: 250, borderRadius: 0),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBox(width: 150, height: 24),
                const SizedBox(height: 24),
                _buildShimmerRow(),
                const SizedBox(height: 16),
                _buildShimmerRow(),
                const SizedBox(height: 16),
                _buildShimmerRow(),
                const SizedBox(height: 16),
                _buildShimmerRow(),
                const SizedBox(height: 48),
                const ShimmerBox(width: 120, height: 24),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12.0,
                  runSpacing: 12.0,
                  children: List.generate(
                    3,
                    (_) => const ShimmerBox(width: 80, height: 40),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerRow() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ShimmerBox(width: 80, height: 16),
        ShimmerBox(width: 100, height: 16),
      ],
    );
  }
}
