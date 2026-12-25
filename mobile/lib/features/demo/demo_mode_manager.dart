import '../../core/kinematics/gait_kinematics_calculator.dart';
import '../../core/ai/multimodal_risk_engine.dart';
import '../../core/database/stridecare_database.dart';

class DemoPatientCase {
  final String patientName;
  final String rawId;
  final int age;
  final String gender;
  final double heightCm;
  final double weightKg;
  final String occupation;
  final int yearsInOccupation;
  final String terrain;
  final double dailyWalkingHours;
  final double womacPain;
  final List<String> painLocations;
  final ExtractedGaitTelemetry kinematics;

  const DemoPatientCase({
    required this.patientName,
    required this.rawId,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.occupation,
    required this.yearsInOccupation,
    required this.terrain,
    required this.dailyWalkingHours,
    required this.womacPain,
    required this.painLocations,
    required this.kinematics,
  });

  double get bmi => weightKg / ((heightCm / 100) * (heightCm / 100));
}

class DemoModeManager {
  static final List<DemoPatientCase> sampleCases = [
    // Case 1: High Risk Assam Tea Garden Plucker
    DemoPatientCase(
      patientName: 'Sunita Das',
      rawId: '9862014492',
      age: 52,
      gender: 'female',
      heightCm: 153.0,
      weightKg: 59.0,
      occupation: 'Tea Garden Worker / Plucker',
      yearsInOccupation: 22,
      terrain: 'Tea Garden Contours (Assam)',
      dailyWalkingHours: 8.0,
      womacPain: 7.0,
      painLocations: const ['Right Knee', 'Lower Back / Lumbar'],
      kinematics: const ExtractedGaitTelemetry(
        strideLengthCm: 88.5,
        stepLengthCm: 44.2,
        cadenceStepsMin: 92.0,
        walkingVelocityMps: 0.81,
        stancePhasePercent: 68.0,
        swingPhasePercent: 32.0,
        symmetryIndex: 0.78,
        leftKneeFlexionRomDeg: 51.2,
        rightKneeFlexionRomDeg: 41.5,
        leftKneeExtensionDeg: 3.5,
        rightKneeExtensionDeg: 9.8,
        pelvicTiltRangeDeg: 7.5,
        biomechanicalFlags: [
          'Restricted Knee Flexion ROM (<48°)',
          'Fixed Extension Deficit (>8°)',
          'Antalgic Limp Asymmetry',
        ],
        calibrationScaleUsed: 0.0021,
      ),
    ),

    // Case 2: High Risk Meghalaya Jhum Step Cultivator
    DemoPatientCase(
      patientName: 'Bantei Lyngdoh',
      rawId: '9856019921',
      age: 49,
      gender: 'male',
      heightCm: 164.0,
      weightKg: 64.0,
      occupation: 'Jhum Step Cultivator',
      yearsInOccupation: 25,
      terrain: 'Steep Slopes (Khasi/Mizo Hills)',
      dailyWalkingHours: 9.0,
      womacPain: 8.0,
      painLocations: const ['Left Knee', 'Right Knee', 'Ankle Joint'],
      kinematics: const ExtractedGaitTelemetry(
        strideLengthCm: 84.0,
        stepLengthCm: 42.0,
        cadenceStepsMin: 88.0,
        walkingVelocityMps: 0.76,
        stancePhasePercent: 69.5,
        swingPhasePercent: 30.5,
        symmetryIndex: 0.74,
        leftKneeFlexionRomDeg: 39.8,
        rightKneeFlexionRomDeg: 42.1,
        leftKneeExtensionDeg: 10.2,
        rightKneeExtensionDeg: 8.5,
        pelvicTiltRangeDeg: 8.2,
        biomechanicalFlags: [
          'Severe Bilateral Knee Flexion Restriction',
          'Downhill Impact Gait Stride Shortening',
          'Extension Deficit Bilateral',
        ],
        calibrationScaleUsed: 0.0021,
      ),
    ),

    // Case 3: Low Risk Young Artisan
    DemoPatientCase(
      patientName: 'Lalbiaka Ralte',
      rawId: '9863021104',
      age: 34,
      gender: 'male',
      heightCm: 168.0,
      weightKg: 62.0,
      occupation: 'Bamboo / Cane Artisan',
      yearsInOccupation: 8,
      terrain: 'Flat Rural Pavements',
      dailyWalkingHours: 4.0,
      womacPain: 2.0,
      painLocations: const ['Lower Back / Lumbar'],
      kinematics: const ExtractedGaitTelemetry(
        strideLengthCm: 124.0,
        stepLengthCm: 62.0,
        cadenceStepsMin: 108.0,
        walkingVelocityMps: 1.15,
        stancePhasePercent: 61.0,
        swingPhasePercent: 39.0,
        symmetryIndex: 0.94,
        leftKneeFlexionRomDeg: 62.5,
        rightKneeFlexionRomDeg: 61.8,
        leftKneeExtensionDeg: 2.1,
        rightKneeExtensionDeg: 2.0,
        pelvicTiltRangeDeg: 4.8,
        biomechanicalFlags: [],
        calibrationScaleUsed: 0.0021,
      ),
    ),
  ];
}
