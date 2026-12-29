import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';
import 'package:plant_care_app/presentation/widgets/motion/rolling_number.dart';

/// The pieces every Countdown screen is built from: a heavy numeral, a flat
/// coloured tile, and a page heading that leads with one number.

/// A numeral in the heaviest weight. It shrinks to fit its box and ignores the
/// system text size: at this size it is already readable, and doubling it
/// would push everything else off the screen.
class BigNumber extends StatelessWidget {
  const BigNumber(this.text, {super.key, this.size = 76, this.color});

  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        text,
        maxLines: 1,
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w900,
          height: 0.9,
          leadingDistribution: TextLeadingDistribution.even,
          letterSpacing: -size * 0.05,
          color: color ?? DefaultTextStyle.of(context).style.color,
        ),
      ),
    );
  }
}

/// A flat, rounded block of one colour. Text and icons inside take [tone]'s
/// foreground unless they set a colour of their own.
class Tile extends StatelessWidget {
  const Tile({
    super.key,
    required this.tone,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
  });

  final Tone tone;
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final Widget content = Padding(
      padding: padding,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: tone.fg),
        child: IconTheme.merge(
          data: IconThemeData(color: tone.fg),
          child: child,
        ),
      ),
    );
    return Material(
      color: tone.bg,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: onTap == null && onLongPress == null
          ? content
          : InkWell(onTap: onTap, onLongPress: onLongPress, child: content),
    );
  }
}

/// The top of a screen: one number, then what it counts.
class BigHeader extends StatelessWidget {
  const BigHeader({
    super.key,
    required this.number,
    required this.caption,
    this.detail,
  });

  final String number;
  final String caption;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          RollingNumber(number, size: 104, color: text.headlineSmall?.color),
          Text(caption, style: text.headlineSmall),
          if (detail != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(detail!, style: text.bodyMedium),
          ],
        ],
      ),
    );
  }
}

/// A small filled label, such as "Reminders on".
class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, required this.tone, this.icon});

  final String label;
  final Tone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: tone.bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 16, color: tone.fg),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: tone.fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// An icon button on a grey rounded square, for app bars.
class BarIconButton extends StatelessWidget {
  const BarIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.tone,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Tone? tone;

  @override
  Widget build(BuildContext context) {
    final Tone t = tone ?? AppColors.fieldTone(Theme.of(context).brightness);
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: t.bg,
        foregroundColor: t.fg,
        fixedSize: const Size(44, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: Icon(icon, size: 22),
    );
  }
}
