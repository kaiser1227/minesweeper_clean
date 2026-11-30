import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/localization.dart';
import '../core/preferences_manager.dart';
import '../core/theme_manager.dart';
import '../engine/daily_challenge_manager.dart';

class DailyChallengeDialog extends StatelessWidget {
  final AppTheme theme;
  final PreferencesManager prefs;
  final VoidCallback onStartTodayChallenge;

  const DailyChallengeDialog({
    super.key,
    required this.theme,
    required this.prefs,
    required this.onStartTodayChallenge,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(Localizations.localeOf(context));
    final today = DailyChallengeManager.getTodayChallenge(prefs);
    final currentStreak = DailyChallengeManager.getCurrentStreak(prefs);
    final bestStreak = DailyChallengeManager.getBestStreak(prefs);

    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final firstWeekday = DateTime(now.year, now.month, 1).weekday; // 1: Mon .. 7: Sun

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(22.0),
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
                  color: theme.tileUnrevealedBorder.withOpacity(0.6),
                  width: 1.5,
                ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_month_rounded,
                          color: theme.iconActive, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        loc.t('daily_challenge_title'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: theme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    color: theme.textSecondary,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Streak Banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: theme.iconActive.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.iconActive.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStreakItem(
                      icon: '🔥',
                      label: loc.t('current_streak'),
                      value: '$currentStreak${loc.t('days_suffix')}',
                      theme: theme,
                    ),
                    Container(
                      width: 1,
                      height: 36,
                      color: theme.iconActive.withOpacity(0.2),
                    ),
                    _buildStreakItem(
                      icon: '👑',
                      label: loc.t('best_streak'),
                      value: '$bestStreak${loc.t('days_suffix')}',
                      theme: theme,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Calendar Month View Title
              Text(
                '${now.year}.${now.month.toString().padLeft(2, '0')}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: theme.textPrimary,
                ),
              ),
              const SizedBox(height: 10),

              // Calendar Grid (7 columns: Mon to Sun)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                  childAspectRatio: 1.0,
                ),
                itemCount: (firstWeekday - 1) + daysInMonth,
                itemBuilder: (context, index) {
                  if (index < firstWeekday - 1) {
                    return const SizedBox.shrink();
                  }
                  final day = index - (firstWeekday - 1) + 1;
                  final dateStr =
                      '${now.year}-${now.month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
                  final isDone = DailyChallengeManager.isDateCompleted(prefs, dateStr);
                  final isToday = day == now.day;

                  return Container(
                    decoration: BoxDecoration(
                      color: isDone
                          ? theme.hintSafePulse.withOpacity(0.2)
                          : isToday
                              ? theme.iconActive.withOpacity(0.15)
                              : theme.tileUnrevealed.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isToday
                            ? theme.iconActive
                            : isDone
                                ? theme.hintSafePulse
                                : theme.tileUnrevealedBorder.withOpacity(0.3),
                        width: isToday ? 2.0 : 1.0,
                      ),
                    ),
                    child: Center(
                      child: isDone
                          ? const Text('🏆', style: TextStyle(fontSize: 14))
                          : Text(
                              '$day',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isToday ? FontWeight.w900 : FontWeight.w600,
                                color: isToday ? theme.iconActive : theme.textSecondary,
                              ),
                            ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // Action Button: Start or Share
              if (!today.isCompleted)
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onStartTodayChallenge();
                    },
                    icon: const Icon(Icons.play_arrow_rounded, size: 22),
                    label: Text(
                      '${loc.t('play_today_puzzle')} (${loc.t(today.difficulty.nameKey)})',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.iconActive,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final text = DailyChallengeManager.generateShareText(
                            date: today.date,
                            timeSeconds: today.timeSeconds ?? 0,
                            streak: currentStreak,
                          );
                          Clipboard.setData(ClipboardData(text: text));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(loc.t('copied_to_clipboard')),
                              duration: const Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        icon: const Icon(Icons.share_rounded, size: 18),
                        label: Text(
                          loc.t('share_result'),
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.hintSafePulse,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onStartTodayChallenge();
                      },
                      child: Text(
                        loc.t('play_again'),
                        style: TextStyle(
                          color: theme.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStreakItem({
    required String icon,
    required String label,
    required String value,
    required AppTheme theme,
  }) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: theme.textPrimary,
          ),
        ),
      ],
    );
  }
}
