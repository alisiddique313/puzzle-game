import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import 'neon_controls.dart';
import 'premium_background.dart';

class WinOverlay extends StatefulWidget {
  const WinOverlay({
    super.key,
    required this.score,
    required this.best,
    required this.onContinue,
    required this.onNewGame,
  });

  final int score;
  final int best;
  final VoidCallback onContinue;
  final VoidCallback onNewGame;

  @override
  State<WinOverlay> createState() => _WinOverlayState();
}

class _WinOverlayState extends State<WinOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400))
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(
          parent: _controller,
          curve: const Interval(0, 0.35, curve: Curves.easeOut)),
      child: ColoredBox(
        color: const Color(0xCC0B0618),
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: _ConfettiPainter(progress: _controller.value),
                size: Size.infinite,
              ),
            ),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: ScaleTransition(
                      scale: CurvedAnimation(
                          parent: _controller, curve: Curves.easeOutBack),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.workspace_premium_rounded,
                              color: AppPalette.gold, size: 54),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 22, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: AppPalette.neonButton,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Text('Congratulations!',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800)),
                          ),
                          const SizedBox(height: 10),
                          const Text.rich(
                            TextSpan(
                              text: 'You reached ',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 16),
                              children: [
                                TextSpan(
                                    text: '2048!',
                                    style: TextStyle(
                                        color: AppPalette.gold,
                                        fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            width: 120,
                            height: 120,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(28),
                              gradient: const LinearGradient(
                                  colors: [Color(0xFFFFE59A), AppPalette.gold]),
                              boxShadow: [
                                BoxShadow(
                                    color:
                                        AppPalette.gold.withValues(alpha: 0.55),
                                    blurRadius: 28)
                              ],
                            ),
                            child: const Text('2048',
                                style: TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF5A3400))),
                          ),
                          const SizedBox(height: 18),
                          PremiumCard(
                            child: Row(
                              children: [
                                Expanded(
                                    child: _OverlayStat(
                                        icon: Icons.emoji_events_rounded,
                                        label: 'Final Score',
                                        value: widget.score)),
                                Container(
                                    width: 1,
                                    height: 42,
                                    color: const Color(0x33FFFFFF)),
                                Expanded(
                                    child: _OverlayStat(
                                        icon: Icons.star_rounded,
                                        label: 'Best Score',
                                        value: widget.best)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          NeonPrimaryButton(
                              label: 'Continue',
                              icon: Icons.play_arrow_rounded,
                              onPressed: widget.onContinue),
                          const SizedBox(height: 10),
                          NeonPrimaryButton(
                              label: 'New Game',
                              icon: Icons.refresh_rounded,
                              outlined: true,
                              onPressed: widget.onNewGame),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GameOverOverlay extends StatefulWidget {
  const GameOverOverlay({
    super.key,
    required this.score,
    required this.best,
    required this.onTryAgain,
    required this.onNewGame,
  });

  final int score;
  final int best;
  final VoidCallback onTryAgain;
  final VoidCallback onNewGame;

  @override
  State<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends State<GameOverOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700))
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: ColoredBox(
        color: const Color(0xD90B0618),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: SlideTransition(
                  position: Tween<Offset>(
                          begin: const Offset(0, 0.08), end: Offset.zero)
                      .animate(CurvedAnimation(
                          parent: _controller, curve: Curves.easeOutCubic)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const _SadTile(),
                      const SizedBox(height: 14),
                      const Text('Game Over!',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.w900)),
                      const SizedBox(height: 6),
                      const Text('No more moves available.',
                          style:
                              TextStyle(color: AppPalette.muted, fontSize: 15)),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                              child: PremiumCard(
                                  child: _OverlayStat(
                                      icon: Icons.emoji_events_rounded,
                                      label: 'Your Score',
                                      value: widget.score))),
                          const SizedBox(width: 10),
                          Expanded(
                              child: PremiumCard(
                                  child: _OverlayStat(
                                      icon: Icons.star_rounded,
                                      label: 'Best Score',
                                      value: widget.best))),
                        ],
                      ),
                      const SizedBox(height: 18),
                      NeonPrimaryButton(
                          label: 'Try Again',
                          icon: Icons.refresh_rounded,
                          onPressed: widget.onTryAgain),
                      const SizedBox(height: 10),
                      NeonPrimaryButton(
                          label: 'New Game',
                          icon: Icons.play_arrow_rounded,
                          outlined: true,
                          onPressed: widget.onNewGame),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OverlayStat extends StatelessWidget {
  const _OverlayStat(
      {required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppPalette.gold, size: 16),
            const SizedBox(width: 4),
            Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Color(0xFF6B6280), fontSize: 12))),
          ],
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(formatScore(value),
              style: const TextStyle(
                  color: AppPalette.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}

class _SadTile extends StatelessWidget {
  const _SadTile();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      height: 108,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
            colors: [Color(0xFFFFD7A8), Color(0xFFE8B07A)]),
        boxShadow: [
          BoxShadow(
              color: AppPalette.purple.withValues(alpha: 0.35), blurRadius: 24)
        ],
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Eye(),
              SizedBox(width: 18),
              _Eye(),
            ],
          ),
          SizedBox(height: 10),
          Icon(Icons.sentiment_dissatisfied_rounded,
              color: Color(0xFF6B3A22), size: 28),
        ],
      ),
    );
  }
}

class _Eye extends StatelessWidget {
  const _Eye();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 8,
      decoration: BoxDecoration(
          color: const Color(0xFF6B3A22),
          borderRadius: BorderRadius.circular(8)),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(7);
    for (var i = 0; i < 42; i++) {
      final paint = Paint()
        ..color = [
          AppPalette.gold,
          AppPalette.purple,
          AppPalette.pink,
          AppPalette.blue,
          Colors.white,
        ][i % 5]
            .withValues(alpha: (1 - progress * 0.35).clamp(0.2, 1));
      final x = random.nextDouble() * size.width;
      final y = (random.nextDouble() * size.height * 0.7) + progress * 80;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * pi * (i.isEven ? 1 : -1));
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: 8, height: 12),
              const Radius.circular(2)),
          paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
