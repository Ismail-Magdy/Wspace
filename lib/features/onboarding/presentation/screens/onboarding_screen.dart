import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/widgets/custom_button.dart";
import "package:wspace/features/onboarding/presentation/cubit/onboarding_cubit.dart";
import "package:wspace/features/onboarding/presentation/cubit/onboarding_state.dart";
import "package:wspace/features/onboarding/presentation/widgets/onboarding_dots_indicator.dart";
import "package:wspace/features/onboarding/presentation/widgets/onboarding_page_data.dart";
import "package:wspace/features/onboarding/presentation/widgets/onboarding_page_item.dart";
import "package:wspace/features/onboarding/presentation/widgets/onboarding_top_bar.dart";

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  bool _hasPrecached = false;

  static final int _lastPageIndex = onboardingPages.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasPrecached) {
      return;
    }
    _hasPrecached = true;

    // Decode Every Illustration Up Front So Swiping Never Shows An Empty Frame
    for (final page in onboardingPages) {
      precacheImage(
        OnboardingPageItem.illustrationProvider(context, page.image),
        context,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int pageIndex) {
    _pageController.animateToPage(
      pageIndex,
      duration: AppConstants.animationDuration,
      curve: Curves.easeInOut,
    );
  }

  void _onNextPressed(int pageIndex) {
    if (pageIndex == _lastPageIndex) {
      context.read<OnboardingCubit>().completeOnboarding();
    } else {
      _goToPage(pageIndex + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Column(
            children: [
              BlocSelector<OnboardingCubit, OnboardingState, int>(
                selector: (state) => state.pageIndex,
                builder: (context, pageIndex) => OnboardingTopBar(
                  showBack: pageIndex > 0,
                  showSkip: pageIndex < _lastPageIndex,
                  onBack: () => _goToPage(pageIndex - 1),
                  onSkip: context.read<OnboardingCubit>().completeOnboarding,
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: onboardingPages.length,
                  onPageChanged: context.read<OnboardingCubit>().changePage,
                  itemBuilder: (_, index) =>
                      OnboardingPageItem(page: onboardingPages[index]),
                ),
              ),
              BlocSelector<OnboardingCubit, OnboardingState, int>(
                selector: (state) => state.pageIndex,
                builder: (_, pageIndex) => OnboardingDotsIndicator(
                  pageCount: onboardingPages.length,
                  currentIndex: pageIndex,
                ),
              ),
              verticalSpace(64),
              Padding(
                padding: .symmetric(horizontal: 16.w),
                child: BlocBuilder<OnboardingCubit, OnboardingState>(
                  builder: (_, state) => CustomButton(
                    text: state.pageIndex == _lastPageIndex
                        ? "ابدأ الآن"
                        : "التالي",
                    gradient: AppColors.primaryGradient,
                    height: 46.h,
                    borderRadius: 10.r,
                    isLoading: state is OnboardingCompleted,
                    onPressed: () => _onNextPressed(state.pageIndex),
                  ),
                ),
              ),
              verticalSpace(48),
            ],
          ),
        ),
      ),
    );

    return BlocListener<OnboardingCubit, OnboardingState>(
      listenWhen: (_, state) => state is OnboardingCompleted,
      listener: (context, _) => context.pushNamedAndRemoveUntil(
        Routes.authEntryScreen,
        predicate: (_) => false,
      ),
      // The System Back Button Steps Back Through The Pages Before Leaving
      child: BlocSelector<OnboardingCubit, OnboardingState, int>(
        selector: (state) => state.pageIndex,
        builder: (_, pageIndex) => PopScope(
          canPop: pageIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              _goToPage(pageIndex - 1);
            }
          },
          child: content,
        ),
      ),
    );
  }
}
