import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class CivQuizLogo extends StatelessWidget {
  const CivQuizLogo({
    super.key,
    this.size = 112,
    this.showWordmark = false,
    this.onDarkBackground = true,
  });

  final double size;
  final bool showWordmark;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final textColor = onDarkBackground ? AppColors.white : AppColors.navy;
    final subtextColor = onDarkBackground
        ? AppColors.white.withValues(alpha: 0.78)
        : AppColors.mutedLight;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(size),
                painter: _TricolorRingPainter(
                  strokeWidth: size * 0.065,
                  outlineWhiteSegment: !onDarkBackground,
                ),
              ),
              Container(
                width: size * 0.74,
                height: size * 0.74,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: onDarkBackground ? AppColors.white : AppColors.navy,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navyDark.withValues(alpha: 0.28),
                      blurRadius: size * 0.16,
                      offset: Offset(0, size * 0.06),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.account_balance_rounded,
                  size: size * 0.4,
                  color: onDarkBackground ? AppColors.navy : AppColors.white,
                ),
              ),
              Positioned(
                right: size * 0.11,
                bottom: size * 0.11,
                child: Container(
                  width: size * 0.26,
                  height: size * 0.26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.green,
                    border: Border.all(
                      color: onDarkBackground
                          ? AppColors.navy
                          : AppColors.white,
                      width: size * 0.025,
                    ),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: size * 0.15,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showWordmark) ...[
          SizedBox(height: size * 0.2),
          Text(
            'CivQuiz',
            style: TextStyle(
              fontSize: size * 0.3,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: textColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Offline civic & quiz learning',
            style: TextStyle(
              fontSize: size * 0.13,
              fontWeight: FontWeight.w500,
              color: subtextColor,
            ),
          ),
        ],
      ],
    );
  }
}

class _TricolorRingPainter extends CustomPainter {
  const _TricolorRingPainter({
    required this.strokeWidth,
    required this.outlineWhiteSegment,
  });

  final double strokeWidth;
  final bool outlineWhiteSegment;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    const gap = 0.14;
    const sweep = (2 * math.pi / 3) - gap;

    final segments = [
      (start: -math.pi / 2 + gap / 2, color: AppColors.saffron),
      (start: -math.pi / 2 + (2 * math.pi / 3) + gap / 2, color: AppColors.white),
      (start: -math.pi / 2 + (4 * math.pi / 3) + gap / 2, color: AppColors.green),
    ];

    for (final segment in segments) {
      if (outlineWhiteSegment && segment.color == AppColors.white) {
        final borderPaint = Paint()
          ..color = AppColors.borderLight
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth + 1.5
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(rect, segment.start, sweep, false, borderPaint);
      }

      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, segment.start, sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TricolorRingPainter oldDelegate) {
    return oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.outlineWhiteSegment != outlineWhiteSegment;
  }
}
