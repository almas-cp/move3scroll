import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PosePainter extends CustomPainter {
  final Pose? pose;
  final Size imageSize;
  final InputImageRotation rotation;

  PosePainter({
    required this.pose,
    required this.imageSize,
    required this.rotation,
  });

  // Minimum confidence threshold (0.0 to 1.0)
  static const double minConfidence = 0.5;

  @override
  void paint(Canvas canvas, Size size) {
    if (pose == null) return;

    final landmarks = pose!.landmarks;

    // Paint for joints (balls)
    final jointPaint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.fill;

    // Paint for bones (sticks)
    final bonePaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke;

    // Paint for key joints (larger balls)
    final keyJointPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    // Draw connections (bones/sticks)
    _drawLine(canvas, size, landmarks, PoseLandmarkType.leftShoulder,
        PoseLandmarkType.rightShoulder, bonePaint);
    _drawLine(canvas, size, landmarks, PoseLandmarkType.leftShoulder,
        PoseLandmarkType.leftElbow, bonePaint);
    _drawLine(canvas, size, landmarks, PoseLandmarkType.leftElbow,
        PoseLandmarkType.leftWrist, bonePaint);
    _drawLine(canvas, size, landmarks, PoseLandmarkType.rightShoulder,
        PoseLandmarkType.rightElbow, bonePaint);
    _drawLine(canvas, size, landmarks, PoseLandmarkType.rightElbow,
        PoseLandmarkType.rightWrist, bonePaint);
    _drawLine(canvas, size, landmarks, PoseLandmarkType.leftShoulder,
        PoseLandmarkType.leftHip, bonePaint);
    _drawLine(canvas, size, landmarks, PoseLandmarkType.rightShoulder,
        PoseLandmarkType.rightHip, bonePaint);
    _drawLine(canvas, size, landmarks, PoseLandmarkType.leftHip,
        PoseLandmarkType.rightHip, bonePaint);
    _drawLine(canvas, size, landmarks, PoseLandmarkType.leftHip,
        PoseLandmarkType.leftKnee, bonePaint);
    _drawLine(canvas, size, landmarks, PoseLandmarkType.leftKnee,
        PoseLandmarkType.leftAnkle, bonePaint);
    _drawLine(canvas, size, landmarks, PoseLandmarkType.rightHip,
        PoseLandmarkType.rightKnee, bonePaint);
    _drawLine(canvas, size, landmarks, PoseLandmarkType.rightKnee,
        PoseLandmarkType.rightAnkle, bonePaint);

    // Head connections
    _drawLine(canvas, size, landmarks, PoseLandmarkType.nose,
        PoseLandmarkType.leftEye, bonePaint);
    _drawLine(canvas, size, landmarks, PoseLandmarkType.nose,
        PoseLandmarkType.rightEye, bonePaint);
    _drawLine(canvas, size, landmarks, PoseLandmarkType.leftEye,
        PoseLandmarkType.leftEar, bonePaint);
    _drawLine(canvas, size, landmarks, PoseLandmarkType.rightEye,
        PoseLandmarkType.rightEar, bonePaint);

    // Draw all joints (balls) - only confident ones
    landmarks.forEach((type, landmark) {
      // Only draw if landmark is confident and visible
      if (!_isLandmarkValid(landmark)) return;

      final point = _translatePoint(
        Offset(landmark.x, landmark.y),
        size,
      );

      // Key joints (shoulders, hips, nose) are larger and red
      final isKeyJoint = [
        PoseLandmarkType.nose,
        PoseLandmarkType.leftShoulder,
        PoseLandmarkType.rightShoulder,
        PoseLandmarkType.leftHip,
        PoseLandmarkType.rightHip,
      ].contains(type);

      if (isKeyJoint) {
        canvas.drawCircle(point, 8.0, keyJointPaint);
      } else {
        canvas.drawCircle(point, 5.0, jointPaint);
      }
    });
  }

  void _drawLine(
    Canvas canvas,
    Size size,
    Map<PoseLandmarkType, PoseLandmark> landmarks,
    PoseLandmarkType from,
    PoseLandmarkType to,
    Paint paint,
  ) {
    final fromLandmark = landmarks[from];
    final toLandmark = landmarks[to];

    if (fromLandmark == null || toLandmark == null) return;

    // Only draw if both landmarks are confident and visible
    if (!_isLandmarkValid(fromLandmark) || !_isLandmarkValid(toLandmark)) {
      return;
    }

    final fromPoint = _translatePoint(
      Offset(fromLandmark.x, fromLandmark.y),
      size,
    );
    final toPoint = _translatePoint(
      Offset(toLandmark.x, toLandmark.y),
      size,
    );

    canvas.drawLine(fromPoint, toPoint, paint);
  }

  bool _isLandmarkValid(PoseLandmark landmark) {
    // Check if landmark has good confidence and is likely visible
    return landmark.likelihood >= minConfidence;
  }

  Offset _translatePoint(Offset point, Size size) {
    // Scale the point from image size to canvas size
    final double scaleX = size.width / imageSize.width;
    final double scaleY = size.height / imageSize.height;

    // For front camera, mirror horizontally
    return Offset(
      size.width - (point.dx * scaleX),
      point.dy * scaleY,
    );
  }

  @override
  bool shouldRepaint(covariant PosePainter oldDelegate) {
    return oldDelegate.pose != pose;
  }
}
