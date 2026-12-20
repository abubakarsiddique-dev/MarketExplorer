import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/app_theme.dart';

double _contrastRatio(Color foreground, Color background) {
  final l1 = foreground.computeLuminance();
  final l2 = background.computeLuminance();
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  for (final entry in {
    'light': AppTheme.light,
    'dark': AppTheme.dark,
  }.entries) {
    test('${entry.key} theme text has >= 4.5 contrast on surface and card', () {
      final theme = entry.value;
      final surface = theme.colorScheme.surface;
      final cardColor =
          theme.cardTheme.color ?? theme.colorScheme.surfaceContainerLow;

      final bodyColor =
          theme.textTheme.bodyMedium?.color ?? theme.colorScheme.onSurface;
      final titleColor =
          theme.textTheme.titleMedium?.color ?? theme.colorScheme.onSurface;

      expect(
        _contrastRatio(bodyColor, surface),
        greaterThanOrEqualTo(4.5),
        reason: '${entry.key} bodyMedium on surface',
      );
      expect(
        _contrastRatio(bodyColor, cardColor),
        greaterThanOrEqualTo(4.5),
        reason: '${entry.key} bodyMedium on card',
      );
      expect(
        _contrastRatio(titleColor, surface),
        greaterThanOrEqualTo(4.5),
        reason: '${entry.key} titleMedium on surface',
      );
      expect(
        _contrastRatio(titleColor, cardColor),
        greaterThanOrEqualTo(4.5),
        reason: '${entry.key} titleMedium on card',
      );
    });
  }
}
