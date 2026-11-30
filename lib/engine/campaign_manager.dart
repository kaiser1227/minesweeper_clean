import '../core/preferences_manager.dart';

class CampaignStage {
  final int number;
  final int rows;
  final int cols;
  final int mines;
  final int targetTimeSeconds;

  const CampaignStage({
    required this.number,
    required this.rows,
    required this.cols,
    required this.mines,
    required this.targetTimeSeconds,
  });

  int get seed => 100000 + number * 7919;
}

class CampaignManager {
  static const int totalStages = 100;

  /// Generate configuration for all 100 stages procedurally with smooth difficulty curve
  static CampaignStage getStage(int stageNumber) {
    assert(stageNumber >= 1 && stageNumber <= totalStages);

    int rows;
    int cols;
    int mines;
    int targetTime;

    if (stageNumber <= 5) {
      // Warm up: 4x4 ~ 5x5
      rows = 4;
      cols = 4;
      mines = 1 + (stageNumber ~/ 3);
      targetTime = 20;
    } else if (stageNumber <= 15) {
      // Novice: 5x5 ~ 6x6
      rows = 5;
      cols = 5;
      mines = 3 + ((stageNumber - 5) ~/ 3);
      targetTime = 40;
    } else if (stageNumber <= 30) {
      // Beginner: 7x7 ~ 9x9
      rows = 7 + ((stageNumber - 15) ~/ 8);
      cols = rows;
      mines = 6 + (stageNumber - 15) ~/ 2;
      targetTime = 70;
    } else if (stageNumber <= 50) {
      // Intermediate: 10x10 ~ 12x12
      rows = 9 + ((stageNumber - 30) ~/ 10);
      cols = rows;
      mines = 12 + (stageNumber - 30);
      targetTime = 120;
    } else if (stageNumber <= 75) {
      // Advanced: 13x13 ~ 15x15
      rows = 12 + ((stageNumber - 50) ~/ 12);
      cols = rows;
      mines = 24 + (stageNumber - 50);
      targetTime = 180;
    } else if (stageNumber <= 90) {
      // Expert square: 16x16
      rows = 16;
      cols = 16;
      mines = 36 + (stageNumber - 75);
      targetTime = 240;
    } else {
      // Master: 16x20 ~ 16x30
      rows = 16;
      cols = 20 + ((stageNumber - 90) * 1);
      mines = 50 + ((stageNumber - 90) * 5);
      targetTime = 360;
    }

    return CampaignStage(
      number: stageNumber,
      rows: rows,
      cols: cols,
      mines: mines,
      targetTimeSeconds: targetTime,
    );
  }

  static int getStarsForStage(PreferencesManager prefs, int stageNumber) {
    return prefs.getInt('campaign_stars_$stageNumber') ?? 0;
  }

  static int getTotalStars(PreferencesManager prefs) {
    int total = 0;
    for (int i = 1; i <= totalStages; i++) {
      total += getStarsForStage(prefs, i);
    }
    return total;
  }

  static bool isStageUnlocked(PreferencesManager prefs, int stageNumber) {
    if (stageNumber == 1) return true;
    final prevStars = getStarsForStage(prefs, stageNumber - 1);
    return prevStars > 0;
  }

  static Future<int> recordStageCompletion(
    PreferencesManager prefs, {
    required int stageNumber,
    required int timeSeconds,
    required bool usedHints,
  }) async {
    final stage = getStage(stageNumber);

    // 1 star: Cleared
    int stars = 1;
    // 2 stars: No hints used
    if (!usedHints) {
      stars++;
    }
    // 3 stars: Within target time
    if (timeSeconds <= stage.targetTimeSeconds) {
      stars++;
    }

    final prevStars = getStarsForStage(prefs, stageNumber);
    if (stars > prevStars) {
      await prefs.setInt('campaign_stars_$stageNumber', stars);
    }
    return stars > prevStars ? stars : prevStars;
  }
}
