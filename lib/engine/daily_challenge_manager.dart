import 'board_generator.dart';
import '../core/preferences_manager.dart';

class DailyChallengeInfo {
  final DateTime date;
  final Difficulty difficulty;
  final int seed;
  final bool isCompleted;
  final int? timeSeconds;

  DailyChallengeInfo({
    required this.date,
    required this.difficulty,
    required this.seed,
    required this.isCompleted,
    this.timeSeconds,
  });

  String get dateString =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

class DailyChallengeManager {
  static const _keyCompletedDates = 'daily_completed_dates';
  static const _keyCurrentStreak = 'daily_current_streak';
  static const _keyBestStreak = 'daily_best_streak';
  static const _keyLastCompletedDate = 'daily_last_completed_date';

  static String formatDate(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  static int getSeedForDate(DateTime dt) {
    return dt.year * 10000 + dt.month * 100 + dt.day;
  }

  static Difficulty getDifficultyForDate(DateTime dt) {
    // Mon-Wed: Beginner, Thu-Fri: Intermediate, Sat-Sun: Expert
    final weekday = dt.weekday; // 1: Mon, 7: Sun
    if (weekday <= 3) {
      return Difficulty.beginner;
    } else if (weekday <= 5) {
      return Difficulty.intermediate;
    } else {
      return Difficulty.expert;
    }
  }

  static DailyChallengeInfo getTodayChallenge(PreferencesManager prefs) {
    final now = DateTime.now();
    final dateStr = formatDate(now);
    final completed = isDateCompleted(prefs, dateStr);
    final time = getCompletedTime(prefs, dateStr);

    return DailyChallengeInfo(
      date: now,
      difficulty: getDifficultyForDate(now),
      seed: getSeedForDate(now),
      isCompleted: completed,
      timeSeconds: time,
    );
  }

  static bool isDateCompleted(PreferencesManager prefs, String dateStr) {
    final list = prefs.getStringList(_keyCompletedDates) ?? [];
    return list.contains(dateStr);
  }

  static int? getCompletedTime(PreferencesManager prefs, String dateStr) {
    return prefs.getInt('daily_time_$dateStr');
  }

  static int getCurrentStreak(PreferencesManager prefs) {
    return prefs.getInt(_keyCurrentStreak) ?? 0;
  }

  static int getBestStreak(PreferencesManager prefs) {
    return prefs.getInt(_keyBestStreak) ?? 0;
  }

  static Future<void> recordCompletion(
    PreferencesManager prefs, {
    required DateTime date,
    required int timeSeconds,
  }) async {
    final dateStr = formatDate(date);
    final list = prefs.getStringList(_keyCompletedDates) ?? [];
    if (!list.contains(dateStr)) {
      list.add(dateStr);
      await prefs.setStringList(_keyCompletedDates, list);
    }
    await prefs.setInt('daily_time_$dateStr', timeSeconds);

    // Update streak
    final lastDateStr = prefs.getString(_keyLastCompletedDate);
    int currentStreak = prefs.getInt(_keyCurrentStreak) ?? 0;
    int bestStreak = prefs.getInt(_keyBestStreak) ?? 0;

    if (lastDateStr != null) {
      final lastDate = DateTime.tryParse(lastDateStr);
      if (lastDate != null) {
        final diff = date.difference(DateTime(lastDate.year, lastDate.month, lastDate.day)).inDays;
        if (diff == 1) {
          currentStreak++;
        } else if (diff == 0) {
          // Already today, keep streak
        } else {
          currentStreak = 1;
        }
      } else {
        currentStreak = 1;
      }
    } else {
      currentStreak = 1;
    }

    if (currentStreak > bestStreak) {
      bestStreak = currentStreak;
    }

    await prefs.setInt(_keyCurrentStreak, currentStreak);
    await prefs.setInt(_keyBestStreak, bestStreak);
    await prefs.setString(_keyLastCompletedDate, dateStr);
  }

  static String generateShareText({
    required DateTime date,
    required int timeSeconds,
    required int streak,
  }) {
    final m = timeSeconds ~/ 60;
    final s = timeSeconds % 60;
    final timeStr =
        '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';

    return '''
💣 지뢰찾기: 노게스 클린 에디션
📅 ${formatDate(date)} 오늘의 퍼즐 클리어!
⏱️ 기록: $timeStr
🔥 연속 성공: $streak일째 달성!
✨ 100% 무추측 논리 퍼즐
''';
  }
}
