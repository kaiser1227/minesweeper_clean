import 'package:flutter_test/flutter_test.dart';
import 'package:minesweeper_clean/engine/board_generator.dart';
import 'package:minesweeper_clean/engine/versus_ai_bot.dart';
import 'package:minesweeper_clean/engine/versus_manager.dart';

void main() {
  group('VersusManager & DeepLink Tests', () {
    test('generateRoomCode produces MS-xxxx format', () {
      final code = VersusManager.generateRoomCode();
      expect(code.startsWith('MS-'), isTrue);
      expect(code.length, 7);
      final numPart = int.tryParse(code.substring(3));
      expect(numPart, isNotNull);
      expect(numPart! >= 1000 && numPart <= 9999, isTrue);
    });

    test('generateInviteText and parseDeepLink roundtrip', () {
      final mgr = VersusManager();
      mgr.initSession(
        difficulty: Difficulty.intermediate,
        seed: 777888,
        isHost: true,
        roomCode: 'MS-5678',
      );

      final inviteText = mgr.generateInviteText();
      expect(inviteText.contains('MS-5678'), isTrue);
      expect(inviteText.contains('minesweeper://battle?code=MS-5678&diff=intermediate&seed=777888'), isTrue);

      const deepLink = 'minesweeper://battle?code=MS-5678&diff=intermediate&seed=777888';
      final parsed = VersusManager.parseDeepLink(deepLink);

      expect(parsed, isNotNull);
      expect(parsed!['code'], 'MS-5678');
      expect(parsed['difficulty'], Difficulty.intermediate);
      expect(parsed['seed'], 777888);
    });

    test('parseDeepLink handles invalid formats safely', () {
      expect(VersusManager.parseDeepLink('invalid_link'), isNull);
      expect(VersusManager.parseDeepLink('https://google.com'), isNull);
      expect(VersusManager.parseDeepLink('minesweeper://wrong_host?code=123'), isNull);
    });

    test('Local player wins when revealing all safe cells', () {
      final mgr = VersusManager();
      mgr.initSession(
        difficulty: Difficulty.beginner, // 9x9, 10 mines => 71 safe cells
        seed: 12345,
        isHost: true,
      );

      expect(mgr.myPlayer.totalSafeCells, 71);
      expect(mgr.myPlayer.progressPercentage, 0.0);

      mgr.updateMyProgress(revealedCount: 35, isDetonated: false);
      expect(mgr.myPlayer.revealedCount, 35);
      expect((mgr.myPlayer.progressPercentage * 100).toInt(), 49);

      mgr.updateMyProgress(revealedCount: 71, isDetonated: false);
      expect(mgr.status, VersusStatus.won);
    });

    test('Local player loses immediately upon detonating a mine', () {
      final mgr = VersusManager();
      mgr.initSession(
        difficulty: Difficulty.beginner,
        seed: 12345,
        isHost: true,
      );

      mgr.updateMyProgress(revealedCount: 10, isDetonated: true);
      expect(mgr.status, VersusStatus.lost);
      expect(mgr.myPlayer.isDetonated, isTrue);
    });

    test('Opponent detonating results in automatic local victory', () {
      final mgr = VersusManager();
      mgr.initSession(
        difficulty: Difficulty.beginner,
        seed: 12345,
        isHost: true,
      );

      mgr.updateOpponentProgress(revealedCount: 20, isDetonated: true);
      expect(mgr.status, VersusStatus.won);
      expect(mgr.opponentPlayer.isDetonated, isTrue);
    });

    test('Opponent finishing first results in local defeat', () {
      final mgr = VersusManager();
      mgr.initSession(
        difficulty: Difficulty.beginner,
        seed: 12345,
        isHost: true,
      );

      mgr.updateOpponentProgress(revealedCount: 71, isDetonated: false);
      expect(mgr.status, VersusStatus.lost);
    });
  });

  group('VersusAIBot Tests', () {
    test('AIBot tier attributes are correctly configured', () {
      expect(AIBotTier.turtle.intervalMs, 1200);
      expect(AIBotTier.turtle.detonateRisk > 0, isTrue);

      expect(AIBotTier.alphago.intervalMs, 190);
      expect(AIBotTier.alphago.detonateRisk, 0.0);
    });

    test('AIBot lifecycle start and stop works cleanly', () {
      final bot = VersusAIBot(
        tier: AIBotTier.rabbit,
        difficulty: Difficulty.beginner,
      );

      bot.start();
      bot.stop();
      // Should not throw or crash
      expect(true, isTrue);
    });
  });
}
