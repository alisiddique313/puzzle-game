import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../widgets/neon_controls.dart';
import '../widgets/premium_background.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const dark = false;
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.help_outline_rounded,
                                size: 22, color: Colors.white),
                            SizedBox(width: 8),
                            Text('Help',
                                style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 42),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                            color: Color(0x1A000000),
                            blurRadius: 12,
                            offset: Offset(0, 5))
                      ],
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('How to Play?',
                            style: TextStyle(
                                color: AppPalette.gold,
                                fontSize: 24,
                                fontWeight: FontWeight.w900)),
                        SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.open_with_rounded,
                                color: Color(0xFF7EC8FF), size: 28),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Swipe in four directions (Left, Right, Up, Down).',
                                style: TextStyle(
                                    fontSize: 15,
                                    height: 1.35,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        Row(
                          children: [
                            _HelpTile(
                                value: '2',
                                color: Color(0xFFFFF1D2),
                                textColor: Color(0xFF6B4A22)),
                            Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8),
                                child: Text('+',
                                    style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800))),
                            _HelpTile(
                                value: '2',
                                color: Color(0xFFFFF1D2),
                                textColor: Color(0xFF6B4A22)),
                            Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8),
                                child: Text('=',
                                    style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800))),
                            _HelpTile(
                                value: '4',
                                color: Color(0xFFFFD19A),
                                textColor: Color(0xFF6A3A12)),
                          ],
                        ),
                        SizedBox(height: 10),
                        Text('Merge equal tiles to get higher numbers.',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        SizedBox(height: 14),
                        Row(
                          children: [
                            Icon(Icons.star_rounded, color: AppPalette.gold),
                            SizedBox(width: 8),
                            Expanded(
                                child: Text('Reach 2048 to win!',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16))),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                            color: Color(0x1A000000),
                            blurRadius: 12,
                            offset: Offset(0, 5))
                      ],
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tips',
                            style: TextStyle(
                                color: AppPalette.gold,
                                fontSize: 20,
                                fontWeight: FontWeight.w900)),
                        SizedBox(height: 12),
                        _TipRow(text: 'Plan your moves'),
                        _TipRow(text: 'Keep larger tiles in a corner'),
                        _TipRow(text: 'Use Undo if needed'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  NeonPrimaryButton(
                    label: 'Got it!',
                    icon: Icons.check_rounded,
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
}

class _HelpTile extends StatelessWidget {
  const _HelpTile(
      {required this.value, required this.color, required this.textColor});
  final String value;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Text(value,
          style: TextStyle(
              color: textColor, fontWeight: FontWeight.w900, fontSize: 20)),
    );
  }
}

class _TipRow extends StatelessWidget {
  const _TipRow({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              color: Color(0xFF5DDC8A), size: 20),
          const SizedBox(width: 8),
          Expanded(
              child: Text(text,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
