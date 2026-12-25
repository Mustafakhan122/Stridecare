import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../database/stridecare_database.dart';

class SyncResult {
  final int syncedCount;
  final int failedCount;
  final bool isSuccess;
  final String message;

  const SyncResult({
    required this.syncedCount,
    required this.failedCount,
    required this.isSuccess,
    required this.message,
  });
}

class OfflineSyncEngine {
  final StrideCareDatabase _db;
  final String apiEndpoint;
  bool _isSyncing = false;

  OfflineSyncEngine({
    StrideCareDatabase? db,
    this.apiEndpoint = 'http://10.0.2.2:8000/api/sync/batch', // Android emulator default gateway
  }) : _db = db ?? StrideCareDatabase.instance;

  bool get isSyncing => _isSyncing;

  /// Checks for unsynced local records and pushes to central cloud tele-triage endpoint
  Future<SyncResult> triggerBatchSync() async {
    if (_isSyncing) {
      return const SyncResult(
        syncedCount: 0,
        failedCount: 0,
        isSuccess: false,
        message: 'Sync process already active',
      );
    }

    _isSyncing = true;

    try {
      final unsynced = await _db.getUnsyncedScreenings();
      if (unsynced.isEmpty) {
        _isSyncing = false;
        return const SyncResult(
          syncedCount: 0,
          failedCount: 0,
          isSuccess: true,
          message: 'All records are up-to-date',
        );
      }

      final payload = {
        'device_id': 'NER-ASHA-TAB-01',
        'records': unsynced.map((r) => {
          'id': r.id,
          'patient_id_hash': r.patientIdHash,
          'camp_id': r.campId,
          'asha_worker_id': r.ashaWorkerId,
          'age': r.age,
          'gender': r.gender,
          'height_cm': r.heightCm,
          'weight_kg': r.weightKg,
          'bmi': r.bmi,
          'primary_occupation': r.primaryOccupation,
          'years_in_occupation': r.yearsInOccupation,
          'terrain_exposure': r.terrainExposure,
          'daily_walking_hours': r.dailyWalkingHours,
          'womac_pain_score': r.womacPainScore,
          'womac_total_score': r.womacTotalScore,
          'pain_location_tags': r.painLocations,
          'screening_timestamp': r.screeningTimestamp,
          'kinematics': r.kinematicsData,
          'risk': r.riskData,
          'nutrition': r.nutritionData,
        }).toList(),
      };

      try {
        final response = await http
            .post(
              Uri.parse(apiEndpoint),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(payload),
            )
            .timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          final resJson = jsonDecode(response.body);
          final syncedIds = List<String>.from(resJson['synced_ids'] ?? []);

          for (final id in syncedIds) {
            await _db.markAsSynced(id);
          }

          return SyncResult(
            syncedCount: syncedIds.length,
            failedCount: unsynced.length - syncedIds.length,
            isSuccess: true,
            message: 'Successfully synchronized ${syncedIds.length} records with server',
          );
        } else {
          return SyncResult(
            syncedCount: 0,
            failedCount: unsynced.length,
            isSuccess: false,
            message: 'Server error: HTTP ${response.statusCode}',
          );
        }
      } catch (networkError) {
        // Offline resilience: connection timeout or zero internet in rural hills
        return SyncResult(
          syncedCount: 0,
          failedCount: unsynced.length,
          isSuccess: false,
          message: 'Device offline. All records preserved safely in local SQLite storage.',
        );
      }
    } finally {
      _isSyncing = false;
    }
  }
}
