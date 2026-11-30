import 'package:flutter_test/flutter_test.dart';
import 'package:minesweeper_clean/core/preferences_manager.dart';
import 'package:minesweeper_clean/core/theme_manager.dart';
import 'package:minesweeper_clean/engine/board_generator.dart';
import 'package:minesweeper_clean/engine/campaign_manager.dart';
import 'package:minesweeper_clean/engine/daily_challenge_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PreferencesManager prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = PreferencesManager();
    await prefs.init();
  });

  group('Daily Challenge Manager Tests', () {
    test('Daily challenge seed and difficulty are deterministic', () {
      final monday = DateTime(2026, 11, 23); // Monday
      final saturday = DateTime(2026, 11, 28); // Saturday

      final seedMon = DailyChallengeManager.getSeedForDate(monday);
      final diffMon = DailyChallengeManager.getDifficultyForDate(monday);
      final diffSat = DailyChallengeManager.getDifficultyForDate(saturday);

      expect(seedMon, 20261123);
      expect(diffMon, Difficulty.beginner);
      expect(diffSat, Difficulty.expert);
    });

    test('Records daily completion and updates streaks', () async {
      final day1 = DateTime(2026, 11, 23);
      final day2 = DateTime(2026, 11, 24);

      expect(DailyChallengeManager.isDateCompleted(prefs, '2026-11-23'), isFalse);

      // Complete day 1
      await DailyChallengeManager.recordCompletion(
        prefs,
        date: day1,
        timeSeconds: 45,
      );
      expect(DailyChallengeManager.isDateCompleted(prefs, '2026-11-23'), isTrue);
      expect(DailyChallengeManager.getCurrentStreak(prefs), 1);
      expect(DailyChallengeManager.getBestStreak(prefs), 1);

      // Complete day 2 (consecutive)
      await DailyChallengeManager.recordCompletion(
        prefs,
        date: day2,
        timeSeconds: 52,
      );
      expect(DailyChallengeManager.getCurrentStreak(prefs), 2);
      expect(DailyChallengeManager.getBestStreak(prefs), 2);

      // Verify share text format
      final text = DailyChallengeManager.generateShareText(
        date: day2,
        timeSeconds: 52,
        streak: 2,
      );
      expect(text, contains('2026-11-24'));
      expect(text, contains('00:52'));
      expect(text, contains('2일째'));
    });
  });

  group('Campaign 100-Stage Manager Tests', () {
    test('Generates valid parameters for all 100 stages', () {
      for (int i = 1; i <= 100; i++) {
        final stage = CampaignManager.getStage(i);
        expect(stage.number, i);
        expect(stage.rows, greaterThanOrEqualTo(4));
        expect(stage.cols, greaterThanOrEqualTo(4));
        expect(stage.mines, greaterThanOrEqualTo(1));
        expect(stage.mines, lessThan(stage.rows * stage.cols));
        expect(stage.targetTimeSeconds, greaterThan(0));
      }

      // Check first stage (Warm up)
      final stage1 = CampaignManager.getStage(1);
      expect(stage1.rows, 4);
      expect(stage1.cols, 4);
      expect(stage1.mines, 1);

      // Check boss stage 100 (Master)
      final stage100 = CampaignManager.getStage(100);
      expect(stage100.rows, 16);
      expect(stage100.cols, 30);
      expect(stage100.mines, 100);
    });

    test('Stage unlock and star rating progression', () async {
      // Stage 1 is always unlocked
      expect(CampaignManager.isStageUnlocked(prefs, 1), isTrue);
      expect(CampaignManager.isStageUnlocked(prefs, 2), isFalse);

      // Complete stage 1 with 3 stars (no hints, under target time)
      final stars = await CampaignManager.recordStageCompletion(
        prefs,
        stageNumber: 1,
        timeSeconds: 10,
        usedHints: false,
      );
      expect(stars, 3);
      expect(CampaignManager.getStarsForStage(prefs, 1), 3);
      expect(CampaignManager.getTotalStars(prefs), 3);

      // Stage 2 is now unlocked
      expect(CampaignManager.isStageUnlocked(prefs, 2), isTrue);
    });
  });

  group('Theme Manager Tests', () {
    test('Supports all 4 theme modes with unique visuals', () {
      for (final mode in AppThemeMode.values) {
        final theme = AppTheme(mode);
        expect(theme.scaffoldBackground, isNotNull);
        expect(theme.cardBackground, isNotNull);
        expect(theme.nameKey, isNotEmpty);
        expect(theme.toThemeData(), isNotNull);
      }

      const win95 = AppTheme(AppThemeMode.win95Classic);
      expect(win95.isWin95, isTrue);

      const garden = AppTheme(AppThemeMode.gardenNature);
      expect(garden.isGarden, isTrue);
    });
  });
}
