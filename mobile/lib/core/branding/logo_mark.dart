import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Code-drawn MarketExplorer brand mark: a magnifying glass framing a
/// scalloped-awning storefront with a location-pin teardrop at the handle tip.
class LogoMark extends StatelessWidget {
  const LogoMark({
    super.key,
    this.size = 64,
    this.progress = 1.0,
  });

  /// Square bounding box size in logical pixels.
  final double size;

  /// Animation progress from `0.0` (blank) to `1.0` (fully drawn).
  final double progress;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LogoMarkPainter(
          progress: progress.clamp(0.0, 1.0),
          primaryColor: colorScheme.primary,
          primaryContainerColor: colorScheme.primaryContainer,
          onPrimaryContainerColor: colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  const _LogoMarkPainter({
    required this.progress,
    required this.primaryColor,
    required this.primaryContainerColor,
    required this.onPrimaryContainerColor,
  });

  final double progress;
  final Color primaryColor;
  final Color primaryContainerColor;
  final Color onPrimaryContainerColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || size.isEmpty) return;

    final s = math.min(size.width, size.height);
    final ringCenter = Offset(s * 0.43, s * 0.42);
    final ringRadius = s * 0.30;
    final strokeWidth = s * 0.072;

    // 1. Magnifying-glass ring (0% - 40%, easeOutCubic)
    final ringT = Curves.easeOutCubic.transform((progress / 0.40).clamp(0.0, 1.0));
    if (ringT > 0) {
      final ringPath = Path()
        ..addOval(Rect.fromCircle(center: ringCenter, radius: ringRadius));
      final ringPaint = Paint()
        ..color = primaryColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final extracted = _extractPath(ringPath, ringT);
      canvas.drawPath(extracted, ringPaint);
    }

    // 2. Storefront inside the ring (35% - 65%, easeOutBack with stagger)
    final shopT = ((progress - 0.35) / 0.30).clamp(0.0, 1.0);
    if (shopT > 0) {
      final bodyT = Curves.easeOutBack.transform(shopT);
      final clampedOpacity = shopT.clamp(0.0, 1.0);

      // Shop body
      final bodyRect = Rect.fromLTRB(
        s * 0.28,
        s * 0.41,
        s * 0.58,
        s * 0.57,
      );
      final bodyPath = Path()
        ..addRRect(
          RRect.fromRectAndCorners(
            bodyRect,
            bottomLeft: Radius.circular(s * 0.03),
            bottomRight: Radius.circular(s * 0.03),
          ),
        );

      canvas.save();
      canvas.translate(bodyRect.center.dx, bodyRect.bottom);
      canvas.scale(1.0, bodyT.clamp(0.0, 1.15));
      canvas.translate(-bodyRect.center.dx, -bodyRect.bottom);

      canvas.drawPath(
        bodyPath,
        Paint()
          ..color = primaryContainerColor.withValues(alpha: clampedOpacity)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        bodyPath,
        Paint()
          ..color = onPrimaryContainerColor.withValues(alpha: clampedOpacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.028
          ..strokeJoin = StrokeJoin.round,
      );

      // Door
      final doorRect = Rect.fromLTRB(
        s * 0.39,
        s * 0.47,
        s * 0.47,
        s * 0.57,
      );
      final doorPath = Path()
        ..addRRect(
          RRect.fromRectAndCorners(
            doorRect,
            topLeft: Radius.circular(s * 0.03),
            topRight: Radius.circular(s * 0.03),
          ),
        );
      canvas.drawPath(
        doorPath,
        Paint()
          ..color = primaryColor.withValues(alpha: clampedOpacity)
          ..style = PaintingStyle.fill,
      );
      canvas.restore();

      // Scalloped awning (4 staggered scallops)
      const scallopCount = 4;
      final awningLeft = s * 0.255;
      final awningRight = s * 0.605;
      final awningTop = s * 0.335;
      final awningMid = s * 0.385;
      final scallopW = (awningRight - awningLeft) / scallopCount;
      final scallopR = scallopW / 2;

      for (var i = 0; i < scallopCount; i++) {
        final staggerStart = 0.35 + i * 0.05;
        final rawT = ((progress - staggerStart) / 0.20).clamp(0.0, 1.0);
        if (rawT <= 0) continue;

        final scaleT = Curves.easeOutBack.transform(rawT);
        final left = awningLeft + i * scallopW;
        final right = left + scallopW;
        final centerX = left + scallopR;

        final scallopPath = Path()
          ..moveTo(left, awningTop)
          ..lineTo(right, awningTop)
          ..lineTo(right, awningMid)
          ..arcToPoint(
            Offset(left, awningMid),
            radius: Radius.circular(scallopR),
            clockwise: true,
          )
          ..close();

        canvas.save();
        canvas.translate(centerX, awningTop);
        canvas.scale(scaleT, scaleT);
        canvas.translate(-centerX, -awningTop);

        final fillColor = i.isEven
            ? primaryColor
            : onPrimaryContainerColor.withValues(alpha: 0.85);
        canvas.drawPath(
          scallopPath,
          Paint()
            ..color = fillColor
            ..style = PaintingStyle.fill,
        );
        canvas.restore();
      }
    }

    // 3. Handle & location-pin teardrop (60% - 80%, bounce)
    final handleStart = Offset(
      ringCenter.dx + ringRadius * math.cos(math.pi / 4),
      ringCenter.dy + ringRadius * math.sin(math.pi / 4),
    );
    final handleEnd = Offset(s * 0.72, s * 0.71);

    final pinT = ((progress - 0.60) / 0.20).clamp(0.0, 1.0);
    if (pinT > 0) {
      // Handle draws cleanly first
      final handleT = (pinT * 2.0).clamp(0.0, 1.0);
      final handlePath = Path()
        ..moveTo(handleStart.dx, handleStart.dy)
        ..lineTo(handleEnd.dx, handleEnd.dy);
      canvas.drawPath(
        _extractPath(handlePath, handleT),
        Paint()
          ..color = primaryColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );

      // Teardrop pin drops with bounce
      final bounceT = Curves.bounceOut.transform(pinT);
      final dropOffset = (1.0 - bounceT) * (-s * 0.10);
      final pinCenter = Offset(s * 0.79, s * 0.76 + dropOffset);
      final pinR = s * 0.085;

      final teardrop = Path()
        ..moveTo(pinCenter.dx, pinCenter.dy + pinR * 1.65)
        ..cubicTo(
          pinCenter.dx - pinR * 1.35,
          pinCenter.dy + pinR * 0.45,
          pinCenter.dx - pinR * 1.15,
          pinCenter.dy - pinR * 1.05,
          pinCenter.dx,
          pinCenter.dy - pinR * 1.05,
        )
        ..cubicTo(
          pinCenter.dx + pinR * 1.15,
          pinCenter.dy - pinR * 1.05,
          pinCenter.dx + pinR * 1.35,
          pinCenter.dy + pinR * 0.45,
          pinCenter.dx,
          pinCenter.dy + pinR * 1.65,
        )
        ..close();

      final hole = Path()
        ..addOval(
          Rect.fromCircle(
            center: Offset(pinCenter.dx, pinCenter.dy - pinR * 0.15),
            radius: pinR * 0.36,
          ),
        );

      final pinPath = Path.combine(PathOperation.difference, teardrop, hole);
      canvas.drawPath(
        pinPath,
        Paint()
          ..color = primaryColor
          ..style = PaintingStyle.fill,
      );
    }
  }

  Path _extractPath(Path source, double fraction) {
    final result = Path();
    for (final metric in source.computeMetrics()) {
      result.addPath(
        metric.extractPath(0, metric.length * fraction),
        Offset.zero,
      );
    }
    return result;
  }

  @override
  bool shouldRepaint(covariant _LogoMarkPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.primaryContainerColor != primaryContainerColor ||
        oldDelegate.onPrimaryContainerColor != onPrimaryContainerColor;
  }
}
