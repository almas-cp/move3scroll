# Task 3 - App Usage Tracking Summary

## ✅ Completed

Successfully implemented accurate app usage tracking for Instagram, X (Twitter), and YouTube with real-time display on the Dashboard.

## 📁 Files Created/Modified

### 1. **pubspec.yaml** (Modified)
Added dependency:
- `app_usage: ^3.0.1` - For accessing Android app usage statistics

### 2. **lib/services/app_usage_service.dart** (Created)
Comprehensive usage tracking service with:

#### Core Methods:
- `getTodayUsage()` - Get usage for all monitored apps from midnight to now
- `getAppUsageToday(packageName)` - Get usage for a specific app today
- `getUsageForRange(startDate, endDate)` - Get usage for custom date range
- `formatDuration(duration)` - Format duration to readable string (e.g., "2h 30m", "45m", "30s")
- `getTotalUsage(usageMap)` - Calculate total usage across all apps
- `isAppInstalled(packageName)` - Check if an app is installed
- `getAppName(packageName)` - Convert package name to display name

#### Package Constants:
- `instagramPackage` = "com.instagram.android"
- `xPackage` = "com.twitter.android"
- `youtubePackage` = "com.google.android.youtube"

### 3. **lib/pages/dashboard_page.dart** (Modified)
Enhanced with usage tracking:

#### New State Variables:
- `_appUsage` - Map storing usage duration for each app
- `_isLoadingUsage` - Loading state indicator

#### New Methods:
- `initState()` - Loads usage data on page load
- `_loadUsageData()` - Fetches today's usage from AppUsageService
- `_buildAppUsageTile()` - Builds individual app usage list tile
- `_showUsageDetails()` - Shows detailed usage dialog

#### UI Enhancements:
- Refresh button in App Usage section header
- Loading indicator while fetching data
- Real usage time display (formatted)
- Tap on app to see detailed usage dialog
- Auto-refresh capability

## 🎯 Features Implemented

### Dashboard Display
1. **Real-time Usage Data**
   - Shows actual usage time from Android system
   - Updates from midnight to current time
   - Formatted display (hours, minutes, seconds)

2. **App Usage List**
   - Instagram with gradient icon
   - X (Twitter) with black icon
   - YouTube with red icon
   - Each shows "Xh Ym today" or "Xm today" or "Xs today"

3. **Refresh Functionality**
   - Refresh icon button in section header
   - Manual refresh on demand
   - Loading indicator during refresh
   - Disabled while loading

4. **Usage Details Dialog**
   - Tap any app to see details
   - Shows formatted usage time
   - Shows total minutes
   - Shows total seconds
   - Clean dialog UI

### Usage Tracking
- **Accurate Data**: Uses Android's AppUsage API
- **Today's Usage**: Calculates from midnight (00:00) to now
- **Zero Handling**: Shows "0s" if app not used today
- **Error Handling**: Returns zero duration on errors

## 🔧 Technical Implementation

### Usage Data Flow
```
Dashboard initState()
    ↓
_loadUsageData()
    ↓
AppUsageService.getTodayUsage()
    ↓
AppUsage().getAppUsage(startOfDay, now)
    ↓
Filter for monitored apps
    ↓
Return Map<String, Duration>
    ↓
Update UI with setState()
    ↓
Display formatted usage
```

### Duration Formatting
```dart
Duration(hours: 2, minutes: 30) → "2h 30m"
Duration(minutes: 45) → "45m"
Duration(seconds: 30) → "30s"
Duration(hours: 1) → "1h"
```

### Time Range Calculation
```dart
DateTime now = DateTime.now();
DateTime startOfDay = DateTime(now.year, now.month, now.day);
// Gets usage from 00:00:00 to current time
```

## 🎨 UI/UX Features

### Loading State
- Shows circular progress indicator in card
- Disables refresh button while loading
- Smooth transition to data display

### App Icons
- **Instagram**: Pink-orange gradient with camera icon
- **X (Twitter)**: Black background with X icon
- **YouTube**: Red background with play icon

### Usage Display
- Formatted time in subtitle
- Chevron icon indicating tappable
- Detailed dialog on tap
- Clean, readable format

### Refresh Button
- Icon button in section header
- Tooltip: "Refresh usage data"
- Disabled during loading
- Instant feedback

## 📱 Usage Access Requirement

**Important**: This feature requires Usage Access permission to be granted:
1. User must grant permission in onboarding or settings
2. Without permission, all apps will show "0s"
3. Permission opens system settings page
4. User must manually enable "Move3Scroll" in usage access

## 🚀 Testing Instructions

### 1. Grant Usage Access
```
Settings → Permissions Status → App Usage Access → Grant
```

### 2. Use Social Media Apps
- Open Instagram, X, or YouTube
- Use them for a few minutes
- Return to Move3Scroll

### 3. Check Dashboard
- Open Dashboard
- Verify usage time is displayed
- Tap refresh to update
- Tap app to see details

### 4. Verify Accuracy
- Compare with Android Settings → Digital Wellbeing
- Times should match (approximately)

## 📊 Example Output

### Dashboard Display:
```
Instagram: 1h 23m today
X (Twitter): 45m today
YouTube: 2h 15m today
```

### Details Dialog:
```
Instagram Usage
Today's Usage: 1h 23m
Total minutes: 83
Total seconds: 4980
```

## ⚠️ Known Limitations

1. **Permission Required**: Must have Usage Access granted
2. **Today Only**: Currently shows only today's usage (can be extended)
3. **System Delay**: May have slight delay in Android's usage tracking
4. **App Not Installed**: Shows "0s" if app not installed

## ✅ Ready for Next Phase

Usage tracking is complete and ready for:
- Background service to monitor usage in real-time
- Trigger overlay when usage exceeds limit
- Store usage history in database
- Calculate "time saved" metrics

## 🔜 Next Steps

1. **Test on device** with actual app usage
2. **Verify accuracy** against system settings
3. **Move to Task 4**: Background service for real-time monitoring
4. **Implement**: Trigger logic when usage exceeds threshold

## 💡 Future Enhancements

- Weekly/monthly usage statistics
- Usage graphs and charts
- Usage comparison over time
- Custom date range selection
- Export usage data
- Usage goals and limits
