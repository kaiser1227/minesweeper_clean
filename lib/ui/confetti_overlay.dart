import 'dart:math';
import 'package:flutter/material.dart';

class ConfettiParticle {
  double x;
  double y;
  double vx;
  double vy;
  double size;
  Color color;
  double angle;
  double vAngle;
  double oscillationSpeed;
  double oscillationDistance;

  ConfettiParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.angle,
    required this.vAngle,
    required this.oscillationSpeed,
    required this.oscillationDistance,
  });
}

class ConfettiOverlay extends StatefulWidget {
  final Widget child;
  final bool isPlaying;

  const ConfettiOverlay({
    super.key,
    required this.child,
    this.isPlaying = false,
  });

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  final List<ConfettiParticle> _particles = [];
  final Random _rand = Random();

  static const List<Color> _colors = [
    Color(0xFFFFD700), // Gold
    Color(0xFFFF4081), // Pink
    Color(0xFF00E676), // Lime green
    Color(0xFF00B0FF), // Light blue
    Color(0xFFFF9100), // Orange
    Color(0xFFE040FB), // Purple
    Color(0xFFFFFFFF), // White
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..addListener(_updatePhysics);

    if (widget.isPlaying) {
      _startBurst();
    }
  }

  @override
  void didUpdateWidget(ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _startBurst();
    } else if (!widget.isPlaying && oldWidget.isPlaying) {
      _particles.clear();
      _animController.stop();
    }
  }

  void _startBurst() {
    _particles.clear();
    const particleCount = 120;

    for (int i = 0; i < particleCount; i++) {
      final angle = _rand.nextDouble() * 2 * pi;
      final speed = 4.0 + _rand.nextDouble() * 12.0;

      _particles.add(
        ConfettiParticle(
          x: 0.5, // Start from center-top
          y: 0.35,
          vx: cos(angle) * speed * 0.0025,
          vy: (sin(angle) * speed * 0.003) - 0.006, // Upward initial burst
          size: 6.0 + _rand.nextDouble() * 8.0,
          color: _colors[_rand.nextInt(_colors.length)],
          angle: _rand.nextDouble() * pi,
          vAngle: (_rand.nextDouble() - 0.5) * 0.25,
          oscillationSpeed: 2.0 + _rand.nextDouble() * 5.0,
          oscillationDistance: 0.001 + _rand.nextDouble() * 0.002,
        ),
      );
    }

    _animController.forward(from: 0.0);
  }

  void _updatePhysics() {
    if (!mounted) return;
    final t = _animController.value;

    for (final p in _particles) {
      p.x += p.vx + sin(t * p.oscillationSpeed * 10) * p.oscillationDistance;
      p.y += p.vy;
      p.vy += 0.00035; // Gravity
      p.angle += p.vAngle;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_particles.isNotEmpty)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _ConfettiPainter(particles: _particles),
              ),
            ),
          ),
      ],
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final List<ConfettiParticle> particles;

  _ConfettiPainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in particles) {
      if (p.y > 1.2 || p.y < -0.2 || p.x < -0.2 || p.x > 1.2) continue;

      final px = p.x * size.width;
      final py = p.y * size.height;

      paint.color = p.color;

      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(p.angle);

      // Draw confetti rectangle
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: p.size,
        height: p.size * 0.6,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(1.5)),
        paint,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => true;
}
