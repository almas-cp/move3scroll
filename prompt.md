I want to build an Android-exclusive Flutter app that reduces social media consumption by prompting users to do exercises. Before you start coding, please confirm you understand the requirements.

APP OVERVIEW:
- Monitor foreground app in real-time (detect when Instagram, X, or YouTube is active)
- Display an overlay when continuous usage exceeds trigger time
- Use front camera + Google ML Kit pose detection to count shoulder drops or head nod which is preset in the app settings(side by side movement)
- Grant reward time after completing exercise repetitions
- Emergency close button available on overlay

MONITORED APP PACKAGE NAMES:
- Instagram: com.instagram.android
- X (Twitter): com.twitter.android
- YouTube: com.google.android.youtube

REQUIRED PACKAGES:
- app_usage: For tracking app usage
- flutter_overlay_window: For displaying overlays over other apps
- camera: Official Flutter camera package
- google_mlkit_pose_detection: For pose tracking (shoulder drop detection or head nod detection)
- flutter_background_service: To run monitoring in background
- permission_handler: For permission management
- introduction_screen: For onboarding flow
- shared_preferences: For storing settings
- sqflite: For local database
- flutter_riverpod: For state management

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
   - Test camera and shoulder drop or head nod detection button
   - Test overlay service button
   - Display current foreground app package name

OVERLAY BEHAVIOR:
- Continuously detect foreground app
- When monitored social media app is in foreground and exceeds trigger time, show overlay
- Overlay contains:
  * "Start Exercise" button (center)
  * Emergency close button (top-right corner) - dismisses overlay without exercising
- Opens front camera with ML Kit pose detection
- Counts shoulder drops (vertical shoulder movement detection)
- Once reps met, hide overlay and grant reward time duration
- Resume monitoring after reward time expires
- If emergency closed, resume monitoring immediately

ARCHITECTURE:
- Use Riverpod for state management
- Background service continuously monitors foreground app (check every 1 second)
- Track cumulative time for each monitored app during current session
- Trigger overlay from background service when conditions met
- Store all settings in shared_preferences
- Store exercise history and metrics in sqflite
- Material Design 3 (Material You) for UI
- Minimum Android SDK: API 23 (Android 6.0)



SHOULDER DROP DETECTION:
- Use ML Kit pose detection to track shoulder landmarks (left & right)
- Calculate vertical position of shoulders
- Count one rep when shoulders drop significantly (threshold: ~15-20% of frame height) and return to original position
- Detection frequency: 30 FPS

Head Nod Detection:
- Use ML Kit pose detection to track head landmarks (nose)
- Calculate horizontal position of head (X-axis)
- Count one rep when head moves left or right significantly (threshold: ~8% of frame width) and returns to center
- Detection frequency: 30 FPS

Please outline your implementation approach step-by-step before writing any code. What clarifications do you need?
