import 'package:flutter/material.dart';
import '../core/localization.dart';
import '../core/preferences_manager.dart';
import '../core/theme_manager.dart';
import '../engine/campaign_manager.dart';

class CampaignDialog extends StatefulWidget {
  final AppTheme theme;
  final PreferencesManager prefs;
  final Function(CampaignStage stage) onSelectStage;

  const CampaignDialog({
    super.key,
    required this.theme,
    required this.prefs,
    required this.onSelectStage,
  });

  @override
  State<CampaignDialog> createState() => _CampaignDialogState();
}

class _CampaignDialogState extends State<CampaignDialog> {
  int _currentChapter = 0; // 0 to 9 (10 chapters of 10 stages each)

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final loc = AppLocalizations(Localizations.localeOf(context));
    final totalStars = CampaignManager.getTotalStars(widget.prefs);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(20.0),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Header: Title & Total Stars
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.explore_rounded,
                        color: theme.iconActive, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      loc.t('campaign_title'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: theme.textPrimary,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFF59E0B).withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('⭐', style: TextStyle(fontSize: 13)),
                      const SizedBox(width: 4),
                      Text(
                        '$totalStars / 300',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFF59E0B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Chapter Switcher Tabs (Chapter 1 to 10)
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 10,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final isSelected = _currentChapter == idx;
                  final startStage = idx * 10 + 1;
                  final endStage = (idx + 1) * 10;

                  return InkWell(
                    onTap: () {
                      setState(() {
                        _currentChapter = idx;
                      });
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.iconActive
                            : theme.tileUnrevealed.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? theme.iconActive
                              : theme.tileUnrevealedBorder.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        'Lv.$startStage~$endStage',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w900 : FontWeight.w600,
                          color: isSelected ? Colors.white : theme.textSecondary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // 10 Stages Grid for selected chapter
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 8,
                mainAxisSpacing: 10,
                childAspectRatio: 0.78,
              ),
              itemCount: 10,
              itemBuilder: (context, idx) {
                final stageNum = (_currentChapter * 10) + idx + 1;
                final stage = CampaignManager.getStage(stageNum);
                final stars = CampaignManager.getStarsForStage(widget.prefs, stageNum);
                final isUnlocked = CampaignManager.isStageUnlocked(widget.prefs, stageNum);

                return InkWell(
                  onTap: isUnlocked
                      ? () {
                          Navigator.of(context).pop();
                          widget.onSelectStage(stage);
                        }
                      : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isUnlocked
                          ? (stars > 0
                              ? theme.iconActive.withOpacity(0.12)
                              : theme.cardBackground)
                          : theme.tileUnrevealed.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isUnlocked
                            ? (stars > 0
                                ? theme.iconActive.withOpacity(0.5)
                                : theme.tileUnrevealedBorder)
                            : theme.tileUnrevealedBorder.withOpacity(0.2),
                        width: isUnlocked ? 1.5 : 1.0,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!isUnlocked)
                          Icon(Icons.lock_rounded,
                              size: 20, color: theme.textSecondary.withOpacity(0.5))
                        else ...[
                          Text(
                            '$stageNum',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: theme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${stage.cols}x${stage.rows}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: theme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Star row
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(3, (starIdx) {
                              return Text(
                                starIdx < stars ? '⭐' : '☆',
                                style: TextStyle(
                                  fontSize: 8,
                                  color: starIdx < stars
                                      ? const Color(0xFFF59E0B)
                                      : theme.textSecondary.withOpacity(0.4),
                                ),
                              );
                            }),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),

            // Close button
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                loc.t('close'),
                style: TextStyle(
                  color: theme.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
