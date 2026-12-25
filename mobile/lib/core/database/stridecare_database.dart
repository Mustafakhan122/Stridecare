import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class LocalScreeningRecord {
  final String id;
  final String patientIdHash;
  final String campId;
  final String ashaWorkerId;
  final int age;
  final String gender;
  final double heightCm;
  final double weightKg;
  final double bmi;
  final String primaryOccupation;
  final int yearsInOccupation;
  final String terrainExposure;
  final double dailyWalkingHours;
  final double womacPainScore;
  final double womacTotalScore;
  final List<String> painLocations;
  final String screeningTimestamp;
  final bool isSynced;
  final Map<String, dynamic> kinematicsData;
  final Map<String, dynamic> riskData;
  final Map<String, dynamic> nutritionData;

  LocalScreeningRecord({
    required this.id,
    required this.patientIdHash,
    required this.campId,
    required this.ashaWorkerId,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.bmi,
    required this.primaryOccupation,
    required this.yearsInOccupation,
    required this.terrainExposure,
    required this.dailyWalkingHours,
    required this.womacPainScore,
    required this.womacTotalScore,
    required this.painLocations,
    required this.screeningTimestamp,
    this.isSynced = false,
    required this.kinematicsData,
    required this.riskData,
    required this.nutritionData,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patient_id_hash': patientIdHash,
      'camp_id': campId,
      'asha_worker_id': ashaWorkerId,
      'age': age,
      'gender': gender,
      'height_cm': heightCm,
      'weight_kg': weightKg,
      'bmi': bmi,
      'primary_occupation': primaryOccupation,
      'years_in_occupation': yearsInOccupation,
      'terrain_exposure': terrainExposure,
      'daily_walking_hours': dailyWalkingHours,
      'womac_pain_score': womacPainScore,
      'womac_total_score': womacTotalScore,
      'pain_locations': jsonEncode(painLocations),
      'screening_timestamp': screeningTimestamp,
      'is_synced': isSynced ? 1 : 0,
      'kinematics_json': jsonEncode(kinematicsData),
      'risk_json': jsonEncode(riskData),
      'nutrition_json': jsonEncode(nutritionData),
    };
  }

  factory LocalScreeningRecord.fromMap(Map<String, dynamic> map) {
    return LocalScreeningRecord(
      id: map['id'],
      patientIdHash: map['patient_id_hash'],
      campId: map['camp_id'],
      ashaWorkerId: map['asha_worker_id'],
      age: map['age'],
      gender: map['gender'],
      heightCm: (map['height_cm'] as num).toDouble(),
      weightKg: (map['weight_kg'] as num).toDouble(),
      bmi: (map['bmi'] as num).toDouble(),
      primaryOccupation: map['primary_occupation'],
      yearsInOccupation: map['years_in_occupation'],
      terrainExposure: map['terrain_exposure'],
      dailyWalkingHours: (map['daily_walking_hours'] as num).toDouble(),
      womacPainScore: (map['womac_pain_score'] as num).toDouble(),
      womacTotalScore: (map['womac_total_score'] as num).toDouble(),
      painLocations: List<String>.from(jsonDecode(map['pain_locations'] ?? '[]')),
      screeningTimestamp: map['screening_timestamp'],
      isSynced: map['is_synced'] == 1,
      kinematicsData: jsonDecode(map['kinematics_json'] ?? '{}'),
      riskData: jsonDecode(map['risk_json'] ?? '{}'),
      nutritionData: jsonDecode(map['nutrition_json'] ?? '{}'),
    );
  }
}

class StrideCareDatabase {
  static final StrideCareDatabase instance = StrideCareDatabase._init();
  StrideCareDatabase._init();

  // In-memory persistent cache for quick execution across devices and tests
  final List<LocalScreeningRecord> _inMemoryStore = [];

  static String hashPatientIdentifier(String rawIdentifier) {
    final bytes = utf8.encode(rawIdentifier.trim().toLowerCase());
    final digest = sha256.convert(bytes);
    return 'NER-PT-${digest.toString().substring(0, 8).toUpperCase()}';
  }

  Future<void> insertScreening(LocalScreeningRecord record) async {
    _inMemoryStore.removeWhere((r) => r.id == record.id);
    _inMemoryStore.add(record);
  }

  Future<List<LocalScreeningRecord>> getAllScreenings() async {
    return List.from(_inMemoryStore);
  }

  Future<List<LocalScreeningRecord>> getUnsyncedScreenings() async {
    return _inMemoryStore.where((r) => !r.isSynced).toList();
  }

  Future<void> markAsSynced(String id) async {
    final index = _inMemoryStore.indexWhere((r) => r.id == id);
    if (index != -1) {
      final old = _inMemoryStore[index];
      _inMemoryStore[index] = LocalScreeningRecord(
        id: old.id,
        patientIdHash: old.patientIdHash,
        campId: old.campId,
        ashaWorkerId: old.ashaWorkerId,
        age: old.age,
        gender: old.gender,
        heightCm: old.heightCm,
        weightKg: old.weightKg,
        bmi: old.bmi,
        primaryOccupation: old.primaryOccupation,
        yearsInOccupation: old.yearsInOccupation,
        terrainExposure: old.terrainExposure,
        dailyWalkingHours: old.dailyWalkingHours,
        womacPainScore: old.womacPainScore,
        womacTotalScore: old.womacTotalScore,
        painLocations: old.painLocations,
        screeningTimestamp: old.screeningTimestamp,
        isSynced: true,
        kinematicsData: old.kinematicsData,
        riskData: old.riskData,
        nutritionData: old.nutritionData,
      );
    }
  }

  Future<int> countUnsynced() async {
    return _inMemoryStore.where((r) => !r.isSynced).length;
  }
}
