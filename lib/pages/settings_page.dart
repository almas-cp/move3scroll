import 'package:flutter/material.dart';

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

  // Permission status (placeholder)
  bool _hasUsageAccess = false;
  bool _hasOverlayPermission = false;
  bool _hasCameraPermission = false;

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
                  onChanged: (value) {
                    setState(() {
                      _exerciseType = value ?? 'Shoulder Drops';
                    });
                    print("Exercise type: $value");
                  },
                ),
                RadioListTile<String>(
                  title: const Text("Head Nods"),
                  subtitle: const Text("Vertical head movement"),
                  value: 'Head Nods',
                  groupValue: _exerciseType,
                  onChanged: (value) {
                    setState(() {
                      _exerciseType = value ?? 'Shoulder Drops';
                    });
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
                onChanged: (value) {
                  setState(() {
                    _exerciseReps = value ?? 10;
                  });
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
                  trailing: Icon(
                    _hasUsageAccess ? Icons.check_circle : Icons.cancel,
                    color: _hasUsageAccess ? Colors.green : Colors.red,
                  ),
                  onTap: () {
                    print("Check usage access permission");
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.layers),
                  title: const Text("Display Over Devices"),
                  trailing: Icon(
                    _hasOverlayPermission ? Icons.check_circle : Icons.cancel,
                    color: _hasOverlayPermission ? Colors.green : Colors.red,
                  ),
                  onTap: () {
                    print("Check overlay permission");
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text("Camera"),
                  trailing: Icon(
                    _hasCameraPermission ? Icons.check_circle : Icons.cancel,
                    color: _hasCameraPermission ? Colors.green : Colors.red,
                  ),
                  onTap: () {
                    print("Check camera permission");
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
        ],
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
