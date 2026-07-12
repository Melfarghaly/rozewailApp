import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/models/OnBordingModel.dart';
import '../auth/homelogine.dart';
import 'widgets/onboarding_controls.dart';
import 'widgets/onboarding_page_item.dart';

class OnBording extends StatefulWidget {
  const OnBording({super.key});

  @override
  State<OnBording> createState() => _OnBordingState();
}

class _OnBordingState extends State<OnBording> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToNext() {
    if (_currentIndex < listOfItems.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skipToLast() {
    _pageController.animateToPage(
      listOfItems.length - 1,
      duration: const Duration(milliseconds: 600),
      curve: Curves.fastOutSlowIn,
    );
  }

  void _navigateToHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const loginhome()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isTablet = size.width >= AppSizes.tabletMin;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // ── Skip button top-right ────────────────────────────────
            Align(
              alignment: AlignmentDirectional.topEnd,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.md,
                  vertical: AppSizes.sm,
                ),
                child: AnimatedOpacity(
                  opacity: _currentIndex < listOfItems.length - 1 ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: TextButton(
                    onPressed: _skipToLast,
                    child: Text(
                      'تخطى',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: AppSizes.fontSm,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Pages ────────────────────────────────────────────────
            Expanded(
              child: isTablet
                  ? _TabletLayout(
                      currentIndex: _currentIndex,
                      pageController: _pageController,
                      onIndexChanged: (i) =>
                          setState(() => _currentIndex = i),
                    )
                  : _MobileLayout(
                      pageController: _pageController,
                      onIndexChanged: (i) =>
                          setState(() => _currentIndex = i),
                    ),
            ),

            // ── Indicator ────────────────────────────────────────────
            OnboardingIndicator(
              count: listOfItems.length,
              currentIndex: _currentIndex,
            ),

            const SizedBox(height: AppSizes.md),

            // ── Bottom actions ────────────────────────────────────────
            OnboardingBottomActions(
              currentIndex: _currentIndex,
              pageCount: listOfItems.length,
              onNext: _goToNext,
              onSkip: _skipToLast,
              onStart: _navigateToHome,
            ),
          ],
        ),
      ),
    );
  }
}

/// Phone layout: full-width page view
class _MobileLayout extends StatelessWidget {
  const _MobileLayout({
    required this.pageController,
    required this.onIndexChanged,
  });

  final PageController pageController;
  final void Function(int) onIndexChanged;

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: pageController,
      itemCount: listOfItems.length,
      onPageChanged: onIndexChanged,
      physics: const BouncingScrollPhysics(),
      itemBuilder: (_, index) => OnboardingPageItem(item: listOfItems[index]),
    );
  }
}

/// Tablet layout: image on left, text on right
class _TabletLayout extends StatelessWidget {
  const _TabletLayout({
    required this.currentIndex,
    required this.pageController,
    required this.onIndexChanged,
  });

  final int currentIndex;
  final PageController pageController;
  final void Function(int) onIndexChanged;

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: pageController,
      itemCount: listOfItems.length,
      onPageChanged: onIndexChanged,
      itemBuilder: (_, index) {
        final item = listOfItems[index];
        return Padding(
          padding: const EdgeInsets.all(AppSizes.xl),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
                    ),
                    borderRadius: BorderRadius.circular(AppSizes.radiusXl),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.xl),
                    child: Image.asset(item.img, fit: BoxFit.contain),
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.xl),
              Expanded(
                child: OnboardingPageItem(item: item),
              ),
            ],
          ),
        );
      },
    );
  }
}
