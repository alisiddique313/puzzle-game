import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';

class CircleIconButton extends StatefulWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.dark = true,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool dark;

  @override
  State<CircleIconButton> createState() => _CircleIconButtonState();
}

class _CircleIconButtonState extends State<CircleIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _pressed ? 0.92 : 1,
          duration: const Duration(milliseconds: 90),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.dark ? const Color(0xFF24164A) : Colors.white,
              border: Border.all(
                  color: widget.dark
                      ? const Color(0x66C9A6FF)
                      : const Color(0x33B14DFF)),
              boxShadow: [
                BoxShadow(
                  color: AppPalette.purple.withValues(alpha: 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(widget.icon,
                color: widget.dark ? Colors.white : AppPalette.ink, size: 20),
          ),
        ),
      ),
    );
  }
}

class ScoreBadge extends StatelessWidget {
  const ScoreBadge({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.dark = true,
  });

  final String label;
  final int value;
  final IconData icon;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: dark
            ? const Color(0xCC1A1033)
            : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: dark ? const Color(0x44C9A6FF) : const Color(0x33B14DFF)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppPalette.gold, size: 18),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: dark ? AppPalette.muted : const Color(0xFF6B6280),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                      begin: value.toDouble(), end: value.toDouble()),
                  duration: const Duration(milliseconds: 280),
                  builder: (context, animated, _) => FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatScore(animated.round()),
                      style: TextStyle(
                        color: dark ? Colors.white : AppPalette.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AnimatedScoreBadge extends StatefulWidget {
  const AnimatedScoreBadge({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.dark = true,
  });

  final String label;
  final int value;
  final IconData icon;
  final bool dark;

  @override
  State<AnimatedScoreBadge> createState() => _AnimatedScoreBadgeState();
}

class _AnimatedScoreBadgeState extends State<AnimatedScoreBadge> {
  late int _from;

  @override
  void initState() {
    super.initState();
    _from = widget.value;
  }

  @override
  void didUpdateWidget(covariant AnimatedScoreBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _from = oldWidget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: widget.dark
            ? const Color(0xCC1A1033)
            : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: widget.dark
                ? const Color(0x44C9A6FF)
                : const Color(0x33B14DFF)),
      ),
      child: Row(
        children: [
          Icon(widget.icon, color: AppPalette.gold, size: 18),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: widget.dark
                        ? AppPalette.muted
                        : const Color(0xFF6B6280),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                      begin: _from.toDouble(), end: widget.value.toDouble()),
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  builder: (context, animated, _) => FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatScore(animated.round()),
                      style: TextStyle(
                        color: widget.dark ? Colors.white : AppPalette.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ActionPill extends StatefulWidget {
  const ActionPill({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.emphasized = false,
    this.dark = true,
    this.enabled = true,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool emphasized;
  final bool dark;
  final bool enabled;

  @override
  State<ActionPill> createState() => _ActionPillState();
}

class _ActionPillState extends State<ActionPill> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: enabled ? widget.onPressed : null,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1,
        duration: const Duration(milliseconds: 90),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: enabled ? 1 : 0.45,
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              gradient: widget.emphasized ? AppPalette.neonButton : null,
              color: widget.emphasized
                  ? null
                  : (widget.dark ? const Color(0xFF221544) : Colors.white),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: widget.emphasized
                    ? const Color(0x66FFFFFF)
                    : (widget.dark
                        ? const Color(0x44C9A6FF)
                        : const Color(0x33B14DFF)),
              ),
              boxShadow: [
                BoxShadow(
                  color: (widget.emphasized ? AppPalette.purple : Colors.black)
                      .withValues(alpha: 0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon,
                    color: widget.emphasized || widget.dark
                        ? Colors.white
                        : AppPalette.ink,
                    size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: widget.emphasized || widget.dark
                          ? Colors.white
                          : AppPalette.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NeonPrimaryButton extends StatefulWidget {
  const NeonPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.outlined = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool outlined;

  @override
  State<NeonPrimaryButton> createState() => _NeonPrimaryButtonState();
}

class _NeonPrimaryButtonState extends State<NeonPrimaryButton> {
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
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: widget.outlined ? null : AppPalette.neonButton,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
                color:
                    widget.outlined ? AppPalette.gold : const Color(0x55FFFFFF),
                width: 1.4),
            boxShadow: widget.outlined
                ? null
                : [
                    BoxShadow(
                        color: AppPalette.purple.withValues(alpha: 0.4),
                        blurRadius: 18,
                        offset: const Offset(0, 8))
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon,
                    color: widget.outlined ? AppPalette.gold : Colors.white),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.outlined ? AppPalette.gold : Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PuzzleLogo extends StatelessWidget {
  const PuzzleLogo({super.key, this.compact = false, this.dark = true});

  final bool compact;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.workspace_premium_rounded,
            color: AppPalette.gold, size: compact ? 16 : 22),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFFFFF1B0), AppPalette.gold, Color(0xFFFF9A2E)],
          ).createShader(bounds),
          child: Text(
            '2048',
            style: TextStyle(
              fontSize: compact ? 30 : 40,
              height: 0.95,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -1.2,
            ),
          ),
        ),
        Text(
          'Puzzle Game',
          style: TextStyle(
            color: dark ? Colors.white : AppPalette.ink,
            fontSize: compact ? 11 : 13,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
