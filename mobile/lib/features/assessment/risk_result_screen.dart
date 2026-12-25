import 'package:flutter/material.dart';
import '../../core/ai/multimodal_risk_engine.dart';
import '../../core/kinematics/gait_kinematics_calculator.dart';
import '../../core/guidance/ner_nutrition_guidance.dart';
import '../../core/database/stridecare_database.dart';
import '../guidance/care_plan_screen.dart';

class RiskResultScreen extends StatefulWidget {
  final String patientIdHash;
  final int age;
  final String gender;
  final double heightCm;
  final double weightKg;
  final double bmi;
  final String occupation;
  final int yearsInOccupation;
  final String terrain;
  final double dailyWalkingHours;
  final double womacPain;
  final List<String> painLocations;
  final ExtractedGaitTelemetry kinematics;

  const RiskResultScreen({
    super.key,
    required this.patientIdHash,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.bmi,
    required this.occupation,
    required this.yearsInOccupation,
    required this.terrain,
    required this.dailyWalkingHours,
    required this.womacPain,
    required this.painLocations,
    required this.kinematics,
  });

  @override
  State<RiskResultScreen> createState() => _RiskResultScreenState();
}

class _RiskResultScreenState extends State<RiskResultScreen> {
  late RiskOutcome _outcome;
  late LocalizedDietRegimen _diet;
  late List<KneeExercise> _exercises;
  bool _isSavedLocally = false;

  @override
  void initState() {
    super.initState();
    // Execute local edge multimodal feature fusion
    _outcome = MultiModalRiskEngine.evaluateRisk(
      age: widget.age,
      bmi: widget.bmi,
      womacPain: widget.womacPain,
      primaryOccupation: widget.occupation,
      kinematics: widget.kinematics,
    );

    _diet = NerNutritionGuidance.getDietForRisk(_outcome.riskIndex);
    _exercises = NerNutritionGuidance.getKneeExercises(_outcome.riskIndex);

    _saveScreeningToOfflineDb();
  }

  Future<void> _saveScreeningToOfflineDb() async {
    final record = LocalScreeningRecord(
      id: 'SCR-${DateTime.now().millisecondsSinceEpoch}',
      patientIdHash: widget.patientIdHash,
      campId: 'CAMP-NER-FIELD-01',
      ashaWorkerId: 'ASHA-NER-01',
      age: widget.age,
      gender: widget.gender,
      heightCm: widget.heightCm,
      weightKg: widget.weightKg,
      bmi: widget.bmi,
      primaryOccupation: widget.occupation,
      yearsInOccupation: widget.yearsInOccupation,
      terrainExposure: widget.terrain,
      dailyWalkingHours: widget.dailyWalkingHours,
      womacPainScore: widget.womacPain,
      womacTotalScore: widget.womacPain * 1.5,
      painLocations: widget.painLocations,
      screeningTimestamp: DateTime.now().toIso8601String(),
      isSynced: false,
      kinematicsData: {
        'stride_length_cm': widget.kinematics.strideLengthCm,
        'step_length_cm': widget.kinematics.stepLengthCm,
        'cadence_steps_min': widget.kinematics.cadenceStepsMin,
        'walking_velocity_mps': widget.kinematics.walkingVelocityMps,
        'symmetry_index': widget.kinematics.symmetryIndex,
        'left_knee_flexion_rom_deg': widget.kinematics.leftKneeFlexionRomDeg,
        'right_knee_flexion_rom_deg': widget.kinematics.rightKneeFlexionRomDeg,
        'left_knee_extension_deg': widget.kinematics.leftKneeExtensionDeg,
        'right_knee_extension_deg': widget.kinematics.rightKneeExtensionDeg,
      },
      riskData: {
        'risk_index': _outcome.riskIndex.name,
        'composite_score': _outcome.compositeScore,
        'confidence_score': _outcome.confidenceScore,
        'occupational_multiplier': _outcome.occupationalMultiplier,
        'referral_recommended': _outcome.referralRecommended,
        'clinical_summary': _outcome.clinicalSummary,
      },
      nutritionData: {
        'lakadong_turmeric_mg': _diet.lakadongTurmericDailyMg,
        'centella_rx': _diet.centellaAsiaticaRx,
      },
    );

    await StrideCareDatabase.instance.insertScreening(record);
    setState(() => _isSavedLocally = true);
  }

  Color _getRiskColor() {
    switch (_outcome.riskIndex) {
      case RiskLevel.low:
        return const Color(0xFF10B981);
      case RiskLevel.moderate:
        return const Color(0xFFF59E0B);
      case RiskLevel.high:
        return const Color(0xFFEF4444);
    }
  }

  String _getRiskTitle() {
    switch (_outcome.riskIndex) {
      case RiskLevel.low:
        return 'LOW OSTEOARTHRITIS RISK';
      case RiskLevel.moderate:
        return 'MODERATE OA RISK (EARLY ONSET)';
      case RiskLevel.high:
        return 'HIGH RISK · CLINICAL REFERRAL';
    }
  }

  @override
  Widget build(BuildContext context) {
    final riskColor = _getRiskColor();

    return Scaffold(
      backgroundColor: const Color(0xFF0B1120),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111C34),
        title: const Text('StrideCare · Risk Assessment', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          if (_isSavedLocally)
            const Padding(
              padding: EdgeInsets.only(right: 14.0),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Color(0xFF10B981), size: 16),
                  SizedBox(width: 4),
                  Text('Saved Locally', style: TextStyle(color: Color(0xFF10B981), fontSize: 12)),
                ],
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Prominent Color-Coded Risk Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: riskColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: riskColor, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _getRiskTitle(),
                        style: TextStyle(color: riskColor, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 0.5),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black45,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${(_outcome.confidenceScore * 100).round()}% Confidence',
                          style: const TextStyle(color: Colors.white70, fontSize: 11, fontFamily: 'monospace'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${_outcome.compositeScore.toStringAsFixed(1)} / 100',
                        style: TextStyle(color: riskColor, fontWeight: FontWeight.w900, fontSize: 32, fontFamily: 'monospace'),
                      ),
                      Text(
                        'Occ Multiplier: ${_outcome.occupationalMultiplier}x',
                        style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _outcome.clinicalSummary,
                    style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Extracted Kinematics Readout
            const Text(
              'Extracted Gait Kinematics (ArUco Metric Calibrated)',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 10),

            // Grid of Kinematics
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 2.1,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                _buildMetricCard(
                  'Stride Length',
                  '${widget.kinematics.strideLengthCm.toStringAsFixed(1)} cm',
                  widget.kinematics.strideLengthCm < 100 ? Colors.amber : const Color(0xFF10B981),
                ),
                _buildMetricCard(
                  'Walking Velocity',
                  '${widget.kinematics.walkingVelocityMps.toStringAsFixed(2)} m/s',
                  widget.kinematics.walkingVelocityMps < 1.0 ? Colors.amber : const Color(0xFF10B981),
                ),
                _buildMetricCard(
                  'Cadence',
                  '${widget.kinematics.cadenceStepsMin.round()} spm',
                  Colors.white,
                ),
                _buildMetricCard(
                  'Gait Symmetry',
                  '${(widget.kinematics.symmetryIndex * 100).round()}%',
                  widget.kinematics.symmetryIndex < 0.85 ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Knee ROM (Left vs Right)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF111C34),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Knee Flexion Range of Motion (ROM)', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Left Knee: ${widget.kinematics.leftKneeFlexionRomDeg.toStringAsFixed(1)}°',
                        style: TextStyle(
                          color: widget.kinematics.leftKneeFlexionRomDeg < 48 ? Colors.red : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                      Text(
                        'Right Knee: ${widget.kinematics.rightKneeFlexionRomDeg.toStringAsFixed(1)}°',
                        style: TextStyle(
                          color: widget.kinematics.rightKneeFlexionRomDeg < 48 ? Colors.red : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Biomechanical Flags
            if (_outcome.biomechanicalFlags.isNotEmpty) ...[
              const Text('Biomechanical Strain Indicators', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _outcome.biomechanicalFlags.map((flag) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.4)),
                    ),
                    child: Text('⚠ $flag', style: const TextStyle(color: Color(0xFFF87171), fontSize: 12, fontWeight: FontWeight.w600)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
            ],

            // Action Buttons
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.eco),
                label: const Text('View Localized Nutrition & Knee Care Plan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CarePlanScreen(
                        patientIdHash: widget.patientIdHash,
                        risk: _outcome.riskIndex,
                        diet: _diet,
                        exercises: _exercises,
                        referralRecommended: _outcome.referralRecommended,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111C34),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: valueColor, fontWeight: FontWeight.w800, fontSize: 18, fontFamily: 'monospace')),
        ],
      ),
    );
  }
}
