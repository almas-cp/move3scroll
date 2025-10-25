import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import '../services/pose_detection_service.dart';
import '../services/exercise_counter_service.dart';
import 'pose_painter.dart';

class ExerciseTesterView extends StatefulWidget {
  const ExerciseTesterView({super.key});

  @override
  State<ExerciseTesterView> createState() => _ExerciseTesterViewState();
}

class _ExerciseTesterViewState extends State<ExerciseTesterView> {
  CameraController? _cameraController;
  final PoseDetectionService _poseService = PoseDetectionService();
  ExerciseCounterService? _counterService;
  
  Pose? _currentPose;
  bool _isInitialized = false;
  bool _isDetecting = false;
  bool _isExerciseComplete = false;
  
  String _exerciseType = 'Shoulder Drops';
  int _exerciseReps = 10;
  String _statusText = 'Loading settings...';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    setState(() {
      _exerciseType = prefs.getString('exercise_type') ?? 'Shoulder Drops';
      _exerciseReps = prefs.getInt('exercise_reps') ?? 10;
    });

    // Initialize counter service
    _counterService = ExerciseCounterService(
      exerciseType: _exerciseType == 'Shoulder Drops' 
          ? ExerciseType.shoulderDrops 
          : ExerciseType.headNods,
      targetReps: _exerciseReps,
    );

    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      
      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );

      await _cameraController!.initialize();

      if (!mounted) return;

      setState(() {
        _isInitialized = true;
        _statusText = 'Get ready! Start exercising...';
      });

      _cameraController!.startImageStream(_processCameraImage);
    } catch (e) {
      print('Error initializing camera: $e');
      setState(() {
        _statusText = 'Error: ${e.toString()}';
      });
    }
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isDetecting || _isExerciseComplete) return;
    _isDetecting = true;

    try {
      final rotation = InputImageRotation.rotation270deg;
      final pose = await _poseService.detectPose(image, rotation);

      if (pose != null && _counterService != null && mounted) {
        final imageSize = Size(
          image.width.toDouble(),
          image.height.toDouble(),
        );

        // Process pose for rep counting
        final repCompleted = _counterService!.processPose(pose, imageSize);

        setState(() {
          _currentPose = pose;
          
          if (repCompleted) {
            // Play haptic feedback or sound here if desired
            _statusText = '${_counterService!.getStateDescription()} - Rep ${_counterService!.currentReps}!';
          } else {
            _statusText = _counterService!.getStateDescription();
          }

          // Check if exercise is complete
          if (_counterService!.isComplete() && !_isExerciseComplete) {
            _isExerciseComplete = true;
            _statusText = '🎉 Complete! ${_counterService!.currentReps} reps done!';
            _showCompletionDialog();
          }
        });
      }
    } catch (e) {
      print('Error processing image: $e');
    } finally {
      _isDetecting = false;
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('🎉 Exercise Complete!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              'You completed ${_counterService!.currentReps} ${_counterService!.getExerciseName()}!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close exercise tester
            },
            child: const Text('Done'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _resetExercise();
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  void _resetExercise() {
    setState(() {
      _counterService?.reset();
      _isExerciseComplete = false;
      _statusText = 'Get ready! Start exercising...';
    });
  }

  @override
  void dispose() {
    _cameraController?.stopImageStream();
    _cameraController?.dispose();
    _poseService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized || _cameraController == null || _counterService == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Exercise Tester'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(_statusText),
            ],
          ),
        ),
      );
    }

    final size = MediaQuery.of(context).size;
    final cameraAspectRatio = _cameraController!.value.aspectRatio;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise Tester'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetExercise,
            tooltip: 'Reset',
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera preview
          Center(
            child: AspectRatio(
              aspectRatio: 1 / cameraAspectRatio,
              child: CameraPreview(_cameraController!),
            ),
          ),

          // Pose overlay
          if (_currentPose != null)
            Center(
              child: AspectRatio(
                aspectRatio: 1 / cameraAspectRatio,
                child: CustomPaint(
                  painter: PosePainter(
                    pose: _currentPose,
                    imageSize: Size(
                      _cameraController!.value.previewSize!.height,
                      _cameraController!.value.previewSize!.width,
                    ),
                    rotation: InputImageRotation.rotation270deg,
                  ),
                ),
              ),
            ),

          // Exercise info overlay (top)
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    _counterService!.getExerciseName(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _statusText,
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          // Rep counter (center)
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _isExerciseComplete ? Colors.green : Colors.white,
                  width: 3,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${_counterService!.currentReps}',
                    style: TextStyle(
                      color: _isExerciseComplete ? Colors.green : Colors.white,
                      fontSize: 80,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '/ ${_counterService!.targetReps}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 24,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Progress bar (bottom)
          Positioned(
            bottom: 40,
            left: 32,
            right: 32,
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: _counterService!.getProgress(),
                  minHeight: 8,
                  backgroundColor: Colors.white30,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _isExerciseComplete ? Colors.green : Colors.blue,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${(_counterService!.getProgress() * 100).toInt()}% Complete',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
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
