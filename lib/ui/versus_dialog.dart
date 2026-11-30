import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/localization.dart';
import '../core/theme_manager.dart';
import '../engine/board_generator.dart';
import '../engine/versus_ai_bot.dart';
import '../engine/versus_manager.dart';

class VersusDialog extends StatefulWidget {
  final AppTheme theme;
  final Function({
    required Difficulty difficulty,
    required int seed,
    required bool isHost,
    String? roomCode,
    AIBotTier? botTier,
  }) onStartVersusGame;

  const VersusDialog({
    super.key,
    required this.theme,
    required this.onStartVersusGame,
  });

  @override
  State<VersusDialog> createState() => _VersusDialogState();
}

class _VersusDialogState extends State<VersusDialog> {
  int _tabIndex = 0; // 0: 친구 초대 대결, 1: AI 봇 대결
  Difficulty _selectedDiff = Difficulty.beginner;
  AIBotTier _selectedBotTier = AIBotTier.rabbit;
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _createRoomAndShare(AppLocalizations loc) {
    final seed = 100000 + Random().nextInt(900000);
    final roomCode = VersusManager.generateRoomCode();

    VersusManager().initSession(
      difficulty: _selectedDiff,
      seed: seed,
      isHost: true,
      roomCode: roomCode,
    );

    final inviteText = VersusManager().generateInviteText();
    Clipboard.setData(ClipboardData(text: inviteText));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(loc.t('versus_invite_copied')),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.of(context).pop();
    widget.onStartVersusGame(
      difficulty: _selectedDiff,
      seed: seed,
      isHost: true,
      roomCode: roomCode,
    );
  }

  void _joinRoom(AppLocalizations loc) {
    final input = _codeController.text.trim();
    if (input.isEmpty) return;

    // Check if it's a deep link or code
    final parsed = VersusManager.parseDeepLink(input);
    if (parsed != null) {
      final code = parsed['code'] as String;
      final diff = parsed['difficulty'] as Difficulty;
      final seed = parsed['seed'] as int;

      VersusManager().initSession(
        difficulty: diff,
        seed: seed,
        isHost: false,
        roomCode: code,
      );

      Navigator.of(context).pop();
      widget.onStartVersusGame(
        difficulty: diff,
        seed: seed,
        isHost: false,
        roomCode: code,
      );
      return;
    }

    // Default code join (assume beginner or parsed seed)
    final seed = 100000 + input.hashCode.abs() % 900000;
    VersusManager().initSession(
      difficulty: _selectedDiff,
      seed: seed,
      isHost: false,
      roomCode: input.toUpperCase(),
    );

    Navigator.of(context).pop();
    widget.onStartVersusGame(
      difficulty: _selectedDiff,
      seed: seed,
      isHost: false,
      roomCode: input.toUpperCase(),
    );
  }

  void _startAIBattle() {
    final seed = 100000 + Random().nextInt(900000);
    VersusManager().initSession(
      difficulty: _selectedDiff,
      seed: seed,
      isHost: true,
      opponentName: _selectedBotTier.name,
      opponentAvatar: _selectedBotTier.avatar,
    );

    Navigator.of(context).pop();
    widget.onStartVersusGame(
      difficulty: _selectedDiff,
      seed: seed,
      isHost: true,
      botTier: _selectedBotTier,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final loc = AppLocalizations(Localizations.localeOf(context));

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
                  color: const Color(0xFFEF4444).withOpacity(0.5),
                  width: 1.5,
                ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFEF4444).withOpacity(0.2),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text('⚔️', style: TextStyle(fontSize: 22)),
                      const SizedBox(width: 8),
                      Text(
                        loc.t('versus_title'),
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

              // Tab Switcher [ 친구 초대 배틀 | AI 봇 대결 ]
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.tileUnrevealed.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _tabIndex = 0),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _tabIndex == 0
                                ? theme.cardBackground
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: _tabIndex == 0
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.08),
                                      blurRadius: 4,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            loc.t('versus_tab_friend'),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: _tabIndex == 0
                                  ? FontWeight.w900
                                  : FontWeight.w600,
                              color: _tabIndex == 0
                                  ? theme.textPrimary
                                  : theme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _tabIndex = 1),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _tabIndex == 1
                                ? theme.cardBackground
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: _tabIndex == 1
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.08),
                                      blurRadius: 4,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            loc.t('versus_tab_ai'),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: _tabIndex == 1
                                  ? FontWeight.w900
                                  : FontWeight.w600,
                              color: _tabIndex == 1
                                  ? theme.textPrimary
                                  : theme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Difficulty Selector (common for both tabs)
              Text(
                loc.t('select_difficulty'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: Difficulty.values.map((d) {
                  final isSel = _selectedDiff == d;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: InkWell(
                        onTap: () => setState(() => _selectedDiff = d),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSel
                                ? theme.iconActive.withOpacity(0.15)
                                : theme.tileUnrevealed.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSel
                                  ? theme.iconActive
                                  : theme.tileUnrevealedBorder.withOpacity(0.3),
                              width: isSel ? 1.5 : 1.0,
                            ),
                          ),
                          child: Text(
                            loc.t(d.nameKey),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSel ? FontWeight.w900 : FontWeight.w600,
                              color: isSel ? theme.iconActive : theme.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              if (_tabIndex == 0) ...[
                // Tab 0: Friend Invite & Join
                // Option A: Create Room & Share
                ElevatedButton.icon(
                  onPressed: () => _createRoomAndShare(loc),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: Text(
                    loc.t('versus_create_and_share'),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Option B: Enter Code / Link
                Row(
                  children: [
                    Expanded(
                      child: Divider(color: theme.tileUnrevealedBorder.withOpacity(0.5)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        loc.t('or'),
                        style: TextStyle(fontSize: 12, color: theme.textSecondary),
                      ),
                    ),
                    Expanded(
                      child: Divider(color: theme.tileUnrevealedBorder.withOpacity(0.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                TextField(
                  controller: _codeController,
                  decoration: InputDecoration(
                    hintText: loc.t('versus_enter_code_hint'),
                    hintStyle: TextStyle(fontSize: 13, color: theme.textSecondary.withOpacity(0.6)),
                    filled: true,
                    fillColor: theme.tileUnrevealed.withOpacity(0.3),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: theme.tileUnrevealedBorder),
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.login_rounded, size: 20),
                      color: theme.iconActive,
                      onPressed: () => _joinRoom(loc),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () async {
                    final data = await Clipboard.getData('text/plain');
                    if (data?.text != null) {
                      _codeController.text = data!.text!;
                      _joinRoom(loc);
                    }
                  },
                  icon: const Icon(Icons.content_paste_rounded, size: 16),
                  label: Text(
                    loc.t('paste_from_clipboard'),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: theme.iconActive,
                  ),
                ),
              ] else ...[
                // Tab 1: AI Bot Selection
                Text(
                  loc.t('versus_select_bot_tier'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: theme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Column(
                  children: AIBotTier.values.map((tier) {
                    final isSel = _selectedBotTier == tier;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () => setState(() => _selectedBotTier = tier),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSel
                                ? theme.iconActive.withOpacity(0.12)
                                : theme.tileUnrevealed.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSel
                                  ? theme.iconActive
                                  : theme.tileUnrevealedBorder.withOpacity(0.3),
                              width: isSel ? 1.5 : 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(tier.avatar, style: const TextStyle(fontSize: 22)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  tier.name,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isSel ? FontWeight.w900 : FontWeight.w600,
                                    color: theme.textPrimary,
                                  ),
                                ),
                              ),
                              if (isSel)
                                Icon(Icons.check_circle_rounded,
                                    color: theme.iconActive, size: 20),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),

                ElevatedButton.icon(
                  onPressed: _startAIBattle,
                  icon: const Icon(Icons.flash_on_rounded, size: 20),
                  label: Text(
                    loc.t('versus_start_ai_battle'),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.hintSafePulse,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
