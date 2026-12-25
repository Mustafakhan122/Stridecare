import 'package:flutter/material.dart';
import '../../core/constants/occupational_multipliers.dart';
import '../../core/database/stridecare_database.dart';
import '../walk_test/walk_test_capture_screen.dart';

class PatientIntakeScreen extends StatefulWidget {
  const PatientIntakeScreen({super.key});

  @override
  State<PatientIntakeScreen> createState() => _PatientIntakeScreenState();
}

class _PatientIntakeScreenState extends State<PatientIntakeScreen> {
  final _phoneOrIdController = TextEditingController();
  int _age = 48;
  String _gender = 'female';
  double _heightCm = 156.0;
  double _weightKg = 58.0;
  String _occupation = 'Tea Garden Worker / Plucker';
  int _yearsInOccupation = 18;
  String _terrain = 'Tea Garden Contours (Assam)';
  double _dailyWalkingHours = 7.5;
  double _womacPain = 6.0; // 0 to 10 visual slider
  final Set<String> _selectedPainLocations = {'Right Knee', 'Left Knee'};

  double get _bmi => _weightKg / ((_heightCm / 100) * (_heightCm / 100));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1120),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111C34),
        title: const Text(
          'StrideCare · Patient Field Intake',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bolt, color: Colors.amber),
            tooltip: 'Load Quick Demo Profile',
            onPressed: _loadDemoProfile,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ASHA Helper Tip
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF182848),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF1E3258)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.touch_app, color: Color(0xFF06B6D4), size: 22),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Zero-Typing Mode: Tap visual body parts & sliders for fast field intake.',
                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Pseudo-Anonymous Patient ID Input
            const Text(
              'Patient Phone / ASHA Token (Anonymized locally)',
              style: TextStyle(color: Color(0xFFF1F5F9), fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _phoneOrIdController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: Colors.white, fontFamily: 'monospace'),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF111C34),
                hintText: 'e.g. 9862012345 or ASHA-TK-402',
                hintStyle: const TextStyle(color: Color(0xFF64748B)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                prefixIcon: const Icon(Icons.badge, color: Color(0xFF10B981)),
              ),
            ),
            const SizedBox(height: 18),

            // Age & Gender Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Age: $_age years', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      Slider(
                        value: _age.toDouble(),
                        min: 20,
                        max: 85,
                        divisions: 65,
                        activeColor: const Color(0xFF10B981),
                        onChanged: (v) => setState(() => _age = v.round()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111C34),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButton<String>(
                    value: _gender,
                    dropdownColor: const Color(0xFF111C34),
                    underline: const SizedBox(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    items: const [
                      DropdownMenuItem(value: 'female', child: Text('Female')),
                      DropdownMenuItem(value: 'male', child: Text('Male')),
                      DropdownMenuItem(value: 'other', child: Text('Other')),
                    ],
                    onChanged: (v) => setState(() => _gender = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Height, Weight & Auto BMI
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF111C34),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      const Text('Height', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                      Text('${_heightCm.round()} cm', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Column(
                    children: [
                      const Text('Weight', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                      Text('${_weightKg.round()} kg', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Column(
                    children: [
                      const Text('Auto BMI', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                      Text(
                        _bmi.toStringAsFixed(1),
                        style: TextStyle(
                          color: _bmi > 25 ? Colors.amber : const Color(0xFF10B981),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // High-Strain NER Occupation Selector
            const Text(
              'Primary NER Occupation (Biomechanic Multiplier)',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF111C34),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF1E3258)),
              ),
              child: DropdownButton<String>(
                isExpanded: true,
                value: _occupation,
                dropdownColor: const Color(0xFF111C34),
                underline: const SizedBox(),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                items: OccupationalMultipliers.multipliers.keys.map((occ) {
                  final mult = OccupationalMultipliers.multipliers[occ]!;
                  return DropdownMenuItem(
                    value: occ,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(occ),
                        Text('${mult}x', style: const TextStyle(color: Color(0xFF06B6D4), fontWeight: FontWeight.bold)),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _occupation = v!),
              ),
            ),
            const SizedBox(height: 18),

            // Visual Anatomical Pain Picker (Tappable Grid)
            const Text(
              'Tappable Pain Location Picker (Zero-Typing)',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                'Right Knee',
                'Left Knee',
                'Right Hip',
                'Left Hip',
                'Lower Back / Lumbar',
                'Ankle Joint',
              ].map((loc) {
                final isSelected = _selectedPainLocations.contains(loc);
                return FilterChip(
                  label: Text(loc),
                  selected: isSelected,
                  selectedColor: const Color(0xFFEF4444).withOpacity(0.25),
                  checkmarkColor: const Color(0xFFEF4444),
                  backgroundColor: const Color(0xFF111C34),
                  labelStyle: TextStyle(
                    color: isSelected ? const Color(0xFFF87171) : const Color(0xFF94A3B8),
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedPainLocations.add(loc);
                      } else {
                        _selectedPainLocations.remove(loc);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // WOMAC Pain Scale (0 to 10 Visual Slider)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('WOMAC Pain Score:', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                Text(
                  '${_womacPain.round()} / 10',
                  style: TextStyle(
                    color: _womacPain > 6 ? const Color(0xFFEF4444) : Colors.amber,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            Slider(
              value: _womacPain,
              min: 0,
              max: 10,
              divisions: 10,
              activeColor: _womacPain > 6 ? const Color(0xFFEF4444) : Colors.amber,
              onChanged: (v) => setState(() => _womacPain = v),
            ),
            const SizedBox(height: 24),

            // Proceed to Walk Test Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.videocam),
                label: const Text(
                  'Proceed to 5-Meter Gait Walk Test',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                onPressed: _proceedToWalkTest,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _loadDemoProfile() {
    setState(() {
      _phoneOrIdController.text = '9862014492';
      _age = 52;
      _gender = 'female';
      _heightCm = 153.0;
      _weightKg = 59.0;
      _occupation = 'Tea Garden Worker / Plucker';
      _yearsInOccupation = 22;
      _terrain = 'Tea Garden Contours (Assam)';
      _dailyWalkingHours = 8.0;
      _womacPain = 7.0;
      _selectedPainLocations.clear();
      _selectedPainLocations.addAll(['Right Knee', 'Lower Back / Lumbar']);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Loaded Demo Profile: Tea Garden Plucker (52F, Assam)'),
        backgroundColor: Color(0xFF10B981),
      ),
    );
  }

  void _proceedToWalkTest() {
    final rawId = _phoneOrIdController.text.isEmpty ? 'DEMO-ASHA-001' : _phoneOrIdController.text;
    final patientHash = StrideCareDatabase.hashPatientIdentifier(rawId);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WalkTestCaptureScreen(
          patientIdHash: patientHash,
          age: _age,
          gender: _gender,
          heightCm: _heightCm,
          weightKg: _weightKg,
          bmi: _bmi,
          occupation: _occupation,
          yearsInOccupation: _yearsInOccupation,
          terrain: _terrain,
          dailyWalkingHours: _dailyWalkingHours,
          womacPain: _womacPain,
          painLocations: _selectedPainLocations.toList(),
        ),
      ),
    );
  }
}
