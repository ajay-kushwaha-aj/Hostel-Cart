import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/brand_logo.dart';
import '../../auth/presentation/auth_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentIndex = 0;

  static const _slides = [
    (
      image: 'assets/images/onboarding_group.jpg',
      tag: 'COLLABORATIVE CART',
      title: 'Shop Together.\nSave Together.',
      body: 'Combine everyday essentials with hostel mates to hit your Target without buying unnecessary items.',
    ),
    (
      image: 'assets/images/onboarding_privacy.jpg',
      tag: 'PRIVACY FIRST',
      title: 'Private Cart Mode\nBuilt In.',
      body: 'Hide your product names, quantities, links, and notes from other members. Share only with explicit order-specific consent.',
    ),
    (
      image: 'assets/images/onboarding_split.jpg',
      tag: 'FAIR BILLING',
      title: 'Exact Integer-Paise\nCost Splitting.',
      body: 'Split eligible delivery and platform charges equally, proportionally, or custom — zero rounding guesswork.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(String route) {
    ref.read(authControllerProvider.notifier).completeOnboarding();
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isLast = _currentIndex == _slides.length - 1;
    // Pure white canvas in Light Mode so frameless 3D illustrations blend seamlessly.
    final canvasColor = isDark ? colors.surface : Colors.white;

    return Scaffold(
      backgroundColor: canvasColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxHeight < 680;
            final artSize = isCompact
                ? 245.0
                : (constraints.maxWidth * 0.78).clamp(260.0, 325.0);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const BrandLogo(
                            size: 38,
                            padding: 2,
                            borderRadius: 10,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'HostelCart',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: () => _goTo('/login'),
                        child: const Text('Skip'),
                      ),
                    ],
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      onPageChanged: (index) =>
                          setState(() => _currentIndex = index),
                      itemBuilder: (context, index) {
                        final slide = _slides[index];
                        return Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Column(
                              children: [
                                SizedBox(height: isCompact ? 14 : 26),
                                Text(
                                  slide.title,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.headlineLarge
                                      ?.copyWith(
                                        fontSize: isCompact ? 25 : 30,
                                        height: 1.18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                SizedBox(height: isCompact ? 8 : 12),
                                // Frameless large 3D illustration centered between heading and statement
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: artSize,
                                        maxHeight: artSize,
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          isDark ? 28 : 0,
                                        ),
                                        child: Image.asset(
                                          slide.image,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: isCompact ? 10 : 16),
                                // Body statement BELOW the illustration with generous breathing room
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Text(
                                    slide.body,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      fontSize: isCompact ? 14 : 15.5,
                                      color: colors.onSurfaceVariant,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                                SizedBox(height: isCompact ? 12 : 20),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (index) {
                      final active = index == _currentIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? colors.primary
                              : colors.outlineVariant,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: isCompact ? 14 : 22),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      children: [
                        FilledButton(
                          onPressed: () {
                            if (isLast) {
                              _goTo('/register');
                            } else {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOutCubic,
                              );
                            }
                          },
                          child: Text(isLast ? 'Get Started' : 'Continue'),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: () => _goTo('/login'),
                          child: const Text('I already have an account'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
