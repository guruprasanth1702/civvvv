import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class TricolorAccentBar extends StatelessWidget {
  const TricolorAccentBar({
    super.key,
    this.height = 4,
    this.borderRadius = const BorderRadius.all(Radius.circular(999)),
  });

  final double height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: height,
        child: const Row(
          children: [
            Expanded(child: ColoredBox(color: AppColors.saffron)),
            Expanded(child: ColoredBox(color: AppColors.white)),
            Expanded(child: ColoredBox(color: AppColors.green)),
          ],
        ),
      ),
    );
  }
}
