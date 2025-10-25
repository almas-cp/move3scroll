import 'package:usage_stats/usage_stats.dart';

class AppUsageService {
  // Monitored app package names
  static const String instagramPackage = 'com.instagram.android';
  static const String xPackage = 'com.twitter.android';
  static const String youtubePackage = 'com.google.android.youtube';

  // Get usage for today (from midnight to now)
  static Future<Map<String, Duration>> getTodayUsage() async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      
      // Get app usage info
      final List<UsageInfo> infos = await UsageStats.queryUsageStats(
        startOfDay,
        now,
      );

      // Create a map to store usage durations
      final Map<String, Duration> usageMap = {
        instagramPackage: Duration.zero,
        xPackage: Duration.zero,
        youtubePackage: Duration.zero,
      };

      // Find usage for monitored apps
      for (var info in infos) {
        if (usageMap.containsKey(info.packageName)) {
          // Convert milliseconds to Duration
          final duration = Duration(milliseconds: int.parse(info.totalTimeInForeground ?? '0'));
          usageMap[info.packageName!] = duration;
        }
      }

      return usageMap;
    } catch (e) {
      print('Error getting app usage: $e');
      return {
        instagramPackage: Duration.zero,
        xPackage: Duration.zero,
        youtubePackage: Duration.zero,
      };
    }
  }

  // Get usage for a specific app today
  static Future<Duration> getAppUsageToday(String packageName) async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      
      final List<UsageInfo> infos = await UsageStats.queryUsageStats(
        startOfDay,
        now,
      );

      for (var info in infos) {
        if (info.packageName == packageName) {
          return Duration(milliseconds: int.parse(info.totalTimeInForeground ?? '0'));
        }
      }

      return Duration.zero;
    } catch (e) {
      print('Error getting app usage for $packageName: $e');
      return Duration.zero;
    }
  }

  // Get usage for a custom time range
  static Future<Map<String, Duration>> getUsageForRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final List<UsageInfo> infos = await UsageStats.queryUsageStats(
        startDate,
        endDate,
      );

      final Map<String, Duration> usageMap = {
        instagramPackage: Duration.zero,
        xPackage: Duration.zero,
        youtubePackage: Duration.zero,
      };

      for (var info in infos) {
        if (usageMap.containsKey(info.packageName)) {
          final duration = Duration(milliseconds: int.parse(info.totalTimeInForeground ?? '0'));
          usageMap[info.packageName!] = duration;
        }
      }

      return usageMap;
    } catch (e) {
      print('Error getting usage for range: $e');
      return {
        instagramPackage: Duration.zero,
        xPackage: Duration.zero,
        youtubePackage: Duration.zero,
      };
    }
  }

  // Format duration to readable string (e.g., "2h 30m" or "45m" or "30s")
  static String formatDuration(Duration duration) {
    if (duration.inSeconds < 60) {
      return '${duration.inSeconds}s';
    } else if (duration.inMinutes < 60) {
      return '${duration.inMinutes}m';
    } else {
      final hours = duration.inHours;
      final minutes = duration.inMinutes % 60;
      if (minutes > 0) {
        return '${hours}h ${minutes}m';
      } else {
        return '${hours}h';
      }
    }
  }

  // Get total usage across all monitored apps
  static Duration getTotalUsage(Map<String, Duration> usageMap) {
    return usageMap.values.fold(
      Duration.zero,
      (total, duration) => total + duration,
    );
  }

  // Check if app is installed
  static Future<bool> isAppInstalled(String packageName) async {
    try {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      
      final List<UsageInfo> infos = await UsageStats.queryUsageStats(
        yesterday,
        now,
      );

      return infos.any((info) => info.packageName == packageName);
    } catch (e) {
      print('Error checking if app is installed: $e');
      return false;
    }
  }

  // Get app name from package name
  static String getAppName(String packageName) {
    switch (packageName) {
      case instagramPackage:
        return 'Instagram';
      case xPackage:
        return 'X (Twitter)';
      case youtubePackage:
        return 'YouTube';
      default:
        return packageName;
    }
  }
}
