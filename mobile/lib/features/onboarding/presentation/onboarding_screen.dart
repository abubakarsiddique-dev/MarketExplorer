import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/responsive/responsive_sizer.dart';
import '../data/onboarding_repository.dart';
import '../domain/onboarding_page_data.dart';

/// Three-page first-launch onboarding flow with full-bleed transparent PNGs.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, required this.onCompleted});

  final VoidCallback onCompleted;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;
  double _pageOffset = 0.0;
  bool _isCompleting = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController()
      ..addListener(() {
        if (!_pageController.hasClients) return;
        setState(() {
          _pageOffset = _pageController.page ?? _currentPage.toDouble();
        });
      });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_isCompleting) return;
    _isCompleting = true;
    await ref.read(onboardingSeenProvider.notifier).markSeen();
    if (mounted) {
      widget.onCompleted();
    }
  }

  void _next() {
    if (_currentPage < onboardingPages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isLastPage = _currentPage == onboardingPages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 8.h, 16.w, 0),
              child: Align(
                alignment: Alignment.centerRight,
                child: Visibility(
                  visible: !isLastPage,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: TextButton(
                    onPressed: _finish,
                    child: const Text('Skip'),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: onboardingPages.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final page = onboardingPages[index];
                  final diff = _pageOffset - index;
                  final delta = (1.0 - diff.abs()).clamp(0.0, 1.0);
                  final eased = Curves.easeOutCubic.transform(delta);
                  final scale = 0.84 + 0.16 * eased;
                  final parallaxX = diff * -44.w;
                  final floatY = (1.0 - eased) * 18.h;

                  return Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.w),
                          child: Opacity(
                            opacity: eased,
                            child: Transform.translate(
                              offset: Offset(parallaxX, floatY),
                              child: Transform.scale(
                                scale: scale,
                                child: Image.asset(
                                  page.imageAsset,
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => Center(
                                    child: Container(
                                      padding: EdgeInsets.all(32.adaptSize),
                                      decoration: BoxDecoration(
                                        color: colorScheme.surfaceContainer,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.storefront_outlined,
                                        size: 64.sp,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Opacity(
                          opacity: eased,
                          child: Transform.translate(
                            offset: Offset(0, (1.0 - eased) * 12.h),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  page.title,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  page.description,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 20.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < onboardingPages.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: EdgeInsets.only(right: 6.w),
                          height: 8.adaptSize,
                          width: i == _currentPage ? 22.w : 8.w,
                          decoration: BoxDecoration(
                            color: i == _currentPage
                                ? colorScheme.primary
                                : colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(4.sp),
                          ),
                        ),
                    ],
                  ),
                  FilledButton(
                    onPressed: _next,
                    child: Text(isLastPage ? 'Get started' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
