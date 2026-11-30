import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/localization.dart';
import '../core/theme_manager.dart';
import 'confetti_overlay.dart';

class VersusResultDialog extends StatelessWidget {
  final AppTheme theme;
  final bool isVictory;
  final int timeSeconds;
  final String opponentName;
  final String opponentAvatar;
  final double opponentProgressPercentage;
  final bool opponentDetonated;
  final VoidCallback onRematch;
  final VoidCallback onClose;

  const VersusResultDialog({
    super.key,
    required this.theme,
    required this.isVictory,
    required this.timeSeconds,
    required this.opponentName,
    required this.opponentAvatar,
    required this.opponentProgressPercentage,
    required this.opponentDetonated,
    required this.onRematch,
    required this.onClose,
  });

  String _formatTime(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _shareResult(BuildContext context, AppLocalizations loc) {
    final resultStr = isVictory ? '🏆 승리!' : '💥 패배...';
    final oppStatus = opponentDetonated
        ? '폭사 💥'
        : '${(opponentProgressPercentage * 100).toInt()}% 완료';

    final text = '''
💣 [지뢰찾기 노게스 1:1 대결 결과] ⚔️
결과: $resultStr
내 기록: ${_formatTime(timeSeconds)}
상대방($opponentAvatar $opponentName): $oppStatus

👉 지뢰찾기 노게스에서 지금 도전장을 보내보세요!
''';

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(loc.t('versus_result_copied')),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(Localizations.localeOf(context));
    final oppPct = (opponentProgressPercentage * 100).toInt();

    Widget dialogContent = Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: theme.cardBackground,
          borderRadius: BorderRadius.circular(theme.isWin95 ? 0.0 : 24.0),
          border: theme.isWin95
              ? const Border(
                  top: BorderSide(color: Color(0xFFFFFFFF), width: 3),
                  left: BorderSide(color: Color(0xFFFFFFFF), width: 3),
                  bottom: BorderSide(color: Color(0xFF808080), width: 3),
                  right: BorderSide(color: Color(0xFF808080), width: 3),
                )
              : Border.all(
                  color: isVictory
                      ? theme.hintSafePulse.withOpacity(0.5)
                      : const Color(0xFFEF4444).withOpacity(0.5),
                  width: 1.5,
                ),
          boxShadow: [
            BoxShadow(
              color: isVictory
                  ? theme.hintSafePulse.withOpacity(0.3)
                  : const Color(0xFFEF4444).withOpacity(0.25),
              blurRadius: 28,
              spreadRadius: 3,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(14.0),
              decoration: BoxDecoration(
                color: theme.isWin95
                    ? const Color(0xFFC0C0C0)
                    : (isVictory
                        ? theme.hintSafePulse.withOpacity(0.15)
                        : const Color(0xFFEF4444).withOpacity(0.15)),
                shape: BoxShape.circle,
                border: theme.isWin95
                    ? Border.all(color: Colors.black, width: 2)
                    : null,
              ),
              child: Text(
                isVictory ? '🏆' : '💥',
                style: const TextStyle(fontSize: 46),
              ),
            ),
            const SizedBox(height: 14),

            // Title
            Text(
              isVictory ? loc.t('versus_won') : loc.t('versus_lost'),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: theme.textPrimary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),

            // Opponent status banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: theme.tileUnrevealed.withOpacity(0.4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(opponentAvatar, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(
                    opponentDetonated
                        ? '$opponentName ${loc.t('versus_opp_detonated')}'
                        : '$opponentName: $oppPct% ${loc.t('versus_opp_completed')}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: opponentDetonated
                          ? const Color(0xFFEF4444)
                          : theme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Time Display
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.timer_outlined, size: 22, color: theme.textSecondary),
                const SizedBox(width: 8),
                Text(
                  _formatTime(timeSeconds),
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: theme.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Share / Copy button
            OutlinedButton.icon(
              onPressed: () => _shareResult(context, loc),
              icon: const Icon(Icons.share_rounded, size: 16),
              label: Text(
                loc.t('versus_share_result'),
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.iconActive,
                side: BorderSide(color: theme.iconActive.withOpacity(0.5)),
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Action Buttons (Close / Rematch)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onClose,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.textSecondary,
                      side: BorderSide(color: theme.tileUnrevealedBorder),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      loc.t('close'),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onRematch,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isVictory
                          ? theme.hintSafePulse
                          : const Color(0xFFEF4444),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.replay_rounded, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          loc.t('versus_rematch'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (isVictory) {
      return ConfettiOverlay(
        isPlaying: true,
        child: dialogContent,
      );
    }

    return dialogContent;
  }
}
