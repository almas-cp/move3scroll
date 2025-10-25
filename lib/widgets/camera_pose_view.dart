import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import '../services/pose_detection_service.dart';
import 'pose_painter.dart';

class CameraPoseView extends StatefulWidget {
  const CameraPoseView({super.key});

  @override
  State<CameraPoseView> createState() => _CameraPoseViewState();
}

class _CameraPoseViewState extends State<CameraPoseView> {
  CameraController? _cameraController;
  final PoseDetectionService _poseService = PoseDetectionService();
  Pose? _currentPose;
  bool _isInitialized = false;
  bool _isDetecting = false;
  String _statusText = 'Initializing camera...';

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      
      // Find front camera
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
        _statusText = 'Camera ready. Stand in front of camera.';
      });

      // Start image stream for pose detection
      _cameraController!.startImageStream(_processCameraImage);
    } catch (e) {
      print('Error initializing camera: $e');
      setState(() {
        _statusText = 'Error: ${e.toString()}';
      });
    }
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isDetecting) return;
    _isDetecting = true;

    try {
      final rotation = _getRotation();
      final pose = await _poseService.detectPose(image, rotation);

      if (mounted) {
        setState(() {
          _currentPose = pose;
          if (pose != null && _poseService.isPoseValid(pose)) {
            _statusText = 'Pose detected! ✓';
          } else if (pose != null) {
            _statusText = 'Partial pose detected. Move into frame.';
          } else {
            _statusText = 'No pose detected. Stand in front of camera.';
          }
        });
      }
    } catch (e) {
      print('Error processing image: $e');
    } finally {
      _isDetecting = false;
    }
  }

  InputImageRotation _getRotation() {
    // For front camera on Android
    return InputImageRotation.rotation270deg;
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
    if (!_isInitialized || _cameraController == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Camera & Pose Detection'),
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
        title: const Text('Camera & Pose Detection'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showInstructions,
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
                    rotation: _getRotation(),
                  ),
                ),
              ),
            ),

          // Status overlay
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _statusText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_currentPose != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Total landmarks: ${_currentPose!.landmarks.length}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Confident: ${_getConfidentLandmarksCount(_currentPose!)}',
                      style: const TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Legend
          Positioned(
            bottom: 16,
            left: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Legend:',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _buildLegendItem(Colors.red, 'Key joints (head, shoulders, hips)'),
                  _buildLegendItem(Colors.green, 'Other joints'),
                  _buildLegendItem(Colors.blue, 'Connections'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  int _getConfidentLandmarksCount(Pose pose) {
    // Count landmarks with confidence >= 0.5
    return pose.landmarks.values.where((landmark) => landmark.likelihood >= 0.5).length;
  }

  Widget _buildLegendItem(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  void _showInstructions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Instructions'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'How to use:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('1. Stand 3-5 feet from the camera'),
              Text('2. Ensure good lighting'),
              Text('3. Face the camera directly'),
              Text('4. Your full upper body should be visible'),
              SizedBox(height: 16),
              Text(
                'Stick Figure:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Red circles = Key joints'),
              Text('• Green circles = Other joints'),
              Text('• Blue lines = Connections'),
              Text('• Only shows confident & visible points (≥50%)'),
              SizedBox(height: 16),
              Text(
                'For exercises:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Shoulder drops: Move shoulders up and down'),
              Text('• Head nods: Move head left and right'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}
