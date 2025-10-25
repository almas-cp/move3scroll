import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dashboard_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _introKey = GlobalKey<IntroductionScreenState>();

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
          footer: ElevatedButton(
            onPressed: null, // Disabled for now
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(200, 50),
            ),
            child: const Text("Grant Camera Permission"),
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
          footer: ElevatedButton(
            onPressed: null, // Disabled for now
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(200, 50),
            ),
            child: const Text("Grant Overlay Permission"),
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
          footer: ElevatedButton(
            onPressed: null, // Disabled for now
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(200, 50),
            ),
            child: const Text("Grant Usage Access"),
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
