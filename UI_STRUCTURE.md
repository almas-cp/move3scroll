# Move3Scroll - UI Structure Reference

## Navigation Flow

```
Splash Screen
    ↓
[Check onboarding_complete in SharedPreferences]
    ↓
    ├─→ false → Onboarding Page (4 slides) → Dashboard
    └─→ true  → Dashboard Page
```

## Page Hierarchy

### 1. Onboarding Page
```
IntroductionScreen
├─ Slide 1: Welcome
│  └─ Icon: fitness_center
├─ Slide 2: Camera Permission
│  ├─ Icon: camera_alt
│  └─ Button: "Grant Camera Permission" (disabled)
├─ Slide 3: Overlay Permission
│  ├─ Icon: layers
│  └─ Button: "Grant Overlay Permission" (disabled)
└─ Slide 4: Usage Access
   ├─ Icon: bar_chart
   └─ Button: "Grant Usage Access" (disabled)
```

### 2. Dashboard Page
```
Scaffold
├─ AppBar
│  ├─ Title: "Dashboard"
│  └─ Actions: Settings Icon Button
├─ Body (Bottom Navigation)
│  ├─ Tab 0: Dashboard Content
│  │  ├─ Metrics Row
│  │  │  ├─ Card: Times Exercised (0)
│  │  │  └─ Card: Minutes Saved (0)
│  │  └─ App Usage Card
│  │     ├─ Instagram ListTile (0 mins)
│  │     ├─ X (Twitter) ListTile (0 mins)
│  │     └─ YouTube ListTile (0 mins)
│  └─ Tab 1: Debug Page Content
├─ FloatingActionButton (Tab 0 only)
│  └─ Icon: play_arrow / pause (toggle)
└─ BottomNavigationBar
   ├─ Dashboard
   └─ Debug
```

### 3. Settings Page
```
Scaffold
├─ AppBar
│  ├─ Back Button
│  └─ Title: "Settings"
└─ Body (ListView)
   ├─ Section: Monitored Apps
   │  ├─ CheckboxListTile: Instagram ✓
   │  ├─ CheckboxListTile: X ✓
   │  └─ CheckboxListTile: YouTube ✓
   ├─ Section: Trigger Time
   │  └─ DropdownButton: [5, 10, 15*, 20] mins
   ├─ Section: Reward Time
   │  └─ DropdownButton: [5*, 10, 15, 20] mins
   ├─ Section: Exercise Type
   │  ├─ RadioListTile: Shoulder Drops* ●
   │  └─ RadioListTile: Head Nods ○
   ├─ Section: Exercise Repetitions
   │  └─ DropdownButton: [5, 10*, 15, 20] reps
   └─ Section: Permissions Status
      ├─ ListTile: App Usage Access ✗
      ├─ ListTile: Display Over Devices ✗
      └─ ListTile: Camera ✗
```

### 4. Debug Page
```
Scaffold
├─ AppBar
│  └─ Title: "Debug Tools"
└─ Body (Column)
   ├─ ElevatedButton: "Test Camera & Pose Detection"
   ├─ ElevatedButton: "Test Overlay Service"
   ├─ Card: Current Foreground App
   │  ├─ Text: Package name display
   │  └─ OutlinedButton: "Refresh"
   └─ Card: Test Results (conditional)
      └─ Text: Result messages
```

## Color Scheme (Material Design 3)

- **Primary**: Teal (from seed color)
- **Secondary**: Auto-generated from seed
- **Surface**: Card backgrounds
- **Background**: Page backgrounds

### App-Specific Colors
- **Instagram**: Pink gradient (#F58529 → #DD2A7B)
- **X (Twitter)**: Black
- **YouTube**: Red

## Icon Reference

| Element | Icon | Purpose |
|---------|------|---------|
| App Logo | `fitness_center` | Main branding |
| Camera | `camera_alt` | Camera permission |
| Overlay | `layers` | Overlay permission |
| Usage | `bar_chart` | Usage access |
| Settings | `settings` | Settings navigation |
| Play | `play_arrow` | Start service |
| Pause | `pause` | Stop service |
| Dashboard | `dashboard` | Dashboard tab |
| Debug | `bug_report` | Debug tab |
| Timer | `timer` | Time saved metric |
| Phone | `phone_android` | Foreground app |
| Refresh | `refresh` | Refresh action |
| Check | `check_circle` | Permission granted |
| Cancel | `cancel` | Permission denied |
| Chevron | `chevron_right` | Navigation arrow |

## Widget Types Used

- `Scaffold` - Page structure
- `AppBar` - Top navigation
- `Card` - Grouped content
- `ListTile` - List items
- `CheckboxListTile` - Checkbox options
- `RadioListTile` - Radio options
- `DropdownButton` - Dropdown menus
- `ElevatedButton` - Primary actions
- `OutlinedButton` - Secondary actions
- `FloatingActionButton` - Main action
- `NavigationBar` - Bottom navigation (Material 3)
- `IntroductionScreen` - Onboarding slides

## State Management (Current)

All pages use local state management:
- `StatefulWidget` + `setState()`
- No global state (ready for Riverpod in next phase)
- SharedPreferences for onboarding flag only

## Console Logging

All interactive elements log to console:
- Button presses
- Checkbox changes
- Dropdown selections
- Radio button selections
- Navigation actions

Example outputs:
```
Navigate to Settings
Monitor Instagram: true
Trigger time: 15 mins
Exercise type: Shoulder Drops
Service started
Testing camera and pose detection...
```
