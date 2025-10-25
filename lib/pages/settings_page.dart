import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/permission_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Monitored apps
  bool _monitorInstagram = true;
  bool _monitorX = true;
  bool _monitorYouTube = true;

  // Time settings
  int _triggerTime = 15;
  int _rewardTime = 5;

  // Exercise settings
  String _exerciseType = 'Shoulder Drops';
  int _exerciseReps = 10;

  // Permission status
  bool _hasUsageAccess = false;
  bool _hasOverlayPermission = false;
  bool _hasCameraPermission = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final permissions = await PermissionService.checkAllPermissions();
    setState(() {
      _hasCameraPermission = permissions['camera'] ?? false;
      _hasOverlayPermission = permissions['overlay'] ?? false;
      _hasUsageAccess = permissions['usageAccess'] ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Monitored Apps Section
          _buildSectionHeader("Monitored Apps"),
          Card(
            child: Column(
              children: [
                CheckboxListTile(
                  title: const Text("Instagram"),
                  secondary: const Icon(Icons.camera_alt, color: Color(0xFFDD2A7B)),
                  value: _monitorInstagram,
                  onChanged: (value) {
                    setState(() {
                      _monitorInstagram = value ?? true;
                    });
                    print("Monitor Instagram: $value");
                  },
                ),
                CheckboxListTile(
                  title: const Text("X (Twitter)"),
                  secondary: const Icon(Icons.close, color: Colors.black),
                  value: _monitorX,
                  onChanged: (value) {
                    setState(() {
                      _monitorX = value ?? true;
                    });
                    print("Monitor X: $value");
                  },
                ),
                CheckboxListTile(
                  title: const Text("YouTube"),
                  secondary: const Icon(Icons.play_arrow, color: Colors.red),
                  value: _monitorYouTube,
                  onChanged: (value) {
                    setState(() {
                      _monitorYouTube = value ?? true;
                    });
                    print("Monitor YouTube: $value");
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Trigger Time Section
          _buildSectionHeader("Trigger Time"),
          Card(
            child: ListTile(
              title: const Text("Time before exercise prompt"),
              trailing: DropdownButton<int>(
                value: _triggerTime,
                items: [5, 10, 15, 20].map((int value) {
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text("$value mins"),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _triggerTime = value ?? 15;
                  });
                  print("Trigger time: $value mins");
                },
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Reward Time Section
          _buildSectionHeader("Reward Time"),
          Card(
            child: ListTile(
              title: const Text("Free time after exercise"),
              trailing: DropdownButton<int>(
                value: _rewardTime,
                items: [5, 10, 15, 20].map((int value) {
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text("$value mins"),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _rewardTime = value ?? 5;
                  });
                  print("Reward time: $value mins");
                },
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Exercise Type Section
          _buildSectionHeader("Exercise Type"),
          Card(
            child: Column(
              children: [
                RadioListTile<String>(
                  title: const Text("Shoulder Drops"),
                  subtitle: const Text("Vertical shoulder movement"),
                  value: 'Shoulder Drops',
                  groupValue: _exerciseType,
                  onChanged: (value) async {
                    setState(() {
                      _exerciseType = value ?? 'Shoulder Drops';
                    });
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setString('exercise_type', _exerciseType);
                    print("Exercise type: $value");
                  },
                ),
                RadioListTile<String>(
                  title: const Text("Head Nods"),
                  subtitle: const Text("Horizontal head movement (left/right)"),
                  value: 'Head Nods',
                  groupValue: _exerciseType,
                  onChanged: (value) async {
                    setState(() {
                      _exerciseType = value ?? 'Shoulder Drops';
                    });
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setString('exercise_type', _exerciseType);
                    print("Exercise type: $value");
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Exercise Repetitions Section
          _buildSectionHeader("Exercise Repetitions"),
          Card(
            child: ListTile(
              title: const Text("Number of reps required"),
              trailing: DropdownButton<int>(
                value: _exerciseReps,
                items: [5, 10, 15, 20].map((int value) {
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text("$value reps"),
                  );
                }).toList(),
                onChanged: (value) async {
                  setState(() {
                    _exerciseReps = value ?? 10;
                  });
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setInt('exercise_reps', _exerciseReps);
                  print("Exercise reps: $value");
                },
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Permissions Status Section
          _buildSectionHeader("Permissions Status"),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.bar_chart),
                  title: const Text("App Usage Access"),
                  subtitle: Text(_hasUsageAccess ? "Granted" : "Not granted"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _hasUsageAccess ? Icons.check_circle : Icons.cancel,
                        color: _hasUsageAccess ? Colors.green : Colors.red,
                      ),
                      if (!_hasUsageAccess) ...[
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: _requestUsageAccess,
                          child: const Text("Grant"),
                        ),
                      ],
                    ],
                  ),
                  onTap: _checkPermissions,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.layers),
                  title: const Text("Display Over Devices"),
                  subtitle: Text(_hasOverlayPermission ? "Granted" : "Not granted"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _hasOverlayPermission ? Icons.check_circle : Icons.cancel,
                        color: _hasOverlayPermission ? Colors.green : Colors.red,
                      ),
                      if (!_hasOverlayPermission) ...[
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: _requestOverlay,
                          child: const Text("Grant"),
                        ),
                      ],
                    ],
                  ),
                  onTap: _checkPermissions,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text("Camera"),
                  subtitle: Text(_hasCameraPermission ? "Granted" : "Not granted"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _hasCameraPermission ? Icons.check_circle : Icons.cancel,
                        color: _hasCameraPermission ? Colors.green : Colors.red,
                      ),
                      if (!_hasCameraPermission) ...[
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: _requestCamera,
                          child: const Text("Grant"),
                        ),
                      ],
                    ],
                  ),
                  onTap: _checkPermissions,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Refresh permissions button
          OutlinedButton.icon(
            onPressed: _checkPermissions,
            icon: const Icon(Icons.refresh),
            label: const Text("Refresh Permission Status"),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _requestCamera() async {
    final granted = await PermissionService.requestCameraPermission();
    await _checkPermissions();
    
    if (granted) {
      _showSnackbar("Camera permission granted!", Colors.green);
    } else {
      _showSnackbar("Camera permission denied", Colors.red);
    }
  }

  Future<void> _requestOverlay() async {
    await PermissionService.requestOverlayPermission();
    await Future.delayed(const Duration(seconds: 1));
    await _checkPermissions();
    
    if (_hasOverlayPermission) {
      _showSnackbar("Overlay permission granted!", Colors.green);
    }
  }

  Future<void> _requestUsageAccess() async {
    await PermissionService.requestUsageAccessPermission();
    await Future.delayed(const Duration(seconds: 1));
    await _checkPermissions();
    
    if (_hasUsageAccess) {
      _showSnackbar("Usage access granted!", Colors.green);
    }
  }

  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
