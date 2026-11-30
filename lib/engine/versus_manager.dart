import 'dart:async';
import 'dart:math';
import 'board_generator.dart';

enum VersusStatus {
  idle,
  waitingForOpponent,
  connecting,
  inGame,
  won,
  lost,
  opponentDisconnected,
}

class VersusPlayer {
  final String name;
  final String avatar;
  int revealedCount;
  int totalSafeCells;
  bool isDetonated;
  int? finishTimeSeconds;

  VersusPlayer({
    required this.name,
    required this.avatar,
    this.revealedCount = 0,
    required this.totalSafeCells,
    this.isDetonated = false,
    this.finishTimeSeconds,
  });

  double get progressPercentage => totalSafeCells > 0
      ? (revealedCount / totalSafeCells).clamp(0.0, 1.0)
      : 0.0;
}

class VersusManager {
  static final VersusManager _instance = VersusManager._internal();
  factory VersusManager() => _instance;
  VersusManager._internal();

  VersusStatus status = VersusStatus.idle;
  String? currentRoomCode;
  Difficulty currentDifficulty = Difficulty.beginner;
  int currentSeed = 0;
  bool isHost = false;

  late VersusPlayer myPlayer;
  late VersusPlayer opponentPlayer;

  // Stream for UI updates
  final StreamController<void> _stateController = StreamController<void>.broadcast();
  Stream<void> get onStateChanged => _stateController.stream;

  // Emote stream for flying emojis
  final StreamController<String> _emoteController = StreamController<String>.broadcast();
  Stream<String> get onEmoteReceived => _emoteController.stream;

  Timer? _heartbeatTimer;

  void initSession({
    required Difficulty difficulty,
    required int seed,
    required bool isHost,
    String? roomCode,
    String opponentName = '도전자',
    String opponentAvatar = '🦹',
  }) {
    currentDifficulty = difficulty;
    currentSeed = seed;
    this.isHost = isHost;
    currentRoomCode = roomCode ?? generateRoomCode();
    status = isHost ? VersusStatus.waitingForOpponent : VersusStatus.inGame;

    final totalSafe = (difficulty.rows * difficulty.cols) - difficulty.mines;

    myPlayer = VersusPlayer(
      name: '나',
      avatar: '😎',
      totalSafeCells: totalSafe,
    );

    opponentPlayer = VersusPlayer(
      name: opponentName,
      avatar: opponentAvatar,
      totalSafeCells: totalSafe,
    );

    _stateController.add(null);
  }

  static String generateRoomCode() {
    final rand = Random();
    final num = 1000 + rand.nextInt(9000);
    return 'MS-$num';
  }

  /// Generate shareable invite text and deep link for KakaoTalk/SMS
  String generateInviteText() {
    final diffKey = currentDifficulty.name;
    final link =
        'minesweeper://battle?code=$currentRoomCode&diff=$diffKey&seed=$currentSeed';

    return '''
💣 [지뢰찾기 노게스] 1:1 실시간 스피드 배틀 도전장! ⚔️
대결 코드: $currentRoomCode (${currentDifficulty.cols}x${currentDifficulty.rows} 판)

👇 아래 링크를 탭하여 즉시 대결에 참여하세요!
$link

(앱 내 '1:1 대결' 메뉴에서 코드 '$currentRoomCode'를 입력하셔도 됩니다)
''';
  }

  /// Parse deep link parameters (minesweeper://battle?code=...&diff=...&seed=...)
  static Map<String, dynamic>? parseDeepLink(String uriString) {
    try {
      final uri = Uri.parse(uriString);
      if (uri.scheme == 'minesweeper' && uri.host == 'battle') {
        final code = uri.queryParameters['code'];
        final diffStr = uri.queryParameters['diff'];
        final seedStr = uri.queryParameters['seed'];

        if (code != null && diffStr != null && seedStr != null) {
          final diff = Difficulty.values.firstWhere(
            (d) => d.name == diffStr,
            orElse: () => Difficulty.beginner,
          );
          final seed = int.tryParse(seedStr) ?? 12345;
          return {
            'code': code,
            'difficulty': diff,
            'seed': seed,
          };
        }
      }
    } catch (_) {}
    return null;
  }

  /// Update local player progress and broadcast to peer
  void updateMyProgress({
    required int revealedCount,
    required bool isDetonated,
    int? finishTimeSeconds,
  }) {
    myPlayer.revealedCount = revealedCount;
    myPlayer.isDetonated = isDetonated;
    myPlayer.finishTimeSeconds = finishTimeSeconds;

    if (isDetonated) {
      status = VersusStatus.lost;
    } else if (revealedCount >= myPlayer.totalSafeCells) {
      status = VersusStatus.won;
    }

    _stateController.add(null);
  }

  /// Update opponent progress received from network / AI bot
  void updateOpponentProgress({
    required int revealedCount,
    required bool isDetonated,
    int? finishTimeSeconds,
  }) {
    opponentPlayer.revealedCount = revealedCount;
    opponentPlayer.isDetonated = isDetonated;
    opponentPlayer.finishTimeSeconds = finishTimeSeconds;

    if (isDetonated) {
      // Opponent detonated! I automatically win!
      if (status != VersusStatus.lost) {
        status = VersusStatus.won;
      }
    } else if (revealedCount >= opponentPlayer.totalSafeCells) {
      // Opponent finished first!
      if (status != VersusStatus.won) {
        status = VersusStatus.lost;
      }
    }

    _stateController.add(null);
  }

  /// Send quick emote to opponent
  void sendEmote(String emoji) {
    // In local or network, broadcast
    _emoteController.add(emoji);
  }

  void endSession() {
    _heartbeatTimer?.cancel();
    status = VersusStatus.idle;
    _stateController.add(null);
  }

  void dispose() {
    _heartbeatTimer?.cancel();
    _stateController.close();
    _emoteController.close();
  }
}
