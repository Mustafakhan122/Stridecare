import 'package:flutter_test/flutter_test.dart';
import '../lib/core/aruco/aruco_calibrator.dart';
import '../lib/core/kinematics/gait_kinematics_calculator.dart';
import '../lib/core/ai/multimodal_risk_engine.dart';
import '../lib/core/database/stridecare_database.dart';

void main() {
  group('StrideCare ArUco Floor Calibration Engine', () {
    test('Calculates valid scale factor from 4 corners of 15cm marker', () {
      final result = ArUcoCalibrator.calibrateFromCorners(
        markerId: 4,
        corners: const [
          Point2D(100, 100),
          Point2D(200, 100),
          Point2D(200, 200),
          Point2D(100, 200),
        ],
        physicalSideMeters: 0.15,
        cameraPitchDegrees: 20.0,
      );

      expect(result.isValid, isTrue);
      expect(result.pixelToMeterScale, greaterThan(0.001));
      expect(result.pixelToMeterScale, lessThan(0.01));
      expect(result.confidence, greaterThanOrEqualTo(0.7));
    });
  });

  group('StrideCare Lower-Limb Joint Angular Kinematics', () {
    test('Computes exact 90 degree angle between orthogonal segments', () {
      const hip = JointKeypoint(100, 0);
      const knee = JointKeypoint(100, 100);
      const ankle = JointKeypoint(200, 100);

      final angle = GaitKinematicsCalculator.computeJointAngleDeg(hip, knee, ankle);
      expect(angle, closeTo(90.0, 0.01));
    });

    test('Computes exact 180 degree angle for straight aligned limb', () {
      const hip = JointKeypoint(100, 0);
      const knee = JointKeypoint(100, 100);
      const ankle = JointKeypoint(100, 200);

      final angle = GaitKinematicsCalculator.computeJointAngleDeg(hip, knee, ankle);
      expect(angle, closeTo(180.0, 0.01));
    });
  });

  group('StrideCare Multi-Modal Risk Feature Fusion', () {
    test('Applies 1.40x Tea Plucker multiplier and detects High Risk for symptomatic subject', () {
      const mockKinematics = ExtractedGaitTelemetry(
        strideLengthCm: 85.0, // restricted stride
        stepLengthCm: 42.5,
        cadenceStepsMin: 88.0,
        walkingVelocityMps: 0.78,
        stancePhasePercent: 68.0,
        swingPhasePercent: 32.0,
        symmetryIndex: 0.76, // marked asymmetry
        leftKneeFlexionRomDeg: 42.0, // restricted ROM
        rightKneeFlexionRomDeg: 40.0,
        leftKneeExtensionDeg: 8.5,
        rightKneeExtensionDeg: 9.0,
        pelvicTiltRangeDeg: 7.2,
        biomechanicalFlags: ['Restricted Knee Flexion ROM'],
        calibrationScaleUsed: 0.002,
      );

      final outcome = MultiModalRiskEngine.evaluateRisk(
        age: 52,
        bmi: 26.2,
        womacPain: 7.0,
        primaryOccupation: 'Tea Garden Worker / Plucker',
        kinematics: mockKinematics,
      );

      expect(outcome.occupationalMultiplier, equals(1.40));
      expect(outcome.riskIndex, equals(RiskLevel.high));
      expect(outcome.referralRecommended, isTrue);
      expect(outcome.urgencyLevel, equals('urgent'));
    });
  });

  group('Security & Data Anonymization', () {
    test('Hashes phone number into standard pseudo-anonymous token', () {
      final token = StrideCareDatabase.hashPatientIdentifier('9862014492');
      expect(token, startsWith('NER-PT-'));
      expect(token.length, equals(15));
    });
  });
}
