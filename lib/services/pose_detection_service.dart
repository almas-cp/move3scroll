import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart' hide Size;
import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PoseDetectionService {
  final PoseDetector _poseDetector = PoseDetector(
    options: PoseDetectorOptions(
      mode: PoseDetectionMode.stream,
      model: PoseDetectionModel.accurate,
    ),
  );

  bool _isProcessing = false;

  // Process camera image for pose detection
  Future<Pose?> detectPose(CameraImage image, InputImageRotation rotation) async {
    if (_isProcessing) return null;
    _isProcessing = true;

    try {
      final inputImage = _inputImageFromCameraImage(image, rotation);
      if (inputImage == null) {
        _isProcessing = false;
        return null;
      }

      final poses = await _poseDetector.processImage(inputImage);
      _isProcessing = false;

      if (poses.isNotEmpty) {
        return poses.first;
      }
      return null;
    } catch (e) {
      print('Error detecting pose: $e');
      _isProcessing = false;
      return null;
    }
  }

  // Convert CameraImage to InputImage
  InputImage? _inputImageFromCameraImage(
    CameraImage image,
    InputImageRotation rotation,
  ) {
    try {
      final BytesBuilder allBytes = BytesBuilder();
      for (final Plane plane in image.planes) {
        allBytes.add(plane.bytes);
      }
      final bytes = allBytes.toBytes();

      final inputImageData = InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: InputImageFormat.nv21,
        bytesPerRow: image.planes[0].bytesPerRow,
      );

      return InputImage.fromBytes(
        bytes: bytes,
        metadata: inputImageData,
      );
    } catch (e) {
      print('Error converting camera image: $e');
      return null;
    }
  }

  // Get shoulder drop percentage (for shoulder drop exercise)
  double getShoulderDropPercentage(Pose pose, Size imageSize) {
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];

    if (leftShoulder == null || rightShoulder == null) return 0.0;

    // Calculate average shoulder Y position
    final avgShoulderY = (leftShoulder.y + rightShoulder.y) / 2;

    // Normalize to percentage of image height (0-100)
    return (avgShoulderY / imageSize.height) * 100;
  }

  // Get head nod percentage (for head nod exercise)
  double getHeadNodPercentage(Pose pose, Size imageSize) {
    final nose = pose.landmarks[PoseLandmarkType.nose];

    if (nose == null) return 0.0;

    // Normalize nose Y position to percentage of image height
    return (nose.y / imageSize.height) * 100;
  }

  // Check if pose is valid (all key landmarks detected)
  bool isPoseValid(Pose pose) {
    final keyLandmarks = [
      PoseLandmarkType.nose,
      PoseLandmarkType.leftShoulder,
      PoseLandmarkType.rightShoulder,
      PoseLandmarkType.leftElbow,
      PoseLandmarkType.rightElbow,
    ];

    for (final landmarkType in keyLandmarks) {
      if (pose.landmarks[landmarkType] == null) {
        return false;
      }
    }
    return true;
  }

  // Get all pose landmarks for visualization
  Map<PoseLandmarkType, PoseLandmark> getLandmarks(Pose pose) {
    return pose.landmarks;
  }

  // Dispose resources
  void dispose() {
    _poseDetector.close();
  }
}
