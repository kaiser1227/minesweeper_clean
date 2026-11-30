import 'dart:async';
import 'dart:math';
import 'board_generator.dart';
import 'versus_manager.dart';

enum AIBotTier {
  turtle(name: '거북이 봇', avatar: '🐢', intervalMs: 1200, detonateRisk: 0.12),
  rabbit(name: '토끼 봇', avatar: '🐇', intervalMs: 700, detonateRisk: 0.05),
  cheetah(name: '치타 봇', avatar: '🐆', intervalMs: 350, detonateRisk: 0.01),
  alphago(name: '알파고 봇', avatar: '⚡', intervalMs: 190, detonateRisk: 0.0);

  final String name;
  final String avatar;
  final int intervalMs;
  final double detonateRisk;

  const AIBotTier({
    required this.name,
    required this.avatar,
    required this.intervalMs,
    required this.detonateRisk,
  });
}

class VersusAIBot {
  final AIBotTier tier;
  final Difficulty difficulty;
  final Random _rand = Random();

  Timer? _botTimer;
  int _revealedCount = 0;
  late int _totalSafe;
  bool _isDetonated = false;
  int _elapsedSeconds = 0;

  VersusAIBot({
    required this.tier,
    required this.difficulty,
  }) {
    _totalSafe = (difficulty.rows * difficulty.cols) - difficulty.mines;
  }

  void start() {
    _botTimer?.cancel();
    _revealedCount = 0;
    _isDetonated = false;
    _elapsedSeconds = 0;

    // Timer tick for AI progression
    _botTimer = Timer.periodic(Duration(milliseconds: tier.intervalMs), (timer) {
      if (_isDetonated || _revealedCount >= _totalSafe) {
        timer.cancel();
        return;
      }

      _elapsedSeconds += (tier.intervalMs ~/ 1000);

      // Random chance to detonate (only if risk > 0 and after some progress)
      if (tier.detonateRisk > 0 &&
          _revealedCount > (_totalSafe * 0.4) &&
          _rand.nextDouble() < tier.detonateRisk) {
        _isDetonated = true;
        timer.cancel();
        VersusManager().updateOpponentProgress(
          revealedCount: _revealedCount,
          isDetonated: true,
        );
        return;
      }

      // Safe step progression: 1 to 4 tiles opened
      final burst = 1 + _rand.nextInt(3);
      _revealedCount = (_revealedCount + burst).clamp(0, _totalSafe);

      final isFinished = _revealedCount >= _totalSafe;
      VersusManager().updateOpponentProgress(
        revealedCount: _revealedCount,
        isDetonated: false,
        finishTimeSeconds: isFinished ? _elapsedSeconds : null,
      );

      // Random emote from bot for fun!
      if (_rand.nextDouble() < 0.15) {
        final emotes = ['😎', '🔥', '😱', '💪', '⚡'];
        VersusManager().sendEmote(emotes[_rand.nextInt(emotes.length)]);
      }

      if (isFinished) {
        timer.cancel();
      }
    });
  }

  void stop() {
    _botTimer?.cancel();
    _botTimer = null;
  }
}
