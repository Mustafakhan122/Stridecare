import 'dart:math';

class Point2D {
  final double x;
  final double y;
  const Point2D(this.x, this.y);

  double distanceTo(Point2D other) {
    final dx = x - other.x;
    final dy = y - other.y;
    return sqrt(dx * dx + dy * dy);
  }
}

class ArUcoCalibrationResult {
  final int markerId;
  final double pixelToMeterScale;
  final double markerPerimeterPx;
  final double confidence;
  final bool isValid;
  final String statusMessage;

  const ArUcoCalibrationResult({
    required this.markerId,
    required this.pixelToMeterScale,
    required this.markerPerimeterPx,
    required this.confidence,
    required this.isValid,
    required this.statusMessage,
  });
}

class ArUcoCalibrator {
  // Standard physical ArUco floor marker side length (15 cm = 0.15 m)
  static const double standardMarkerSideMeters = 0.15;

  /// Calculates real-world scale (meters per pixel) from 4 detected corner points.
  /// Corners must be ordered: [top-left, top-right, bottom-right, bottom-left]
  static ArUcoCalibrationResult calibrateFromCorners({
    required int markerId,
    required List<Point2D> corners,
    double physicalSideMeters = standardMarkerSideMeters,
    double cameraPitchDegrees = 20.0,
  }) {
    if (corners.length != 4) {
      return const ArUcoCalibrationResult(
        markerId: -1,
        pixelToMeterScale: 0.002, // default fallback: 0.2 cm/px
        markerPerimeterPx: 0.0,
        confidence: 0.0,
        isValid: false,
        statusMessage: 'Invalid corner count: 4 required',
      );
    }

    // Calculate edge lengths in pixel space
    final side0 = corners[0].distanceTo(corners[1]); // top
    final side1 = corners[1].distanceTo(corners[2]); // right
    final side2 = corners[2].distanceTo(corners[3]); // bottom
    final side3 = corners[3].distanceTo(corners[0]); // left

    final perimeterPx = side0 + side1 + side2 + side3;
    final avgSidePx = perimeterPx / 4.0;

    if (avgSidePx < 20.0) {
      return const ArUcoCalibrationResult(
        markerId: -1,
        pixelToMeterScale: 0.002,
        markerPerimeterPx: 0.0,
        confidence: 0.0,
        isValid: false,
        statusMessage: 'ArUco marker too small or too far in camera viewfinder',
      );
    }

    // Perspective pitch angle correction: cos(theta) factor for floor foreshortening
    final pitchRad = (cameraPitchDegrees * pi) / 180.0;
    final pitchCorrection = 1.0 / cos(pitchRad);

    // Meters per pixel along walking corridor
    final rawMetersPerPx = physicalSideMeters / avgSidePx;
    final correctedMetersPerPx = rawMetersPerPx * pitchCorrection;

    // Confidence metric based on marker square aspect ratio consistency
    final aspectRatio = side0 / max(1.0, side1);
    final ratioConfidence = max(0.0, 1.0 - (aspectRatio - 1.0).abs());

    return ArUcoCalibrationResult(
      markerId: markerId,
      pixelToMeterScale: correctedMetersPerPx,
      markerPerimeterPx: perimeterPx,
      confidence: (0.7 + (ratioConfidence * 0.3)).clamp(0.0, 1.0),
      isValid: true,
      statusMessage: 'ArUco calibrated: ${(correctedMetersPerPx * 100).toFixed(2)} cm/px',
    );
  }
}

extension DoubleExtension on double {
  String toFixed(int fractionDigits) => toStringAsFixed(fractionDigits);
}
