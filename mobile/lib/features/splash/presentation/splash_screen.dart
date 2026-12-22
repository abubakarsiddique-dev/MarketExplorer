import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/branding/logo_mark.dart';
import '../../../core/responsive/responsive_sizer.dart';

/// Animated launch splash screen displaying [LogoMark], wordmark, and tagline.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 2600),
  });

  /// Called once the splash animation completes.
  final VoidCallback onFinished;

  /// Total splash duration. Injectable so tests can pass a short duration.
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _wordmark = 'MarketExplorer';
  static const _tagline = 'Search first, travel second';

  late final AnimationController _controller;
  bool _started = false;
  bool _finished = false;
  bool _disableAnimations = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_finished) {
        _finished = true;
        widget.onFinished();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    _disableAnimations = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_disableAnimations) {
      final reduced = widget.duration < const Duration(milliseconds: 300)
          ? widget.duration
          : const Duration(milliseconds: 300);
      _controller.duration = reduced;
    }
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final minDim = math.min(constraints.maxWidth, constraints.maxHeight);
            final logoSize = math.min(minDim * 0.34, 140.adaptSize);
            final glowSize = logoSize * 1.9;

            return Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = _disableAnimations ? 1.0 : _controller.value;
                  final pulse = _disableAnimations
                      ? 0.20
                      : 0.12 + 0.14 * math.sin(t * math.pi);
                  final taglineT = _disableAnimations
                      ? 1.0
                      : Curves.easeOut.transform(
                          ((t - 0.85) / 0.15).clamp(0.0, 1.0),
                        );

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: glowSize,
                            height: glowSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  colorScheme.primary.withValues(alpha: pulse),
                                  colorScheme.primary.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                          LogoMark(size: logoSize, progress: t),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      _AnimatedWordmark(
                        text: _wordmark,
                        progress: t,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Opacity(
                        opacity: taglineT,
                        child: Text(
                          _tagline,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AnimatedWordmark extends StatelessWidget {
  const _AnimatedWordmark({
    required this.text,
    required this.progress,
    required this.style,
  });

  final String text;
  final double progress;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final chars = text.split('');
    final count = chars.length;
    // Wordmark animates from 65% to 95%.
    const start = 0.65;
    const span = 0.30;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          Builder(
            builder: (context) {
              final charStart = start + (span * 0.65) * (i / count);
              final charEnd = (charStart + span * 0.35).clamp(0.0, 0.95);
              final raw = ((progress - charStart) / (charEnd - charStart))
                  .clamp(0.0, 1.0);
              final eased = Curves.easeOutCubic.transform(raw);

              return Opacity(
                opacity: eased,
                child: Transform.translate(
                  offset: Offset(0, (1.0 - eased) * 10.h),
                  child: Text(chars[i], style: style),
                ),
              );
            },
          ),
      ],
    );
  }
}
