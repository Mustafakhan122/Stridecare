import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/aruco/aruco_calibrator.dart';
import '../../core/ai/pose_detector_service.dart';
import '../../core/kinematics/gait_kinematics_calculator.dart';
import '../assessment/risk_result_screen.dart';

class WalkTestCaptureScreen extends StatefulWidget {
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

  const WalkTestCaptureScreen({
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
  });

  @override
  State<WalkTestCaptureScreen> createState() => _WalkTestCaptureScreenState();
}

class _WalkTestCaptureScreenState extends State<WalkTestCaptureScreen> {
  final PoseDetectorService _poseService = PoseDetectorService();
  bool _isArUcoDetected = true;
  double _arucoScaleMetersPerPx = 0.0021; // ~0.21 cm / pixel
  bool _isRecording = false;
  double _testProgress = 0.0;
  Timer? _recordingTimer;
  final List<PoseFrame> _capturedFrames = [];
  int _currentFps = 30;
  ValidationResult _validation = const ValidationResult(
    canStartTest: true,
    status: FramingStatus.optimal,
    userMessage: 'Optimal lighting & full-body framing confirmed.',
  );

  @override
  void initState() {
    super.initState();
    // Simulate ArUco calibration corner detection
    _performArUcoCalibration();
  }

  void _performArUcoCalibration() {
    final result = ArUcoCalibrator.calibrateFromCorners(
      markerId: 4,
      corners: const [
        Point2D(140, 520),
        Point2D(220, 520),
        Point2D(220, 600),
        Point2D(140, 600),
      ],
      physicalSideMeters: 0.15,
      cameraPitchDegrees: 22.0,
    );

    setState(() {
      _isArUcoDetected = result.isValid;
      _arucoScaleMetersPerPx = result.pixelToMeterScale;
    });
  }

  void _startWalkTest() {
    if (!_validation.canStartTest) return;

    setState(() {
      _isRecording = true;
      _testProgress = 0.0;
      _capturedFrames.clear();
      _poseService.resetMetrics();
    });

    const stepDurationMs = 100;
    const totalSteps = 60; // 6 seconds recording for 5m walk
    int currentStep = 0;

    _recordingTimer = Timer.periodic(const Duration(milliseconds: stepDurationMs), (timer) {
      currentStep++;
      final timestamp = currentStep * 0.1;

      // Simulate MoveNet frame extraction
      final t = timestamp;
      final cycle = sin(t * 3.5);
      final leftKneeY = 480.0 + (cycle * 22.0);
      final rightKneeY = 480.0 - (cycle * 22.0);

      _capturedFrames.add(
        PoseFrame(
          timestampSeconds: timestamp,
          leftHip: const JointKeypoint(220.0, 320.0, 0.95),
          rightHip: const JointKeypoint(260.0, 320.0, 0.95),
          leftKnee: JointKeypoint(225.0, leftKneeY, 0.92),
          rightKnee: JointKeypoint(265.0, rightKneeY, 0.92),
          leftAnkle: JointKeypoint(228.0, leftKneeY + 155.0, 0.90),
          rightAnkle: JointKeypoint(268.0, rightKneeY + 155.0, 0.90),
        ),
      );

      setState(() {
        _testProgress = currentStep / totalSteps;
        _currentFps = _poseService.currentFps;
      });

      if (currentStep >= totalSteps) {
        timer.cancel();
        _finishWalkTest();
      }
    });
  }

  void _finishWalkTest() {
    setState(() => _isRecording = false);

    // Compute spatiotemporal & angular kinematics
    final kinematics = GaitKinematicsCalculator.processGaitCycle(
      frames: _capturedFrames,
      pixelToMeterScale: _arucoScaleMetersPerPx,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => RiskResultScreen(
          patientIdHash: widget.patientIdHash,
          age: widget.age,
          gender: widget.gender,
          heightCm: widget.heightCm,
          weightKg: widget.weightKg,
          bmi: widget.bmi,
          occupation: widget.occupation,
          yearsInOccupation: widget.yearsInOccupation,
          terrain: widget.terrain,
          dailyWalkingHours: widget.dailyWalkingHours,
          womacPain: widget.womacPain,
          painLocations: widget.painLocations,
          kinematics: kinematics,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _poseService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF111C34),
        title: Text(
          '5-Meter Walk Test · ${widget.patientIdHash}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: _currentFps == 30 ? const Color(0xFF10B981) : Colors.amber,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '$_currentFps FPS',
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Viewfinder background (simulated camera stream)
          Center(
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: const Color(0xFF070D18),
              child: CustomPaint(
                painter: ViewfinderOverlayPainter(
                  isRecording: _isRecording,
                  arucoScale: _arucoScaleMetersPerPx,
                ),
              ),
            ),
          ),

          // Top Info Banner: ArUco Status & Framing
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Column(
              children: [
                // ArUco indicator
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111C34).withOpacity(0.9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF06B6D4)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.qr_code, color: Color(0xFF06B6D4), size: 18),
                          const SizedBox(width: 8),
                          Text(
                            _isArUcoDetected ? 'Floor ArUco #4 Calibrated' : 'Searching for ArUco Marker...',
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      Text(
                        '${(_arucoScaleMetersPerPx * 100).toStringAsFixed(2)} cm/px',
                        style: const TextStyle(color: Color(0xFF06B6D4), fontFamily: 'monospace', fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Lighting & Framing warning if invalid
                if (!_validation.canStartTest)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning, color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _validation.userMessage,
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Bottom Controls & Recording Progress
          Positioned(
            bottom: 24,
            left: 20,
            right: 20,
            child: Column(
              children: [
                if (_isRecording) ...[
                  LinearProgressIndicator(
                    value: _testProgress,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF10B981)),
                    minHeight: 8,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Walk Test Active: Tracking Lower-Limb Angular Kinematics...',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                ],
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isRecording ? Colors.red : const Color(0xFF10B981),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: _isRecording ? _finishWalkTest : _startWalkTest,
                    child: Text(
                      _isRecording ? 'Stop Walk Test Early' : 'Start 5-Meter Walk Test',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ViewfinderOverlayPainter extends CustomPainter {
  final bool isRecording;
  final double arucoScale;

  ViewfinderOverlayPainter({required this.isRecording, required this.arucoScale});

  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = const Color(0xFF06B6D4).withOpacity(0.4)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final paintSkeleton = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final paintJoint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Draw central walk lane bounds
    final centerX = size.width / 2;
    canvas.drawLine(Offset(centerX - 100, 100), Offset(centerX - 120, size.height - 100), paintLine);
    canvas.drawLine(Offset(centerX + 100, 100), Offset(centerX + 120, size.height - 100), paintLine);

    // Draw ArUco target box on floor
    final paintAruco = Paint()
      ..color = const Color(0xFF06B6D4)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawRect(Rect.fromLTWH(centerX - 40, size.height - 180, 80, 80), paintAruco);

    // Draw representative live skeleton
    final hipL = Offset(centerX - 25, size.height * 0.45);
    final hipR = Offset(centerX + 25, size.height * 0.45);
    final kneeL = Offset(centerX - 30, size.height * 0.62);
    final kneeR = Offset(centerX + 30, size.height * 0.60);
    final ankleL = Offset(centerX - 28, size.height * 0.78);
    final ankleR = Offset(centerX + 32, size.height * 0.80);

    // Skeleton bones
    canvas.drawLine(hipL, hipR, paintSkeleton);
    canvas.drawLine(hipL, kneeL, paintSkeleton);
    canvas.drawLine(hipR, kneeR, paintSkeleton);
    canvas.drawLine(kneeL, ankleL, paintSkeleton);
    canvas.drawLine(kneeR, ankleR, paintSkeleton);

    // Joint dots
    for (final p in [hipL, hipR, kneeL, kneeR, ankleL, ankleR]) {
      canvas.drawCircle(p, 5.0, paintJoint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
