import 'package:flutter/material.dart';

import '../theme/app_semantic_colors.dart';

/// Row of five stars to rate something from 1 to 5.
///
/// [value] 0 means no star chosen yet. Without [onChanged] it is read only.
class StarRating extends StatelessWidget {
  const StarRating({
    required this.value,
    super.key,
    this.onChanged,
    this.size = 40,
  }) : assert(value >= 0 && value <= maxStars);

  static const maxStars = 5;

  final int value;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final filled = semantic.star;
    final empty = semantic.muted;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var star = 1; star <= maxStars; star++)
          Semantics(
            label: star == 1 ? '1 estrela' : '$star estrelas',
            selected: star <= value,
            button: onChanged != null,
            excludeSemantics: true,
            child: InkResponse(
              key: Key('star_$star'),
              radius: size * 0.6,
              onTap: onChanged == null ? null : () => onChanged!(star),
              child: Padding(
                padding: EdgeInsets.all(size * 0.1),
                child: Icon(
                  star <= value
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: size,
                  color: star <= value ? filled : empty,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
