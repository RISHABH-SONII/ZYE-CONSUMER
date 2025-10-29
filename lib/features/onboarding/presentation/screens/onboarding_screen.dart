import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zye/core/config/navigation/all_direction_navigator.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/constants/app_strings.dart';
import 'package:zye/core/widgets/forward_button.dart';
import 'package:zye/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import '../../../../core/helpers/responsive_fonts.dart';
import '../../domain/repositories/language_repository_impl.dart';
import '../bloc/onboarding_event.dart';
import '../bloc/onboarding_state.dart';
import 'language_selection_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  Timer? _autoSlideTimer;
  bool _isProgrammaticJump = false;

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      final bloc = context.read<OnboardingBloc>();
      final current = bloc.state.currentPage;
      final total = bloc.state.totalPages;

      if (current < total - 1) {
        final nextPage = current + 1;
        bloc.add(OnboardingPageChanged(nextPage));
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        body: BlocConsumer<OnboardingBloc, OnboardingState>(
          listenWhen: (previous, current) =>
              previous.currentPage != current.currentPage,
          listener: (context, state) {
            final target = state.currentPage;
            if (_pageController.hasClients &&
                _pageController.page?.round() == target) {
              // already there (e.g., after jump)
              _autoSlideTimer?.cancel();
              return;
            }
            if (state.currentPage == state.totalPages - 1) {
              _autoSlideTimer?.cancel();
            }
            _pageController.animateToPage(
              state.currentPage,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
          builder: (context, state) => Stack(
            children: [
              PageView(
                controller: _pageController,
                onPageChanged: (value) {
                  if (_isProgrammaticJump) return; // ignore changes caused by Skip
                  if (value < state.totalPages - 1) {
                    _autoSlideTimer?.cancel();
                    _startAutoSlide();
                  } else {
                    _autoSlideTimer?.cancel();
                  }
                  context
                      .read<OnboardingBloc>()
                      .add(OnboardingPageChanged(value));
                },
                children: [
                  _buildOnboardingPage(context, 0, state.currentPage),
                  _buildOnboardingPage(context, 1, state.currentPage),
                  _buildOnboardingPage(context, 2, state.currentPage)
                ],
              ),
              Positioned(
                right: 16,
                bottom: 16,
                child: IgnorePointer(
                  // only enable when not on last page
                  ignoring: state.currentPage >= state.totalPages - 1,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: (state.currentPage < state.totalPages - 1) ? 1 : 0,
                    child: TextButton(
                      onPressed: () {
                        _autoSlideTimer?.cancel(); // stop any pending auto-advance

                        final bloc = context.read<OnboardingBloc>();
                        final last = bloc.state.totalPages - 1;

                        _isProgrammaticJump = true;
                        _pageController.jumpToPage(last);          // jump directly to page 3
                        bloc.add(OnboardingPageChanged(last));     // sync BLoC state

                        // Allow normal handling again on the next microtask
                        Future.microtask(() => _isProgrammaticJump = false);
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                        backgroundColor: Colors.black.withOpacity(0.6),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Skip'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ));
  }
}

Widget _buildOnboardingPage(BuildContext context,int pageIndex, int currentPage) {
  return Stack(
    children: [
      Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.6,
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width,
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: Image.asset(
                      AppImages.car,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                ),
                Positioned(
                  top: 60,
                  left: 40,
                  child: SizedBox(
                    width: 40,
                    height: 30,
                    child: Image.asset(
                      AppImages.blackIcon,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Positioned(
                  top: 69,
                  left: 75,
                  child: Text(
                    AppStrings.appName,
                    style: ResponsiveFonts.titleMedium(context).copyWith(
                      color: Colors.black,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                if (currentPage == 2)
                  Positioned(
                      top: 60,
                      right: 20,
                      child: ForwardButton(
                        onPressed: () {
                          GeneralNavigator(
                              context: context,
                              page: BlocProvider(
                                create: (context) => OnboardingBloc(
                                    repository:
                                        context.read<LocalLanguageRepository>())
                                  ..add(LoadLanguages()),
                                child: const LanguageSelectionScreen(),
                              )).navigateFromRight();

                          // Navigator.pushReplacement(
                          //   context,
                          //   PageRouteBuilder(
                          //     pageBuilder: (context, animation, secondaryAnimation) =>
                          //         const LanguageSelectionScreen(),
                          //     transitionsBuilder:
                          //         (context, animation, secondaryAnimation, child) {
                          //       return SlideTransition(
                          //         position: Tween<Offset>(
                          //           begin: const Offset(1.0, 0.0),
                          //           end: Offset.zero,
                          //         ).animate(animation),
                          //         child: child,
                          //       );
                          //     },
                          //     transitionDuration: const Duration(milliseconds: 500),
                          //   ),
                          // );
                        },
                      ))
              ],
            ),
          ),
          Container(
            width: double.infinity,
            height:
                MediaQuery.of(context).size.height * 0.4, // or whatever fits
            decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.fromARGB(255, 255, 195, 89),
                    Color.fromARGB(255, 255, 195, 89)
                  ],
                ),
                borderRadius:
                    BorderRadius.only(bottomRight: Radius.circular(40))),
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: Image.asset(
                    AppImages.curveBg,
                    fit: BoxFit.fill,
                    width: double.infinity,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Image.asset(
                    AppImages.blueRing,
                    fit: BoxFit.fitWidth,
                    width: double.infinity,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(40.0),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 40,
                        left: 10,
                        child: SizedBox(
                          width: 50,
                          height: 40,
                          child: Image.asset(
                            AppImages.zyeLogoWhite,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 100,
                        left: 20,
                        child: Text(
                          AppStrings.onboardingPrice,
                          style: ResponsiveFonts.whiteText(
                            context,
                            ResponsiveFonts.heroText(context),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 164,
                        left: 20,
                        child: Text(
                          AppStrings.onboardingSubtitle,
                          style: ResponsiveFonts.whiteText(
                            context,
                            ResponsiveFonts.accentText(context),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 40,
                        left: 0,
                        right: 0,
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                                3,
                                (index) =>
                                    buildPageIndicator(index == currentPage))),
                      ),
                    ],
                  ),
                ),
                // Blue ring at the bottom
              ],
            ),
          ),
        ],
      ),
    ],
  );
}

Widget buildPageIndicator(bool isActive) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 4),
    width: isActive ? 40 : 40,
    height: 8,
    decoration: BoxDecoration(
      color: isActive
          ? Colors.white
          : const Color.fromARGB(255, 15, 64, 87).withOpacity(0.7),
      borderRadius: BorderRadius.circular(4),
    ),
  );
}
