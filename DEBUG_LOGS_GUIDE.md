# Debug Logs Guide - Exercise Counter

## ✅ Debug Logs Already Added!

Comprehensive debug logging has been added to the exercise counter service to help diagnose and fix any issues.

## 📍 Where Logs Are Located

All logs are in: `lib/services/exercise_counter_service.dart`

## 🔍 What Gets Logged

### 1. **Baseline Setup**
When exercise starts, baseline position is logged:
```
[Shoulder Drops] Baseline set: 45.2%
[Head Nods] Baseline set: 52.3%
```

### 2. **Position Tracking** (Every 10th frame)
Current position, baseline, difference, and state:
```
[Shoulder] Current: 48.3%, Baseline: 45.2%, Diff: +3.1%, State: RepState.neutral
[Head] Current: 55.1%, Baseline: 52.3%, Diff: 2.8%, State: RepState.neutral
```

### 3. **State Transitions**
When movement is detected:
```
[Shoulder Drops] State: NEUTRAL → DOWN (moved 9.5%)
[Head Nods] State: NEUTRAL → DOWN (moved 8.7%)
```

### 4. **Rep Counting**
When a rep is completed:
```
[Shoulder Drops] State: DOWN → NEUTRAL (returned 2.3%)
[Shoulder Drops] ✓ REP COUNTED! Total: 1
```

### 5. **Landmark Issues**
When landmarks are missing or low confidence:
```
[Shoulder] Missing landmarks
[Shoulder] Low confidence - L: 0.42, R: 0.38
```

### 6. **Raw Position Data** (First frame only)
Detailed position information:
```
[Shoulder] Left Y: 523.4, Right Y: 531.2, Avg: 527.3
[Shoulder] Image height: 1280, Percentage: 41.2%
```

## 📱 How to View Logs

### Option 1: Android Studio
1. Open Android Studio
2. Run the app
3. Open "Logcat" tab at bottom
4. Filter by "flutter" or "move3scroll"
5. Look for logs starting with `[Shoulder]` or `[Head]`

### Option 2: VS Code
1. Open VS Code
2. Run the app with `flutter run`
3. Check the "Debug Console" panel
4. Logs will appear in real-time

### Option 3: Command Line
```bash
flutter run -d HEOVIRJRNVNJONQ8
# Logs will appear in terminal
```

## 🎯 How to Use Logs for Debugging

### Problem: Reps Not Counting

**Check:**
1. Is baseline being set?
   ```
   Look for: [Exercise] Baseline set: XX.X%
   ```

2. Is movement detected?
   ```
   Look for: [Exercise] Current: XX.X%, Diff: +X.X%
   Check if Diff exceeds 8.0%
   ```

3. Are state transitions happening?
   ```
   Look for: [Exercise] State: NEUTRAL → DOWN
   ```

4. Is return detected?
   ```
   Look for: [Exercise] State: DOWN → NEUTRAL
   Look for: ✓ REP COUNTED!
   ```

### Problem: False Positives (Counting Too Much)

**Check:**
1. Difference values
   ```
   If Diff is jumping around a lot, increase threshold
   ```

2. State transitions
   ```
   If transitioning too quickly, increase requiredConsistentFrames
   ```

### Problem: Landmarks Not Detected

**Check:**
1. Missing landmarks
   ```
   Look for: [Shoulder] Missing landmarks
   Solution: Ensure full upper body is visible
   ```

2. Low confidence
   ```
   Look for: [Shoulder] Low confidence - L: 0.XX, R: 0.XX
   Solution: Improve lighting, face camera directly
   ```

## 📊 Example Debug Session

### Successful Rep (Shoulder Drops)
```
[Shoulder Drops] Baseline set: 45.2%
[Shoulder] Left Y: 523.4, Right Y: 531.2, Avg: 527.3
[Shoulder] Image height: 1280, Percentage: 41.2%

[Shoulder] Current: 45.2%, Baseline: 45.2%, Diff: +0.0%, State: RepState.neutral
[Shoulder] Current: 48.3%, Baseline: 45.2%, Diff: +3.1%, State: RepState.neutral
[Shoulder] Current: 54.9%, Baseline: 45.2%, Diff: +9.7%, State: RepState.neutral

[Shoulder Drops] State: NEUTRAL → DOWN (moved 9.7%)

[Shoulder] Current: 55.1%, Baseline: 45.2%, Diff: +9.9%, State: RepState.down
[Shoulder] Current: 48.6%, Baseline: 45.2%, Diff: +3.4%, State: RepState.down

[Shoulder Drops] State: DOWN → NEUTRAL (returned 3.4%)
[Shoulder Drops] ✓ REP COUNTED! Total: 1
```

### Successful Rep (Head Nods)
```
[Head Nods] Baseline set: 52.3%

[Head] Current: 52.3%, Baseline: 52.3%, Diff: 0.0%, State: RepState.neutral
[Head] Current: 55.1%, Baseline: 52.3%, Diff: 2.8%, State: RepState.neutral
[Head] Current: 61.5%, Baseline: 52.3%, Diff: 9.2%, State: RepState.neutral

[Head Nods] State: NEUTRAL → DOWN (moved 9.2%)

[Head] Current: 62.1%, Baseline: 52.3%, Diff: 9.8%, State: RepState.down
[Head] Current: 54.7%, Baseline: 52.3%, Diff: 2.4%, State: RepState.down

[Head Nods] State: DOWN → NEUTRAL (returned 2.4%)
[Head Nods] ✓ REP COUNTED! Total: 1
```

## 🔧 Adjusting Thresholds

If you need to adjust sensitivity, modify these values in `exercise_counter_service.dart`:

```dart
// Movement thresholds (percentage change from baseline)
static const double movementThreshold = 8.0; // Increase to make less sensitive
static const double returnThreshold = 4.0;   // Decrease to require closer return

// Smoothing - require consistent readings
static const int requiredConsistentFrames = 3; // Increase to reduce false positives
```

## 🎯 Log Frequency

Logs are printed:
- **Every 10th frame** for position tracking (to avoid spam)
- **Every time** for state transitions and rep counting
- **Once** for baseline setup and raw position data

## 📝 Quick Reference

| Log Prefix | Meaning |
|------------|---------|
| `[Shoulder Drops]` | Shoulder exercise event |
| `[Head Nods]` | Head exercise event |
| `[Shoulder]` | Shoulder position data |
| `[Head]` | Head position data |
| `State: NEUTRAL → DOWN` | Movement detected |
| `State: DOWN → NEUTRAL` | Return detected |
| `✓ REP COUNTED!` | Rep successfully counted |
| `Missing landmarks` | Pose not fully visible |
| `Low confidence` | Poor detection quality |

## 🚀 Testing Steps

1. **Run the app**
   ```bash
   flutter run -d HEOVIRJRNVNJONQ8
   ```

2. **Open Exercise Tester**
   - Dashboard → Debug → Exercise Tester

3. **Watch the logs**
   - Keep console visible
   - Do the exercise
   - Watch logs in real-time

4. **Analyze the output**
   - Check if baseline is reasonable
   - Verify difference values make sense
   - Confirm state transitions occur
   - Ensure reps are counted

## 💡 Tips

- **Good lighting** improves landmark detection
- **Face camera directly** for best results
- **Full upper body visible** for shoulder detection
- **Steady movements** work better than jerky ones
- **Wait for baseline** to be set before starting

---

**All debug logs are already in the code and ready to use!** 🔍✅

Just run the app and watch the console output!
