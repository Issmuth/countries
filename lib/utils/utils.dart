String formatPopulation(int population) {
  if (population >= 1000000000) {
    return "${(population / 1000000000).toStringAsFixed(1)}B";
  } else if (population >= 1000000) {
    return "${(population / 1000000).toStringAsFixed(1)}M";
  } else if (population >= 1000) {
    return "${(population / 1000).toStringAsFixed(1)}K";
  } else {
    return population.toString();
  }
}

String formatArea(double area) {
  // Format area with commas
  final formatted = area.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
  return "$formatted sq km";
}

String formatPopulationFull(int population) {
  if (population >= 1000000000) {
    return "${(population / 1000000000).toStringAsFixed(2)} billion";
  } else if (population >= 1000000) {
    return "${(population / 1000000).toStringAsFixed(2)} million";
  } else {
    // formatted with commas
    return population.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
  }
}
