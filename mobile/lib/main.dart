import 'package:flutter/material.dart';
import 'core/database/stridecare_database.dart';
import 'core/sync/offline_sync_engine.dart';
import 'core/localization/vernacular_provider.dart';
import 'features/intake/patient_intake_screen.dart';
import 'features/demo/demo_mode_manager.dart';
import 'features/assessment/risk_result_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StrideCareApp());
}

class StrideCareApp extends StatelessWidget {
  const StrideCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StrideCare NER',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1120),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF10B981),
          secondary: Color(0xFF06B6D4),
          surface: Color(0xFF111C34),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF111C34),
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      home: const StrideCareHomeScreen(),
    );
  }
}

class StrideCareHomeScreen extends StatefulWidget {
  const StrideCareHomeScreen({super.key});

  @override
  State<StrideCareHomeScreen> createState() => _StrideCareHomeScreenState();
}

class _StrideCareHomeScreenState extends State<StrideCareHomeScreen> {
  final StrideCareDatabase _db = StrideCareDatabase.instance;
  final OfflineSyncEngine _syncEngine = OfflineSyncEngine();
  final VernacularProvider _vernacular = VernacularProvider();

  int _totalScreened = 0;
  int _unsyncedCount = 0;
  bool _isSyncing = false;
  String _syncMessage = 'Local encrypted SQLite database ready';

  @override
  void initState() {
    super.initState();
    _refreshCounts();
  }

  Future<void> _refreshCounts() async {
    final all = await _db.getAllScreenings();
    final unsynced = await _db.countUnsynced();
    setState(() {
      _totalScreened = all.length;
      _unsyncedCount = unsynced;
    });
  }

  Future<void> _triggerManualSync() async {
    setState(() {
      _isSyncing = true;
      _syncMessage = 'Checking connection & pushing batch records...';
    });

    final res = await _syncEngine.triggerBatchSync();

    await _refreshCounts();
    setState(() {
      _isSyncing = false;
      _syncMessage = res.message;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor: res.isSuccess ? const Color(0xFF10B981) : Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1120),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.directions_walk, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'StrideCare NER',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Knee OA Edge Tele-Triage',
                  style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Regional Language Picker
          PopupMenuButton<NerLanguage>(
            icon: const Icon(Icons.language, color: Color(0xFF06B6D4)),
            tooltip: 'Select Regional NER Language',
            onSelected: (lang) {
              setState(() => _vernacular.setLanguage(lang));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Switched to ${lang.name.toUpperCase()}')),
              );
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: NerLanguage.english, child: Text('English')),
              PopupMenuItem(value: NerLanguage.assamese, child: Text('অসমীয়া (Assamese)')),
              PopupMenuItem(value: NerLanguage.bengali, child: Text('বাংলা (Bengali)')),
              PopupMenuItem(value: NerLanguage.khasi, child: Text('Ka Ktien Khasi')),
              PopupMenuItem(value: NerLanguage.mizo, child: Text('Mizo ṭawng')),
              PopupMenuItem(value: NerLanguage.manipuri, child: Text('মৈতৈলোন্ (Manipuri)')),
              PopupMenuItem(value: NerLanguage.nagamese, child: Text('Nagamese')),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF111C34), Color(0xFF182848)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF1E3258)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'East Khasi Hills Camp #01',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFF10B981).withOpacity(0.4)),
                        ),
                        child: const Text('Offline Ready', style: TextStyle(color: Color(0xFF10B981), fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text('Device Screenings', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                          Text('$_totalScreened', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22, fontFamily: 'monospace')),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('Pending Sync', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                          Text('$_unsyncedCount', style: TextStyle(color: _unsyncedCount > 0 ? Colors.amber : const Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 22, fontFamily: 'monospace')),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('Floor Calib', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                          const Text('ArUco 4x4', style: TextStyle(color: Color(0xFF06B6D4), fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Start New Walk Test Button (Oversized for frontline workers)
            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.person_add_alt_1, size: 24),
                label: const Text(
                  'New Patient Screening Intake',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PatientIntakeScreen()),
                  );
                  _refreshCounts();
                },
              ),
            ),
            const SizedBox(height: 14),

            // Instant Hackathon Demo Mode
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF182848),
                  foregroundColor: const Color(0xFFFBBF24),
                  side: const BorderSide(color: Color(0xFFF59E0B)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.bolt, color: Colors.amber),
                label: const Text(
                  'Launch Hackathon Demo Mode',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                onPressed: _showDemoCasesDialog,
              ),
            ),
            const SizedBox(height: 20),

            // Offline Sync Controls
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF111C34),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    _isSyncing ? Icons.sync : Icons.cloud_done,
                    color: const Color(0xFF10B981),
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Cloud Tele-Triage Sync Engine', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                        Text(_syncMessage, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: _isSyncing
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF10B981)))
                        : const Icon(Icons.refresh, color: Color(0xFF10B981)),
                    onPressed: _isSyncing ? null : _triggerManualSync,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDemoCasesDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF111C34),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Pre-Recorded Field Case (Hackathon Demo)',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 12),
              ...DemoModeManager.sampleCases.map((demoCase) {
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF182848),
                    child: Icon(Icons.person, color: Color(0xFF06B6D4)),
                  ),
                  title: Text(
                    '${demoCase.patientName} (${demoCase.age} yrs)',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${demoCase.occupation} · WOMAC ${demoCase.womacPain.round()}/10',
                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white54),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RiskResultScreen(
                          patientIdHash: StrideCareDatabase.hashPatientIdentifier(demoCase.rawId),
                          age: demoCase.age,
                          gender: demoCase.gender,
                          heightCm: demoCase.heightCm,
                          weightKg: demoCase.weightKg,
                          bmi: demoCase.bmi,
                          occupation: demoCase.occupation,
                          yearsInOccupation: demoCase.yearsInOccupation,
                          terrain: demoCase.terrain,
                          dailyWalkingHours: demoCase.dailyWalkingHours,
                          womacPain: demoCase.womacPain,
                          painLocations: demoCase.painLocations,
                          kinematics: demoCase.kinematics,
                        ),
                      ),
                    ).then((_) => _refreshCounts());
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
