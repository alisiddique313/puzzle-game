import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/app_state.dart';
import '../theme/app_palette.dart';
import '../widgets/neon_controls.dart';
import '../widgets/premium_background.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final games = ref.watch(gamesProvider);
    final wins = ref.watch(winsProvider);
    final losses = ref.watch(lossesProvider);
    final best = ref.watch(bestProvider);
    final highest = ref.watch(highestTileProvider);
    final totalScore = ref.watch(totalScoreProvider);
    final history = ref.watch(historyProvider);
    final average = games == 0 ? 0 : (totalScore / games).round();
    final percent = games == 0 ? 0 : ((wins * 100) / games).round();
    final progress = _progressValues(history, best);

    return PremiumBackground(
      dark: dark,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                children: [
                  Row(
                    children: [
                      CircleIconButton(
                        tooltip: 'Back',
                        icon: Icons.arrow_back_rounded,
                        dark: dark,
                        onPressed: () => Navigator.maybePop(context),
                      ),
                      const Expanded(
                        child: Text(
                          'Statistics',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w800),
                        ),
                      ),
                      CircleIconButton(
                        tooltip: 'Home',
                        icon: Icons.home_rounded,
                        dark: dark,
                        onPressed: () => Navigator.of(context)
                            .popUntil((route) => route.isFirst),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                          child: _StatTile(
                              icon: Icons.emoji_events_rounded,
                              label: 'Total Games',
                              value: '$games',
                              dark: dark)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _StatTile(
                              icon: Icons.emoji_events_outlined,
                              label: 'Wins',
                              value: '$wins',
                              dark: dark)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _StatTile(
                              icon: Icons.close_rounded,
                              iconColor: const Color(0xFFFF5A6A),
                              label: 'Losses',
                              value: '$losses',
                              dark: dark)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                          child: _StatTile(
                              icon: Icons.star_rounded,
                              label: 'Best Score',
                              value: formatScore(best),
                              dark: dark)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _StatTile(
                              icon: Icons.diamond_rounded,
                              iconColor: const Color(0xFF7EC8FF),
                              label: 'Highest Tile',
                              value: '$highest',
                              dark: dark)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: _StatTile(
                              icon: Icons.bar_chart_rounded,
                              iconColor: const Color(0xFF5DDC8A),
                              label: 'Average Score',
                              value: formatScore(average),
                              dark: dark)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  PremiumLikeCard(
                    dark: dark,
                    child: Column(
                      children: [
                        Text('Win Percentage',
                            style: TextStyle(
                                color: dark
                                    ? AppPalette.muted
                                    : const Color(0xFF6B6280),
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: 132,
                          height: 132,
                          child: CustomPaint(
                            painter: _RingPainter(
                                progress: games == 0 ? 0 : wins / games,
                                dark: dark),
                            child: Center(
                              child: Text('$percent%',
                                  style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          percent >= 70
                              ? '★  Great Progress!'
                              : percent >= 40
                                  ? '★  Keep climbing!'
                                  : '★  Every game counts!',
                          style: const TextStyle(
                              color: AppPalette.gold,
                              fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  PremiumLikeCard(
                    dark: dark,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Your Progress',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 16)),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 140,
                          width: double.infinity,
                          child: CustomPaint(
                              painter: _ProgressChartPainter(
                                  values: progress, dark: dark)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  NeonPrimaryButton(
                    label: 'Back',
                    icon: Icons.arrow_back_rounded,
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<double> _progressValues(List<String> history, int best) {
    final scores = <double>[];
    for (final entry in history.reversed.take(8)) {
      try {
        final item = jsonDecode(entry) as Map<String, dynamic>;
        scores.add(((item['score'] as num?) ?? 0).toDouble());
      } catch (_) {}
    }
    if (scores.isEmpty) {
      return [
        0,
        best * 0.2,
        best * 0.35,
        best * 0.5,
        best * 0.7,
        best.toDouble()
      ].map((e) => e.toDouble()).toList();
    }
    return scores;
  }
}

class PremiumLikeCard extends StatelessWidget {
  const PremiumLikeCard({super.key, required this.child, required this.dark});
  final Widget child;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark
            ? const Color(0xCC1A1033)
            : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
            color: dark ? const Color(0x44C9A6FF) : const Color(0x33B14DFF)),
      ),
      child: child,
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.dark,
    this.iconColor = AppPalette.gold,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool dark;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: dark
            ? const Color(0xCC1A1033)
            : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: dark ? const Color(0x44C9A6FF) : const Color(0x33B14DFF)),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 6),
          Text(label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 10,
                  color: dark ? AppPalette.muted : const Color(0xFF6B6280),
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.dark});
  final double progress;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 8;
    final background = Paint()
      ..color = dark ? const Color(0xFF2A1C4A) : const Color(0xFFE4D8FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    final foreground = Paint()
      ..shader = const SweepGradient(
              colors: [AppPalette.gold, AppPalette.purple, AppPalette.gold])
          .createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, background);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -pi / 2,
        2 * pi * progress.clamp(0, 1), false, foreground);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.dark != dark;
}

class _ProgressChartPainter extends CustomPainter {
  _ProgressChartPainter({required this.values, required this.dark});
  final List<double> values;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maxValue = max(1, values.reduce(max));
    final path = Path();
    final fill = Path();
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : i * size.width / (values.length - 1);
      final y = size.height - (values[i] / maxValue) * (size.height - 12) - 6;
      if (i == 0) {
        path.moveTo(x, y);
        fill.moveTo(x, size.height);
        fill.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fill.lineTo(x, y);
      }
    }
    fill.lineTo(size.width, size.height);
    fill.close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppPalette.purple.withValues(alpha: 0.45),
            AppPalette.purple.withValues(alpha: 0.02)
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppPalette.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : i * size.width / (values.length - 1);
      final y = size.height - (values[i] / maxValue) * (size.height - 12) - 6;
      canvas.drawCircle(Offset(x, y), 4.5, Paint()..color = AppPalette.gold);
    }
  }

  @override
  bool shouldRepaint(covariant _ProgressChartPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.dark != dark;
}
