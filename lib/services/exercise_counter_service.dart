import 'dart:ui';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

enum ExerciseType {
  shoulderDrops,
  headNods,
}

enum RepState {
  neutral,
  down,
  up,
}

class ExerciseCounterService {
  ExerciseType exerciseType;
  int targetReps;
  int currentReps = 0;
  RepState _currentState = RepState.neutral;
  
  // Thresholds for movement detection (percentage of image height)
  double _baselinePosition = 0.0;
  bool _hasBaseline = false;
  
  // Movement thresholds (percentage change from baseline)
  static const double movementThreshold = 8.0; // 8% of image height
  static const double returnThreshold = 4.0;   // 4% to return to neutral
  
  // Smoothing - require consistent readings
  int _downCounter = 0;
  int _upCounter = 0;
  static const int requiredConsistentFrames = 3;
  
  // Debug logging
  int _frameCounter = 0;
  static const int logEveryNFrames = 10; // Log every 10th frame

  ExerciseCounterService({
    required this.exerciseType,
    required this.targetReps,
  });

  // Process pose and update rep count
  bool processPose(Pose pose, Size imageSize) {
    double currentPosition;

    if (exerciseType == ExerciseType.shoulderDrops) {
      currentPosition = _getShoulderPosition(pose, imageSize);
    } else {
      currentPosition = _getHeadPosition(pose, imageSize);
    }

    // Invalid position
    if (currentPosition < 0) {
      return false;
    }

    // Set baseline on first valid reading
    if (!_hasBaseline) {
      _baselinePosition = currentPosition;
      _hasBaseline = true;
      print('🎯 [${getExerciseName()}] Baseline set: $currentPosition%');
      return false;
    }

    // For shoulder drops: use signed difference (positive = moved down)
    // For head nods: use absolute difference (any direction from center)
    double difference;
    if (exerciseType == ExerciseType.shoulderDrops) {
      difference = currentPosition - _baselinePosition;
      _frameCounter++;
      if (_frameCounter % logEveryNFrames == 0) {
        print('💪 [Shoulder] Current: ${currentPosition.toStringAsFixed(1)}%, Baseline: ${_baselinePosition.toStringAsFixed(1)}%, Diff: ${difference.toStringAsFixed(1)}%, State: $_currentState');
      }
    } else {
      difference = (currentPosition - _baselinePosition).abs();
      _frameCounter++;
      if (_frameCounter % logEveryNFrames == 0) {
        print('👤 [Head] Current: ${currentPosition.toStringAsFixed(1)}%, Baseline: ${_baselinePosition.toStringAsFixed(1)}%, Diff: ${difference.toStringAsFixed(1)}%, State: $_currentState');
      }
    }

    // State machine for rep counting
    switch (_currentState) {
      case RepState.neutral:
        // Check if moved away from baseline
        if (difference > movementThreshold) {
          _downCounter++;
          if (_downCounter >= requiredConsistentFrames) {
            print('⬇️ [${getExerciseName()}] State: NEUTRAL → DOWN (moved ${difference.toStringAsFixed(1)}%)');
            _currentState = RepState.down;
            _downCounter = 0;
            _upCounter = 0;
          }
        } else {
          _downCounter = 0;
        }
        break;

      case RepState.down:
        // Check if returned to baseline (completing a rep)
        if (difference < returnThreshold) {
          _upCounter++;
          if (_upCounter >= requiredConsistentFrames) {
            print('⬆️ [${getExerciseName()}] State: DOWN → NEUTRAL (returned ${difference.toStringAsFixed(1)}%)');
            print('✅ [${getExerciseName()}] REP COUNTED! Total: ${currentReps + 1}');
            _currentState = RepState.neutral;
            _upCounter = 0;
            _downCounter = 0;
            currentReps++;
            return true; // Rep completed!
          }
        } else {
          _upCounter = 0;
        }
        break;

      case RepState.up:
        // Not used in current implementation
        _currentState = RepState.neutral;
        break;
    }

    return false;
  }

  // Get shoulder position (average of left and right shoulders)
  double _getShoulderPosition(Pose pose, Size imageSize) {
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];

    if (leftShoulder == null || rightShoulder == null) {
      print('❌ [Shoulder] Missing landmarks');
      return -1.0;
    }
    
    if (leftShoulder.likelihood < 0.5 || rightShoulder.likelihood < 0.5) {
      print('⚠️ [Shoulder] Low confidence - L: ${leftShoulder.likelihood.toStringAsFixed(2)}, R: ${rightShoulder.likelihood.toStringAsFixed(2)}');
      return -1.0;
    }

    // Average Y position (vertical), normalized to percentage
    final avgY = (leftShoulder.y + rightShoulder.y) / 2;
    final percentage = (avgY / imageSize.height) * 100;
    
    // Debug: Show raw positions occasionally
    if (currentReps == 0 && !_hasBaseline) {
      print('📍 [Shoulder] Left Y: ${leftShoulder.y.toStringAsFixed(1)}, Right Y: ${rightShoulder.y.toStringAsFixed(1)}, Avg: ${avgY.toStringAsFixed(1)}');
      print('📏 [Shoulder] Image height: ${imageSize.height}, Percentage: ${percentage.toStringAsFixed(1)}%');
    }
    
    return percentage;
  }

  // Get head position (nose landmark) - HORIZONTAL movement (left/right)
  double _getHeadPosition(Pose pose, Size imageSize) {
    final nose = pose.landmarks[PoseLandmarkType.nose];

    if (nose == null || nose.likelihood < 0.5) return -1.0;

    // Nose X position (horizontal), normalized to percentage
    // This tracks left/right movement instead of up/down
    return (nose.x / imageSize.width) * 100;
  }

  // Check if target reps reached
  bool isComplete() {
    return currentReps >= targetReps;
  }

  // Get progress percentage
  double getProgress() {
    return (currentReps / targetReps).clamp(0.0, 1.0);
  }

  // Get current state as string
  String getStateDescription() {
    switch (_currentState) {
      case RepState.neutral:
        return 'Ready - Move your head';
      case RepState.down:
        return exerciseType == ExerciseType.shoulderDrops 
            ? 'Shoulders Down' 
            : 'Head Moved!';
      case RepState.up:
        return 'Moving Up';
    }
  }

  // Reset counter
  void reset() {
    currentReps = 0;
    _currentState = RepState.neutral;
    _hasBaseline = false;
    _baselinePosition = 0.0;
    _downCounter = 0;
    _upCounter = 0;
  }

  // Get exercise name
  String getExerciseName() {
    return exerciseType == ExerciseType.shoulderDrops 
        ? 'Shoulder Drops' 
        : 'Head Nods';
  }
}
