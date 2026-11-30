import 'package:flutter/material.dart';
import '../core/localization.dart';
import '../core/theme_manager.dart';

class ThemeDialog extends StatelessWidget {
  final AppTheme currentTheme;
  final Function(AppThemeMode mode) onSelectTheme;

  const ThemeDialog({
    super.key,
    required this.currentTheme,
    required this.onSelectTheme,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(Localizations.localeOf(context));

    final themes = [
      _ThemeOption(
        mode: AppThemeMode.oledDark,
        titleKey: 'theme_oled_dark',
        descKey: 'theme_desc_oled',
        previewColor: const Color(0xFF000000),
        accentColor: const Color(0xFF38BDF8),
        icon: '🖤',
      ),
      _ThemeOption(
        mode: AppThemeMode.cleanPaper,
        titleKey: 'theme_clean_paper',
        descKey: 'theme_desc_paper',
        previewColor: const Color(0xFFF8FAFC),
        accentColor: const Color(0xFF0284C7),
        icon: '🤍',
      ),
      _ThemeOption(
        mode: AppThemeMode.win95Classic,
        titleKey: 'theme_win95_classic',
        descKey: 'theme_desc_win95',
        previewColor: const Color(0xFFC0C0C0),
        accentColor: const Color(0xFF000080),
        icon: '💻',
      ),
      _ThemeOption(
        mode: AppThemeMode.gardenNature,
        titleKey: 'theme_garden_nature',
        descKey: 'theme_desc_garden',
        previewColor: const Color(0xFFE2F0D9),
        accentColor: const Color(0xFF2E7D32),
        icon: '🌿',
      ),
    ];

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(22.0),
        decoration: BoxDecoration(
          color: currentTheme.cardBackground,
          borderRadius: BorderRadius.circular(currentTheme.isWin95 ? 0.0 : 24.0),
          border: currentTheme.isWin95
              ? const Border(
                  top: BorderSide(color: Color(0xFFFFFFFF), width: 3),
                  left: BorderSide(color: Color(0xFFFFFFFF), width: 3),
                  bottom: BorderSide(color: Color(0xFF808080), width: 3),
                  right: BorderSide(color: Color(0xFF808080), width: 3),
                )
              : Border.all(
                  color: currentTheme.tileUnrevealedBorder.withOpacity(0.6),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.palette_rounded,
                        color: currentTheme.iconActive, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      loc.t('theme_select_title'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: currentTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  color: currentTheme.textSecondary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Options List
            Column(
              children: themes.map((t) {
                final isSelected = currentTheme.mode == t.mode;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10.0),
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                      onSelectTheme(t.mode);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? currentTheme.iconActive.withOpacity(0.12)
                            : currentTheme.tileUnrevealed.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? currentTheme.iconActive
                              : currentTheme.tileUnrevealedBorder.withOpacity(0.4),
                          width: isSelected ? 2.0 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Color preview badge
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: t.previewColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: t.accentColor,
                                width: 2.0,
                              ),
                            ),
                            child: Center(
                              child: Text(t.icon,
                                  style: const TextStyle(fontSize: 16)),
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Text description
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  loc.t(t.titleKey),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: currentTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  loc.t(t.descKey),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: currentTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (isSelected)
                            Icon(Icons.check_circle_rounded,
                                color: currentTheme.iconActive, size: 22),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOption {
  final AppThemeMode mode;
  final String titleKey;
  final String descKey;
  final Color previewColor;
  final Color accentColor;
  final String icon;

  _ThemeOption({
    required this.mode,
    required this.titleKey,
    required this.descKey,
    required this.previewColor,
    required this.accentColor,
    required this.icon,
  });
}
