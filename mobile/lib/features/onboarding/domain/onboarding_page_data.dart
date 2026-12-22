/// Static metadata for a single onboarding page.
class OnboardingPageData {
  const OnboardingPageData({
    required this.imageAsset,
    required this.title,
    required this.description,
  });

  final String imageAsset;
  final String title;
  final String description;
}

const onboardingPages = <OnboardingPageData>[
  OnboardingPageData(
    imageAsset: 'assets/onboarding/onboarding_1_search.png',
    title: 'Search before you go',
    description:
        'Find products and services from local shops without leaving home.',
  ),
  OnboardingPageData(
    imageAsset: 'assets/onboarding/onboarding_2_business.png',
    title: 'Compare prices',
    description:
        'See the same item from different shops side by side and spot the cheapest.',
  ),
  OnboardingPageData(
    imageAsset: 'assets/onboarding/onboarding_3_business.png',
    title: 'Grow your business',
    description:
        'List your products and services and get found by nearby customers.',
  ),
];
