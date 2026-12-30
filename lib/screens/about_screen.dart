import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../widgets/neon_controls.dart';
import '../widgets/premium_background.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return PremiumBackground(
      dark: dark,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                child: Column(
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
                          child: Text('About',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(width: 42),
                      ],
                    ),
                    const Spacer(),
                    const PuzzleLogo(),
                    const SizedBox(height: 18),
                    Text(
                      'Puzzle Game is a premium offline 2048 experience. Swipe, merge matching tiles, and chase the 2048 tile. Scores, settings, and progress stay on this device.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color:
                              dark ? AppPalette.muted : const Color(0xFF6B6280),
                          height: 1.45),
                    ),
                    const SizedBox(height: 16),
                    const Text('VERSION 1.0.5',
                        style: TextStyle(
                            color: AppPalette.gold,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1)),
                    const Spacer(),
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
      ),
    );
  }
}
