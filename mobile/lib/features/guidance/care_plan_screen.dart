import 'package:flutter/material.dart';
import '../../core/ai/multimodal_risk_engine.dart';
import '../../core/guidance/ner_nutrition_guidance.dart';

class CarePlanScreen extends StatelessWidget {
  final String patientIdHash;
  final RiskLevel risk;
  final LocalizedDietRegimen diet;
  final List<KneeExercise> exercises;
  final bool referralRecommended;

  const CarePlanScreen({
    super.key,
    required this.patientIdHash,
    required this.risk,
    required this.diet,
    required this.exercises,
    required this.referralRecommended,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1120),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111C34),
        title: const Text('StrideCare · Actionable Guidance', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Color(0xFF10B981)),
            tooltip: 'Share via WhatsApp / Bluetooth',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Digital Summary Report queued for WhatsApp / Bluetooth transmission'),
                  backgroundColor: Color(0xFF10B981),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Referral Alert Banner if High Risk
            if (referralRecommended)
              Container(
                margin: const EdgeInsets.only(bottom: 18),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFEF4444)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.local_hospital, color: Color(0xFFEF4444), size: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Priority Orthopedic Referral Recommended: Antalgic gait and marked joint ROM deficit observed. Refer to District Hospital.',
                        style: TextStyle(color: Color(0xFFF87171), fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

            // Localized Anti-inflammatory Nutrition
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF111C34),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF1E3258)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.eco, color: Color(0xFF10B981), size: 22),
                      SizedBox(width: 8),
                      Text(
                        'North Eastern Anti-Inflammatory Nutrition',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Lakadong Turmeric Dosage
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF182848),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.medication, color: Colors.amber, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Lakadong Turmeric (High Curcumin 7.5%)', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                              Text(
                                '${diet.lakadongTurmericDailyMg} mg / day',
                                style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const Text('Mix with warm milk + pinch of black pepper (piperine)', style: TextStyle(color: Colors.white70, fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Centella Asiatica / Manimuni
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF182848),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Regional Botanical (Manimuni / Thankuni)', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                        const SizedBox(height: 2),
                        Text(diet.centellaAsiaticaRx, style: const TextStyle(color: Color(0xFF06B6D4), fontWeight: FontWeight.w600, fontSize: 13)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Foods to Increase
                  const Text('Recommended Local Anti-Inflammatory Foods:', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: diet.antiInflammatoryFoods.map((f) => Chip(
                      label: Text(f, style: const TextStyle(color: Color(0xFF10B981), fontSize: 11)),
                      backgroundColor: const Color(0xFF182848),
                      side: BorderSide.none,
                      padding: EdgeInsets.zero,
                    )).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Targeted Knee Exercises
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF111C34),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF1E3258)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.fitness_center, color: Color(0xFF06B6D4), size: 22),
                      SizedBox(width: 8),
                      Text(
                        'Targeted Knee Physiotherapy & Isometric Sets',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  ...exercises.map((ex) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF182848),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(ex.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(4)),
                              child: Text(ex.targetJoint, style: const TextStyle(color: Color(0xFF06B6D4), fontSize: 10)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(ex.description, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                        const SizedBox(height: 6),
                        Text('${ex.repetitions} · ${ex.frequency}', style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 11)),
                      ],
                    ),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Back to Intake Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF1E3258)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Return to Patient Roster'),
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
