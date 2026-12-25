class OccupationalMultipliers {
  static const Map<String, double> multipliers = {
    'Jhum Step Cultivator': 1.45,
    'Tea Garden Worker / Plucker': 1.40,
    'Hill Terrain Porter / Carrier': 1.30,
    'Terrace Paddy Farmer': 1.25,
    'Bamboo / Cane Artisan': 1.15,
    'Handloom Weaver': 1.15,
    'Sedentary / Office Worker': 1.00,
    'Other Rural Occupation': 1.10,
  };

  static double getMultiplier(String occupation) {
    return multipliers[occupation] ?? 1.10;
  }

  static const List<String> terrainTypes = [
    'Steep Slopes (Khasi/Mizo Hills)',
    'Graded Terraces / Jhum land',
    'Tea Garden Contours (Assam)',
    'Valley / Gentle Footpaths (Manipur)',
    'Flat Rural Pavements',
  ];
}
