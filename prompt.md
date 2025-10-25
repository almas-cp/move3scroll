I want to build an Android-exclusive Flutter app that reduces social media consumption by prompting users to do exercises. Before you start coding, please confirm you understand the requirements.

APP OVERVIEW:
- Monitor social media app usage (Instagram, X, YouTube)
- Display an overlay when usage exceeds trigger time
- Use front camera + Google ML Kit pose detection to count exercises
- Grant reward time after completing exercise repetitions

REQUIRED PACKAGES:
- app_usage: For tracking app usage
- flutter_overlay_window: For displaying overlays over other apps
- camera: Official Flutter camera package
- google_mlkit_pose_detection: For pose tracking (squats, head nods)
- flutter_background_service: To run monitoring in background
- permission_handler: For permission management
- introduction_screen: For onboarding flow
- shared_preferences: For storing settings
- sqflite: For local database

PAGES STRUCTURE:

1. ONBOARDING PAGE (4 slides, show only once):
   - Slide 1: Welcome message
   - Slide 2: Request camera permission (block next until granted)
   - Slide 3: Request display over apps permission (block next until granted)
   - Slide 4: Request usage access permission (block next until granted)

2. DASHBOARD PAGE:
   - App-wise usage time list
   - Metrics: times exercised, time saved
   - Round FAB (bottom-right) with play/pause icon to toggle service

3. SETTINGS PAGE:
   - Monitored apps: Checkboxes for Instagram, X, YouTube
   - Trigger time dropdown: 5, 10, 15, 20 minutes
   - Reward time dropdown: 5, 10, 15, 20 minutes
   - Exercise type: Radio buttons for Squats or Head Nods
   - Exercise repetitions dropdown: 5, 10, 15, 20
   - Permission checklist with real-time status for:
     * App usage access
     * Display over devices
     * Camera

4. DEBUG PAGE:
   - Test camera and pose detection button
   - Test overlay service button

OVERLAY BEHAVIOR:
- When social media app usage exceeds trigger time, show overlay
- Overlay contains "Start Exercise" button
- Opens front camera with ML Kit pose detection
- Counts exercise reps (squats or head nods based on settings)
- Once reps met, hide overlay for reward time duration
- Resume monitoring after reward time expires

ARCHITECTURE:
- Use Provider or Riverpod for state management
- Background service continuously monitors app usage
- Trigger overlay from background service when conditions met
- Store all settings in shared_preferences
- Store exercise history and metrics in sqflite

Please outline your implementation approach step-by-step before writing any code. What clarifications do you need?
