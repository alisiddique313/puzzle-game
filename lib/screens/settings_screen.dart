import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/game_audio.dart';
import '../state/app_state.dart';
import '../theme/app_palette.dart';
import '../widgets/neon_controls.dart';
import '../widgets/premium_background.dart';
import 'about_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final themeMode = ref.watch(themeModeProvider);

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
                            Icon(Icons.settings_rounded, size: 22),
                            SizedBox(width: 8),
                            Text('Settings',
                                style: TextStyle(
                                    fontSize: 24, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 42),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _SettingsTile(
                    dark: dark,
                    icon: Icons.volume_up_rounded,
                    label: 'Sound Effects',
                    trailing: Switch(
                      value: ref.watch(soundProvider),
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppPalette.purple,
                      onChanged: (value) {
                        ref.read(soundProvider.notifier).state = value;
                        GameAudio.instance.setSoundEnabled(value);
                      },
                    ),
                  ),
                  _SettingsTile(
                    dark: dark,
                    icon: Icons.music_note_rounded,
                    label: 'Background Music',
                    trailing: Switch(
                      value: ref.watch(musicProvider),
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppPalette.purple,
                      onChanged: (value) {
                        ref.read(musicProvider.notifier).state = value;
                        GameAudio.instance.setMusicEnabled(value);
                      },
                    ),
                  ),
                  _SettingsTile(
                    dark: dark,
                    icon: Icons.phone_android_rounded,
                    label: 'Vibration',
                    trailing: Switch(
                      value: ref.watch(hapticProvider),
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppPalette.purple,
                      onChanged: (value) =>
                          ref.read(hapticProvider.notifier).state = value,
                    ),
                  ),
                  _SettingsTile(
                    dark: dark,
                    icon: Icons.palette_rounded,
                    label: 'Theme',
                    trailing: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: themeMode,
                        dropdownColor:
                            dark ? const Color(0xFF1C1236) : Colors.white,
                        items: const [
                          DropdownMenuItem(
                              value: 'dark', child: Text('Dark Theme')),
                          DropdownMenuItem(
                              value: 'light', child: Text('Light Theme')),
                          DropdownMenuItem(
                              value: 'system', child: Text('System')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            ref.read(themeModeProvider.notifier).state = value;
                          }
                        },
                      ),
                    ),
                  ),
                  _SettingsTile(
                    dark: dark,
                    icon: Icons.refresh_rounded,
                    iconColor: const Color(0xFFFF5A6A),
                    label: 'Reset Statistics',
                    onTap: () => _confirmReset(context, ref),
                  ),
                  _SettingsTile(
                    dark: dark,
                    icon: Icons.info_outline_rounded,
                    label: 'About Application',
                    onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => const AboutScreen())),
                  ),
                  const SizedBox(height: 18),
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

  void _confirmReset(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset statistics?'),
        content: const Text(
            'This clears scores, wins, losses, and history. Your current game stays saved.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              ref.read(gamesProvider.notifier).state = 0;
              ref.read(winsProvider.notifier).state = 0;
              ref.read(lossesProvider.notifier).state = 0;
              ref.read(bestProvider.notifier).state = 0;
              ref.read(highestTileProvider.notifier).state = 0;
              ref.read(totalScoreProvider.notifier).state = 0;
              ref.read(historyProvider.notifier).state = [];
              Navigator.pop(dialogContext);
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.dark,
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
    this.iconColor = AppPalette.gold,
  });

  final bool dark;
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: dark
                  ? const Color(0xCC1A1033)
                  : Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color:
                      dark ? const Color(0x44C9A6FF) : const Color(0x33B14DFF)),
            ),
            child: Row(
              children: [
                Icon(icon, color: iconColor),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(label,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16))),
                trailing ?? const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
