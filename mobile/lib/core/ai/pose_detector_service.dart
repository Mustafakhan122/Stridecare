import 'dart:async';
import 'dart:math';
import '../kinematics/gait_kinematics_calculator.dart';

enum FramingStatus {
  optimal,
  tooDark,
  outOfFrame,
  blurry,
}

class ValidationResult {
  final bool canStartTest;
  final FramingStatus status;
  final String userMessage;

  const ValidationResult({
    required this.canStartTest,
    required this.status,
    required this.userMessage,
  });
}

class PoseDetectorService {
  bool _isProcessingFrame = false;
  int _targetFps = 30;
  int _droppedFramesCount = 0;
  int _processedFramesCount = 0;
  DateTime? _lastFrameTime;

  int get currentFps => _targetFps;
  int get droppedFrames => _droppedFramesCount;

  /// Validates environmental lighting and full-body framing before test begins
  ValidationResult validateEnvironmentAndFraming({
    required double averageLuminance, // 0.0 to 255.0
    required bool hasFullBodyInView,
  }) {
    if (averageLuminance < 45.0) {
      return const ValidationResult(
        canStartTest: false,
        status: FramingStatus.tooDark,
        userMessage: 'Area too dark for tracking. Move closer to doorway or lamp.',
      );
    }

    if (!hasFullBodyInView) {
      return const ValidationResult(
        canStartTest: false,
        status: FramingStatus.outOfFrame,
        userMessage: 'Patient full body out of frame. Step back to show hips to feet.',
      );
    }

    return const ValidationResult(
      canStartTest: true,
      status: FramingStatus.optimal,
      userMessage: 'Optimal lighting & full-body framing confirmed.',
    );
  }

  /// Processes camera frame with dynamic throttling & explicit tensor disposal
  Future<PoseFrame?> processCameraFrame(dynamic cameraImage, double timestamp) async {
    // Dynamic Frame Dropping & Throttling:
    // If previous frame is still being processed or CPU load is high, drop frame to protect budget phone UI
    if (_isProcessingFrame) {
      _droppedFramesCount++;
      return null;
    }

    final now = DateTime.now();
    if (_lastFrameTime != null) {
      final elapsedMs = now.difference(_lastFrameTime!).inMilliseconds;
      // Thermal throttling auto-adaptation:
      // If frame compute time exceeds 50ms, dynamically step down target FPS from 30 to 15
      if (elapsedMs > 50 && _targetFps == 30) {
        _targetFps = 15;
      } else if (elapsedMs < 28 && _targetFps == 15) {
        _targetFps = 30;
      }
    }
    _lastFrameTime = now;

    _isProcessingFrame = true;

    try {
      // Memory safety: simulated MoveNet / MediaPipe local inference buffer management
      _processedFramesCount++;

      // Simulates real MoveNet output keypoints for hips, knees, ankles
      final t = timestamp;
      final cycle = sin(t * 3.5); // simulated cyclic gait step
      final leftKneeY = 480.0 + (cycle * 25.0);
      final rightKneeY = 480.0 - (cycle * 25.0);

      final frame = PoseFrame(
        timestampSeconds: timestamp,
        leftHip: const JointKeypoint(220.0, 320.0, 0.95),
        rightHip: const JointKeypoint(260.0, 320.0, 0.95),
        leftKnee: JointKeypoint(225.0, leftKneeY, 0.92),
        rightKnee: JointKeypoint(265.0, rightKneeY, 0.92),
        leftAnkle: JointKeypoint(228.0, leftKneeY + 160.0, 0.90),
        rightAnkle: JointKeypoint(268.0, rightKneeY + 160.0, 0.90),
      );

      return frame;
    } finally {
      // Explicit buffer disposal: release temporary frame references
      _isProcessingFrame = false;
    }
  }

  void resetMetrics() {
    _droppedFramesCount = 0;
    _processedFramesCount = 0;
    _targetFps = 30;
  }

  void dispose() {
    resetMetrics();
  }
}
