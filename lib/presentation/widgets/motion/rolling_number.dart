import 'package:flutter/material.dart';
import 'package:plant_care_app/presentation/widgets/countdown.dart';

/// A [BigNumber] that counts through the values in between when it changes.
/// Text that is not a number, such as "–", just swaps.
class RollingNumber extends StatelessWidget {
  const RollingNumber(this.text, {super.key, this.size = 76, this.color});

  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final int? value = int.tryParse(text);
    if (value == null) return BigNumber(text, size: size, color: color);
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: value.toDouble()),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 900),
        curve: Curves.easeInOutCubic,
        builder: (_, double v, _) {
          final int low = v.floor();
          final double part = v - low;
          if (part < .001) return BigNumber('$low', size: size, color: color);
          Widget digit(int n, double y) => FractionalTranslation(
            translation: Offset(0, y),
            child: BigNumber('$n', size: size, color: color),
          );
          return ClipRect(
            child: Stack(
              children: <Widget>[digit(low, -part), digit(low + 1, 1 - part)],
            ),
          );
        },
      ),
    );
  }
}
