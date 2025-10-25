import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dashboard_page.dart';
import '../services/permission_service.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _introKey = GlobalKey<IntroductionScreenState>();
  
  // Permission states
  bool _hasCameraPermission = false;
  bool _hasOverlayPermission = false;
  bool _hasUsageAccessPermission = false;
  
  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }
  
  Future<void> _checkPermissions() async {
    final camera = await PermissionService.checkCameraPermission();
    final overlay = await PermissionService.checkOverlayPermission();
    final usageAccess = await PermissionService.checkUsageAccessPermission();
    
    setState(() {
      _hasCameraPermission = camera;
      _hasOverlayPermission = overlay;
      _hasUsageAccessPermission = usageAccess;
    });
  }

  @override
  Widget build(BuildContext context) {
    return IntroductionScreen(
      key: _introKey,
      pages: [
        // Slide 1: Welcome
        PageViewModel(
          title: "Break Social Media Addiction",
          body: "Take control of your screen time by exercising! This app helps you reduce social media consumption through physical activity.",
          image: Center(
            child: Icon(
              Icons.fitness_center,
              size: 150,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          decoration: _getPageDecoration(context),
        ),
        
        // Slide 2: Camera Permission
        PageViewModel(
          title: "Camera Permission",
          body: "We need camera access to detect your exercises using pose detection technology.",
          image: Center(
            child: Icon(
              Icons.camera_alt,
              size: 150,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          footer: Column(
            children: [
              ElevatedButton.icon(
                onPressed: _hasCameraPermission ? null : _requestCameraPermission,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(200, 50),
                  backgroundColor: _hasCameraPermission ? Colors.green : null,
                ),
                icon: Icon(_hasCameraPermission ? Icons.check_circle : Icons.camera_alt),
                label: Text(_hasCameraPermission ? "Permission Granted" : "Grant Camera Permission"),
              ),
              if (_hasCameraPermission)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text(
                    "✓ Camera access granted",
                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          decoration: _getPageDecoration(context),
        ),
        
        // Slide 3: Display Overlay Permission
        PageViewModel(
          title: "Display Over Apps",
          body: "Allow the app to display overlays over other apps to prompt you for exercises.",
          image: Center(
            child: Icon(
              Icons.layers,
              size: 150,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          footer: Column(
            children: [
              ElevatedButton.icon(
                onPressed: _hasOverlayPermission ? null : _requestOverlayPermission,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(200, 50),
                  backgroundColor: _hasOverlayPermission ? Colors.green : null,
                ),
                icon: Icon(_hasOverlayPermission ? Icons.check_circle : Icons.layers),
                label: Text(_hasOverlayPermission ? "Permission Granted" : "Grant Overlay Permission"),
              ),
              if (_hasOverlayPermission)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text(
                    "✓ Overlay access granted",
                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          decoration: _getPageDecoration(context),
        ),
        
        // Slide 4: Usage Access Permission
        PageViewModel(
          title: "Usage Access",
          body: "Grant usage access permission to monitor your social media app usage time.",
          image: Center(
            child: Icon(
              Icons.bar_chart,
              size: 150,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          footer: Column(
            children: [
              ElevatedButton.icon(
                onPressed: _hasUsageAccessPermission ? null : _requestUsageAccessPermission,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(200, 50),
                  backgroundColor: _hasUsageAccessPermission ? Colors.green : null,
                ),
                icon: Icon(_hasUsageAccessPermission ? Icons.check_circle : Icons.bar_chart),
                label: Text(_hasUsageAccessPermission ? "Permission Granted" : "Grant Usage Access"),
              ),
              if (_hasUsageAccessPermission)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text(
                    "✓ Usage access granted",
                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          decoration: _getPageDecoration(context),
        ),
      ],
      onDone: () => _onDone(context),
      onSkip: () => _onDone(context),
      showSkipButton: false,
      showNextButton: true,
      next: const Icon(Icons.arrow_forward),
      done: const Text("Done", style: TextStyle(fontWeight: FontWeight.w600)),
      dotsDecorator: DotsDecorator(
        size: const Size.square(10.0),
        activeSize: const Size(20.0, 10.0),
        activeColor: Theme.of(context).colorScheme.primary,
        color: Colors.grey,
        spacing: const EdgeInsets.symmetric(horizontal: 3.0),
        activeShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25.0),
        ),
      ),
    );
  }

  Future<void> _requestCameraPermission() async {
    print("Requesting camera permission...");
    final granted = await PermissionService.requestCameraPermission();
    setState(() {
      _hasCameraPermission = granted;
    });
    
    if (granted) {
      _showPermissionGrantedSnackbar("Camera permission granted!");
    } else {
      _showPermissionDeniedDialog("Camera");
    }
  }
  
  Future<void> _requestOverlayPermission() async {
    print("Requesting overlay permission...");
    await PermissionService.requestOverlayPermission();
    
    // Wait a bit and check again (user might have granted in settings)
    await Future.delayed(const Duration(seconds: 1));
    await _checkPermissions();
    
    if (_hasOverlayPermission) {
      _showPermissionGrantedSnackbar("Overlay permission granted!");
    }
  }
  
  Future<void> _requestUsageAccessPermission() async {
    print("Requesting usage access permission...");
    await PermissionService.requestUsageAccessPermission();
    
    // Wait a bit and check again (user might have granted in settings)
    await Future.delayed(const Duration(seconds: 1));
    await _checkPermissions();
    
    if (_hasUsageAccessPermission) {
      _showPermissionGrantedSnackbar("Usage access granted!");
    }
  }
  
  void _showPermissionGrantedSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }
  
  void _showPermissionDeniedDialog(String permissionName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Permission Denied"),
        content: Text(
          "$permissionName permission is required for the app to function properly. "
          "You can grant it from app settings.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              PermissionService.openAppSettings();
            },
            child: const Text("Open Settings"),
          ),
        ],
      ),
    );
  }

  PageDecoration _getPageDecoration(BuildContext context) {
    return PageDecoration(
      titleTextStyle: TextStyle(
        fontSize: 28.0,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.onBackground,
      ),
      bodyTextStyle: TextStyle(
        fontSize: 18.0,
        color: Theme.of(context).colorScheme.onBackground.withOpacity(0.7),
      ),
      imagePadding: const EdgeInsets.all(24.0),
      pageColor: Theme.of(context).colorScheme.background,
      contentMargin: const EdgeInsets.symmetric(horizontal: 16.0),
    );
  }

  Future<void> _onDone(BuildContext context) async {
    print("Onboarding completed");
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);
    
    if (context.mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardPage()),
      );
    }
  }
}
