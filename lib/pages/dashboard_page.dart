import 'package:flutter/material.dart';
import 'settings_page.dart';
import 'debug_page.dart';
import '../services/app_usage_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _isServiceRunning = false;
  int _currentIndex = 0;
  
  // Usage tracking
  Map<String, Duration> _appUsage = {};
  bool _isLoadingUsage = true;

  @override
  void initState() {
    super.initState();
    _loadUsageData();
  }

  Future<void> _loadUsageData() async {
    setState(() {
      _isLoadingUsage = true;
    });

    final usage = await AppUsageService.getTodayUsage();
    
    setState(() {
      _appUsage = usage;
      _isLoadingUsage = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              print("Navigate to Settings");
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: _currentIndex == 0 ? _buildDashboard() : const DebugPage(),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: _toggleService,
              child: Icon(_isServiceRunning ? Icons.pause : Icons.play_arrow),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.bug_report),
            label: 'Debug',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Metrics Section
          Row(
            children: [
              Expanded(
                child: Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Icon(
                          Icons.fitness_center,
                          size: 40,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "0",
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Times Exercised",
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.6),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Icon(
                          Icons.timer,
                          size: 40,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "0",
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Minutes Saved",
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.6),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // App Usage Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "App Usage",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _isLoadingUsage ? null : _loadUsageData,
                tooltip: "Refresh usage data",
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          _isLoadingUsage
              ? const Card(
                  elevation: 1,
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                )
              : Card(
                  elevation: 1,
                  child: Column(
                    children: [
                      _buildAppUsageTile(
                        appName: "Instagram",
                        packageName: AppUsageService.instagramPackage,
                        icon: Icons.camera_alt,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF58529), Color(0xFFDD2A7B)],
                        ),
                      ),
                      const Divider(height: 1),
                      _buildAppUsageTile(
                        appName: "X (Twitter)",
                        packageName: AppUsageService.xPackage,
                        icon: Icons.close,
                        color: Colors.black,
                      ),
                      const Divider(height: 1),
                      _buildAppUsageTile(
                        appName: "YouTube",
                        packageName: AppUsageService.youtubePackage,
                        icon: Icons.play_arrow,
                        color: Colors.red,
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildAppUsageTile({
    required String appName,
    required String packageName,
    required IconData icon,
    Gradient? gradient,
    Color? color,
  }) {
    final usage = _appUsage[packageName] ?? Duration.zero;
    final usageText = AppUsageService.formatDuration(usage);

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          gradient: gradient,
          color: gradient == null ? color : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white),
      ),
      title: Text(appName),
      subtitle: Text("$usageText today"),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        print("$appName usage details: $usageText");
        _showUsageDetails(appName, usage);
      },
    );
  }

  void _showUsageDetails(String appName, Duration usage) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("$appName Usage"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Today's Usage",
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              AppUsageService.formatDuration(usage),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              "Total minutes: ${usage.inMinutes}",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              "Total seconds: ${usage.inSeconds}",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  void _toggleService() {
    setState(() {
      _isServiceRunning = !_isServiceRunning;
    });
    print("Service ${_isServiceRunning ? 'started' : 'stopped'}");
  }
}
