import 'package:flutter/material.dart';
import '../widgets/camera_pose_view.dart';
import '../widgets/exercise_tester_view.dart';

class DebugPage extends StatefulWidget {
  const DebugPage({super.key});

  @override
  State<DebugPage> createState() => _DebugPageState();
}

class _DebugPageState extends State<DebugPage> {
  String _testResults = "";
  String _currentForegroundApp = "None detected";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Debug Tools"),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Test Camera & Pose Detection Button
              ElevatedButton.icon(
                onPressed: _testCameraAndPoseDetection,
                icon: const Icon(Icons.camera_alt),
                label: const Text("Test Camera & Pose Detection"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),

              const SizedBox(height: 16),

              // Exercise Tester Button
              ElevatedButton.icon(
                onPressed: _testExerciseCounter,
                icon: const Icon(Icons.fitness_center),
                label: const Text("Exercise Tester"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  textStyle: const TextStyle(fontSize: 16),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),

              const SizedBox(height: 16),

              // Test Overlay Service Button
              ElevatedButton.icon(
                onPressed: _testOverlayService,
                icon: const Icon(Icons.layers),
                label: const Text("Test Overlay Service"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),

              const SizedBox(height: 32),

              // Current Foreground App Display
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.phone_android,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Current Foreground App",
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12.0),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _currentForegroundApp,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _refreshForegroundApp,
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text("Refresh"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Test Results Display
              if (_testResults.isNotEmpty)
                Card(
                  elevation: 2,
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Theme.of(context).colorScheme.onSecondaryContainer,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "Test Results",
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _testResults,
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context).colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _testCameraAndPoseDetection() {
    print("Testing camera and pose detection...");
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CameraPoseView(),
      ),
    );
  }

  void _testExerciseCounter() {
    print("Opening exercise tester...");
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ExerciseTesterView(),
      ),
    );
  }

  void _testOverlayService() {
    print("Testing overlay service...");
    setState(() {
      _testResults = "Overlay service test initiated.\nChecking permissions...";
    });
  }

  void _refreshForegroundApp() {
    print("Refreshing foreground app detection...");
    setState(() {
      _currentForegroundApp = "com.example.app (placeholder)";
      _testResults = "Foreground app detection refreshed.";
    });
  }
}
