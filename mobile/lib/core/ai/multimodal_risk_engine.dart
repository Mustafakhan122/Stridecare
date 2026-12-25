import 'dart:math';
import '../constants/occupational_multipliers.dart';
import '../kinematics/gait_kinematics_calculator.dart';

enum RiskLevel {
  low,
  moderate,
  high,
}

class RiskOutcome {
  final RiskLevel riskIndex;
  final double confidenceScore;
  final double compositeScore;
  final double kinematicScore;
  final double clinicalScore;
  final double occupationalMultiplier;
  final List<String> biomechanicalFlags;
  final String clinicalSummary;
  final bool referralRecommended;
  final String urgencyLevel;

  const RiskOutcome({
    required this.riskIndex,
    required this.confidenceScore,
    required this.compositeScore,
    required this.kinematicScore,
    required this.clinicalScore,
    required this.occupationalMultiplier,
    required this.biomechanicalFlags,
    required this.clinicalSummary,
    required this.referralRecommended,
    required this.urgencyLevel,
  });
}

class MultiModalRiskEngine {
  /// Local edge inference feature fusion algorithm
  static RiskOutcome evaluateRisk({
    required int age,
    required double bmi,
    required double womacPain, // 0 to 10
    required String primaryOccupation,
    required ExtractedGaitTelemetry kinematics,
  }) {
    // 1. Clinical Sub-Score (0-100)
    // Age factor (50+ years carries progressive OA degeneration risk)
    final ageScore = ((age - 35).clamp(0, 45) / 45.0) * 30.0;
    // BMI factor (BMI > 25 adds mechanical joint compressive overload)
    final bmiScore = ((bmi - 22.0).clamp(0.0, 18.0) / 18.0) * 30.0;
    // WOMAC Pain score (0-10 normalized to 40 points)
    final painScore = (womacPain / 10.0) * 40.0;
    final clinicalScore = (ageScore + bmiScore + painScore).clamp(0.0, 100.0);

    // 2. Kinematic Sub-Score (0-100)
    double kinScore = 0.0;

    // Stride length penalty (< 115cm indicates restricted antalgic gait)
    if (kinematics.strideLengthCm < 115.0) {
      kinScore += ((115.0 - kinematics.strideLengthCm) / 45.0) * 25.0;
    }

    // Walking velocity penalty (< 1.1 m/s)
    if (kinematics.walkingVelocityMps < 1.1) {
      kinScore += ((1.1 - kinematics.walkingVelocityMps) / 0.6) * 20.0;
    }

    // Knee Flexion ROM restriction (< 55 deg)
    final minRom = min(kinematics.leftKneeFlexionRomDeg, kinematics.rightKneeFlexionRomDeg);
    if (minRom < 55.0) {
      kinScore += ((55.0 - minRom) / 25.0) * 30.0;
    }

    // Gait Asymmetry penalty (Symmetry < 0.90)
    if (kinematics.symmetryIndex < 0.90) {
      kinScore += ((0.90 - kinematics.symmetryIndex) / 0.30) * 25.0;
    }

    final kinematicScore = kinScore.clamp(0.0, 100.0);

    // 3. Occupational Multiplier
    final occMultiplier = OccupationalMultipliers.getMultiplier(primaryOccupation);

    // 4. Feature Fusion Composite Formula: (0.45 * Kinematics + 0.55 * Clinical) * Multiplier
    final baseComposite = (0.45 * kinematicScore) + (0.55 * clinicalScore);
    final compositeScore = (baseComposite * occMultiplier).clamp(0.0, 100.0);

    // 5. Risk Categorization
    RiskLevel riskIndex;
    bool referral = false;
    String urgency = 'routine';

    if (compositeScore < 38.0) {
      riskIndex = RiskLevel.low;
      urgency = 'routine';
    } else if (compositeScore < 64.0) {
      riskIndex = RiskLevel.moderate;
      urgency = 'priority';
      referral = (occMultiplier >= 1.40 && womacPain >= 5.0);
    } else {
      riskIndex = RiskLevel.high;
      urgency = 'urgent';
      referral = true;
    }

    // Clinical Summary Generation
    final flags = List<String>.from(kinematics.biomechanicalFlags);
    if (occMultiplier >= 1.30) {
      flags.add('High-Strain Occupation ($primaryOccupation): ${occMultiplier}x exposure multiplier');
    }

    String summary;
    switch (riskIndex) {
      case RiskLevel.low:
        summary = 'Normal gait mechanics with low joint degradation probability. Standard health camp maintenance.';
        break;
      case RiskLevel.moderate:
        summary = 'Early symptomatic OA indicators with occupational strain exposure. Prescribe Lakadong turmeric and knee quad isometric therapy.';
        break;
      case RiskLevel.high:
        summary = 'Advanced biomechanical impairment with reduced ROM and marked antalgic asymmetry. Refer to Orthopedic Specialist at District Hospital.';
        break;
    }

    return RiskOutcome(
      riskIndex: riskIndex,
      confidenceScore: 0.88,
      compositeScore: compositeScore,
      kinematicScore: kinematicScore,
      clinicalScore: clinicalScore,
      occupationalMultiplier: occMultiplier,
      biomechanicalFlags: flags,
      clinicalSummary: summary,
      referralRecommended: referral,
      urgencyLevel: urgency,
    );
  }
}
