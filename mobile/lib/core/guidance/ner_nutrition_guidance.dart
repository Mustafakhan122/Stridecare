import '../ai/multimodal_risk_engine.dart';

class LocalizedDietRegimen {
  final int lakadongTurmericDailyMg;
  final String centellaAsiaticaRx;
  final List<String> regionalHerbs;
  final List<String> antiInflammatoryFoods;
  final List<String> foodsToAvoid;
  final double dailyHydrationLiters;

  const LocalizedDietRegimen({
    required this.lakadongTurmericDailyMg,
    required this.centellaAsiaticaRx,
    required this.regionalHerbs,
    required this.antiInflammatoryFoods,
    required this.foodsToAvoid,
    required this.dailyHydrationLiters,
  });
}

class KneeExercise {
  final String name;
  final String description;
  final String targetJoint;
  final String repetitions;
  final String frequency;

  const KneeExercise({
    required this.name,
    required this.description,
    required this.targetJoint,
    required this.repetitions,
    required this.frequency,
  });
}

class NerNutritionGuidance {
  static LocalizedDietRegimen getDietForRisk(RiskLevel risk) {
    switch (risk) {
      case RiskLevel.low:
        return const LocalizedDietRegimen(
          lakadongTurmericDailyMg: 500,
          centellaAsiaticaRx: 'Fresh Manimuni leaf infusion once weekly with morning tea',
          regionalHerbs: ['Lakadong Turmeric (7.5% Curcumin)', 'Wild Forest Ginger'],
          antiInflammatoryFoods: ['Steamed local greens (Lai xaak)', 'Fermented soy (Akhuni)', 'Local mountain black rice'],
          foodsToAvoid: ['Refined palm oil', 'High-sodium sun-dried salted fish'],
          dailyHydrationLiters: 2.5,
        );
      case RiskLevel.moderate:
        return const LocalizedDietRegimen(
          lakadongTurmericDailyMg: 800,
          centellaAsiaticaRx: 'Centella Asiatica (Manimuni / Thankuni) crushed leaf paste 1 tablespoon daily with honey',
          regionalHerbs: ['Lakadong Turmeric (Jaintia Hills)', 'Fresh Piperine Black Pepper', 'Bamboo Shoot broth (fermented Khorisa)'],
          antiInflammatoryFoods: ['Small river fish rich in Omega-3', 'Fresh Dhekia xaak (fern fiddleheads)', 'Boiled pumpkin with ginger'],
          foodsToAvoid: ['Deep fried snacks', 'Refined sugar', 'Excess nightshade vegetables if stiffness flares'],
          dailyHydrationLiters: 3.0,
        );
      case RiskLevel.high:
        return const LocalizedDietRegimen(
          lakadongTurmericDailyMg: 1200,
          centellaAsiaticaRx: 'Clinical dose Manimuni leaf extract twice daily with warm water + piperine for maximum synovial absorption',
          regionalHerbs: ['Lakadong Turmeric grade-A extract', 'Black piperine', 'Holy Basil (Tulsi)', 'Garlic infusion'],
          antiInflammatoryFoods: ['Collagen rich local bone broth', 'Turmeric golden milk with nutmeg', 'Fresh river fish curry', 'Papaya soup'],
          foodsToAvoid: ['Processed red meat', 'Alcohol', 'Stale refrigerated food', 'Deep fried flour'],
          dailyHydrationLiters: 3.2,
        );
    }
  }

  static List<KneeExercise> getKneeExercises(RiskLevel risk) {
    final baseExercises = [
      const KneeExercise(
        name: 'Isometric Quadriceps Setting',
        description: 'Sit with leg straight. Press the back of your knee flat into the mat by tightening thigh muscle. Hold for 5 seconds.',
        targetJoint: 'Quadriceps Femoris / Patella',
        repetitions: '10 repetitions per leg',
        frequency: '2 times daily (Morning & Evening)',
      ),
      const KneeExercise(
        name: 'Seated Straight Leg Raise',
        description: 'Sit upright on a sturdy chair. Slowly lift one foot until the leg is horizontal. Hold 3 seconds then lower gently.',
        targetJoint: 'Vastus Medialis & Rectus Femoris',
        repetitions: '12 repetitions per leg',
        frequency: 'Daily before occupational work',
      ),
      const KneeExercise(
        name: 'Seated Hamstring Heel Dig',
        description: 'Sit tall, dig heel into floor while gently flexing hamstring without moving joint aggressively.',
        targetJoint: 'Posterior Knee Stabilizers',
        repetitions: '8 repetitions per leg',
        frequency: 'Daily after work',
      ),
    ];

    if (risk == RiskLevel.high) {
      return [
        const KneeExercise(
          name: 'Gentle Passive Knee Extension Range',
          description: 'Rest heel on a low stool with knee unsupported for 2 minutes to gently regain extension alignment.',
          targetJoint: 'Knee Joint Capsule',
          repetitions: '3 minutes hold',
          frequency: 'Morning upon waking',
        ),
        baseExercises[0], // Quadriceps setting
      ];
    }

    return baseExercises;
  }
}
