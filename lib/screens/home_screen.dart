import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../adventure_mode.dart';
import '../state/app_state.dart';
import '../theme/app_palette.dart';
import '../widgets/premium_background.dart';
import 'help_screen.dart';
import 'play_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final best = ref.watch(bestProvider);
    return PremiumBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxHeight < 780;
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints:
                            BoxConstraints(minHeight: constraints.maxHeight),
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: IconButton(
                                tooltip: 'Settings',
                                iconSize: 34,
                                padding: const EdgeInsets.all(10),
                                onPressed: () =>
                                    _open(context, const SettingsScreen()),
                                icon: const Icon(Icons.settings_outlined,
                                    color: Colors.white),
                              ),
                            ),
                            Image.asset(
                              'assets/logo/logo.png',
                              width: compact ? 210 : 310,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 2),
                            Image.asset(
                              'assets/logo/mascot.png',
                              height: compact ? 74 : 140,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Best Score  $best',
                              style: TextStyle(
                                color: const Color(0xFFFFB14A),
                                fontSize: compact ? 24 : 28,
                                fontWeight: FontWeight.w900,
                                shadows: const [
                                  Shadow(
                                      color: Color(0x66000000),
                                      offset: Offset(0, 2),
                                      blurRadius: 4)
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            _HomeButton(
                              label: 'Adventure',
                              icon: Icons.place_rounded,
                              color: AppPalette.adventure,
                              lip: const Color(0xFFE07812),
                              height: compact ? 54 : 68,
                              onPressed: () =>
                                  _open(context, const AdventureMapScreen()),
                            ),
                            SizedBox(height: compact ? 10 : 12),
                            _HomeButton(
                              label: 'Classic',
                              icon: Icons.all_inclusive_rounded,
                              color: AppPalette.classic,
                              lip: const Color(0xFF1AA88F),
                              height: compact ? 54 : 68,
                              onPressed: () =>
                                  _open(context, const PlayScreen()),
                            ),
                            SizedBox(height: compact ? 10 : 12),
                            _HomeButton(
                              label: 'More Games',
                              icon: Icons.sports_esports_rounded,
                              color: AppPalette.more,
                              lip: const Color(0xFF8E2AD6),
                              height: compact ? 54 : 68,
                              onPressed: () => _showMore(context),
                            ),
                            SizedBox(height: compact ? 12 : 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _BottomShortcut(
                                  tooltip: 'Statistics',
                                  asset: 'assets/logo/stats_icon.png',
                                  label: 'Statistics',
                                  onPressed: () =>
                                      _open(context, const StatisticsScreen()),
                                ),
                                const SizedBox(width: 36),
                                _BottomShortcut(
                                  tooltip: 'Help',
                                  asset: 'assets/logo/help_icon.png',
                                  label: 'Help',
                                  onPressed: () =>
                                      _open(context, const HelpScreen()),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _showMore(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('More Games',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppPalette.ink)),
              const SizedBox(height: 12),
              ListTile(
                leading:
                    const Icon(Icons.bar_chart_rounded, color: AppPalette.sky),
                title: const Text('Statistics'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _open(context, const StatisticsScreen());
                },
              ),
              ListTile(
                leading: const Icon(Icons.help_rounded, color: AppPalette.sky),
                title: const Text('Help'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _open(context, const HelpScreen());
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.settings_rounded, color: AppPalette.sky),
                title: const Text('Settings'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _open(context, const SettingsScreen());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeButton extends StatefulWidget {
  const _HomeButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.lip,
    required this.onPressed,
    this.height = 68,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color lip;
  final VoidCallback onPressed;
  final double height;

  @override
  State<_HomeButton> createState() => _HomeButtonState();
}

class _HomeButtonState extends State<_HomeButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 90),
        child: Container(
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                  color: widget.lip.withValues(alpha: 0.55),
                  blurRadius: 0,
                  offset: const Offset(0, 6)),
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 12,
                  offset: const Offset(0, 8)),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: widget.lip,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                bottom: 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.lerp(widget.color, Colors.white, 0.22)!,
                        widget.color,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 14,
                        right: 14,
                        top: 7,
                        child: Container(
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(widget.icon, color: Colors.white, size: 28),
                            const SizedBox(width: 10),
                            Text(
                              widget.label,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomShortcut extends StatelessWidget {
  const _BottomShortcut({
    required this.tooltip,
    required this.asset,
    required this.label,
    required this.onPressed,
  });

  final String tooltip;
  final String asset;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Tooltip(
          message: tooltip,
          child: InkWell(
            onTap: onPressed,
            customBorder:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Ink(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
                      blurRadius: 10,
                      offset: const Offset(0, 5))
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(asset, fit: BoxFit.cover),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w800)),
      ],
    );
  }
}
