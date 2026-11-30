import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme_manager.dart';
import '../engine/versus_manager.dart';

class VersusRaceBar extends StatefulWidget {
  final AppTheme theme;

  const VersusRaceBar({
    super.key,
    required this.theme,
  });

  @override
  State<VersusRaceBar> createState() => _VersusRaceBarState();
}

class _VersusRaceBarState extends State<VersusRaceBar> {
  final VersusManager _mgr = VersusManager();
  StreamSubscription? _sub;
  StreamSubscription? _emoteSub;
  String? _flyingEmote;

  @override
  void initState() {
    super.initState();
    _sub = _mgr.onStateChanged.listen((_) {
      if (mounted) setState(() {});
    });

    _emoteSub = _mgr.onEmoteReceived.listen((emoji) {
      if (!mounted) return;
      setState(() {
        _flyingEmote = emoji;
      });
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted && _flyingEmote == emoji) {
          setState(() {
            _flyingEmote = null;
          });
        }
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _emoteSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_mgr.status == VersusStatus.idle) return const SizedBox.shrink();

    final theme = widget.theme;
    final my = _mgr.myPlayer;
    final opp = _mgr.opponentPlayer;

    final myPct = (my.progressPercentage * 100).toInt();
    final oppPct = (opp.progressPercentage * 100).toInt();
    final amILeading = my.progressPercentage >= opp.progressPercentage;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: theme.cardBackground,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: theme.iconActive.withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 1: Player names and percentage
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Me
              Row(
                children: [
                  Text(my.avatar, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(
                    '${my.name} $myPct%',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: amILeading ? theme.hintSafePulse : theme.textPrimary,
                    ),
                  ),
                ],
              ),

              // Flying emote popup in center
              if (_flyingEmote != null)
                AnimatedScale(
                  scale: 1.2,
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    _flyingEmote!,
                    style: const TextStyle(fontSize: 22),
                  ),
                )
              else
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.iconActive.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'VS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: theme.iconActive,
                    ),
                  ),
                ),

              // Opponent
              Row(
                children: [
                  Text(
                    '$oppPct% ${opp.name}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: !amILeading ? const Color(0xFFEF4444) : theme.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(opp.avatar, style: const TextStyle(fontSize: 16)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Row 2: Dual Racing Progress Bars
          Row(
            children: [
              // My Progress Bar (left to right)
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: my.progressPercentage,
                    minHeight: 8,
                    backgroundColor: theme.tileUnrevealed.withOpacity(0.5),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      amILeading ? theme.hintSafePulse : theme.iconActive,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Opponent Progress Bar (right to left reversed)
              Expanded(
                child: RotatedBox(
                  quarterTurns: 2,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: opp.progressPercentage,
                      minHeight: 8,
                      backgroundColor: theme.tileUnrevealed.withOpacity(0.5),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        !amILeading
                            ? const Color(0xFFEF4444)
                            : const Color(0xFFF59E0B),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
