import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:zye/core/config/navigation/all_direction_navigator.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/constants/app_strings.dart';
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

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToLanguageScreen(BuildContext context) {
   // context.pushReplacement('/onboarding/language');
    GeneralNavigator(
      context: context,
      page: BlocProvider(
        create: (context) => OnboardingBloc(
          repository: context.read<LocalLanguageRepository>(),
        )..add(LoadLanguages()),
        child: const LanguageSelectionScreen(),
      ),
    ).navigateFromRight();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocConsumer<OnboardingBloc, OnboardingState>(
        listenWhen: (previous, current) => previous.currentPage != current.currentPage,
        listener: (context, state) {
          if (_pageController.hasClients && _pageController.page?.round() != state.currentPage) {
            _pageController.animateToPage(
              state.currentPage,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          }
        },
        builder: (context, state) {
          final bloc = context.read<OnboardingBloc>();
          return Stack(
            children: [
              // Animated PageView
              PageView.builder(
                controller: _pageController,
                itemCount: 3,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (index) {
                  bloc.add(OnboardingPageChanged(index));
                },
                itemBuilder: (context, index) {
                  return AnimatedBuilder(
                    animation: _pageController,
                    builder: (context, child) {
                      double value = 1.0;
                      if (_pageController.hasClients &&
                          _pageController.position.hasContentDimensions) {
                        final page = _pageController.page ?? _pageController.initialPage.toDouble();
                        value = (page - index).clamp(-1.0, 1.0);
                        value = (1 - (value.abs() * 0.5)).clamp(0.0, 1.0);
                      }
                      return Transform.scale(
                        scale: value,
                        child: Opacity(opacity: value, child: child),
                      );
                    },
                    child: _buildOnboardingPage(context, index, state.currentPage),
                  );
                },
              ),

              Positioned(
                top: 50,
                right: 20,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (state.currentPage < state.totalPages - 1) {
                      final last = state.totalPages - 1;
                      _pageController.animateToPage(
                        last,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                      );
                      bloc.add
                        (OnboardingPageChanged(last));
                      Future.delayed(const Duration(milliseconds: 800),() =>
                          _navigateToLanguageScreen(context));
                    } else {
                      _navigateToLanguageScreen(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC359),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    elevation: 4,
                  ),
                  icon: Icon(
                    state.currentPage < state.totalPages - 1
                        ? Icons.skip_next_rounded
                        : Icons.arrow_forward_ios_rounded,
                    size: 16,color: Colors.black,
                  ),
                  label: Text(
                    state.currentPage < state.totalPages - 1 ? AppStrings.skip : AppStrings.next,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

Widget _buildOnboardingPage(BuildContext context, int pageIndex, int currentPage) {
  return Stack(
    children: [
      Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.6,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    AppImages.car,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 60,
                  left: 40,
                  child: Image.asset(
                    AppImages.blackIcon,
                    width: 40,
                    height: 30,
                    fit: BoxFit.contain,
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
              ],
            ),
          ),
          Container(
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromARGB(255, 255, 195, 89),
                  Color.fromARGB(255, 255, 195, 89),
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(40),
              ),
            ),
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
                        child: Image.asset(
                          AppImages.zyeLogoWhite,
                          width: 50,
                          height: 40,
                          fit: BoxFit.contain,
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
                          ).copyWith(fontSize: MediaQuery.of(context).size.width <300 ? 42 : 50),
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
                            (index) => buildPageIndicator(index == currentPage),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );
}

Widget buildPageIndicator(bool isActive) {
  return AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    margin: const EdgeInsets.symmetric(horizontal: 4),
    width: isActive ? 40 : 16,
    height: 8,
    decoration: BoxDecoration(
      color: isActive ? Colors.white : const Color.fromARGB(255, 15, 64, 87).withOpacity(0.5),
      borderRadius: BorderRadius.circular(4),
    ),
  );
}
