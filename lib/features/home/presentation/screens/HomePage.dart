import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/constants/app_strings.dart';

import '../../../../core/config/navigation/all_direction_navigator.dart';
import '../../../../core/widgets/app_background.dart';
import 'package:flutter/material.dart';
import '../../../dashboard/dashboard.dart';
import '../../../travel/presentation/travels_page.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_events.dart';
import '../bloc/home_state.dart';
import '../widgets/home_page_header.dart';
import '../widgets/service_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(HomeStarted());
    context.read<HomeBloc>().add(HomeAutoScrollTriggered());
    _pageController = PageController(); // initialPage is optional
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeBloc, HomeState>(
     listenWhen: (prev, curr) => prev.currentPage != curr.currentPage,
      listener: (context, state) {
        if (!_pageController.hasClients) return;

        final next = state.currentPage;

        _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      },
      builder: (context, state) {
        // WidgetsBinding.instance.addPostFrameCallback((_) {
        //   if (!_pageController.hasClients) return;
        //
        //   final nextPage = state.currentPage;
        //
        //   if (nextPage == 0 && _pageController.page != 0) {
        //     _pageController.jumpToPage(0);
        //   } else {
        //     // Animate normally
        //     _pageController.animateToPage(
        //       nextPage,
        //       duration: const Duration(milliseconds: 500),
        //       curve: Curves.easeInOut,
        //     );
        //   }
        // });

        if (state.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return Scaffold(
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              AppBackground(child: Container()),
              // Header
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: InkWell(
                  onTap: () => context.go(Dashboard.tabs[3]),
                  child: HomePageHeader(
                    height: 240,
                    userName: state.userName,
                    userPhone: state.userPhone,
                  ),
                ),
              ),
              // Main content (carousel + service cards)
              Positioned(
                top: 140,
                left: 0,
                right: 0,
                bottom: 0,
                child: ListView(
                  padding: const EdgeInsets.only(top: 0, bottom: 90),
                  children: [
                    // Carousel PageView
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: SizedBox(
                        height: 200,
                        child: NotificationListener<ScrollNotification>(
                          onNotification: (scroll) {
                            if (scroll is ScrollStartNotification) {
                              context.read<HomeBloc>().add(CarouselUserScrollStart());
                            } else if (scroll is ScrollEndNotification) {
                              context.read<HomeBloc>().add(CarouselUserScrollEnd());
                            }
                            return false;
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(32),
                            child: PageView.builder(
                              controller: _pageController,
                              onPageChanged: (value) => context
                                  .read<HomeBloc>()
                                  .add(HomePageChanged(value)),
                              itemCount: state.carouselImages.length,
                              itemBuilder: (context, index) {
                                return Image.asset(
                                  state.carouselImages[index],
                                  height: 200,
                                  fit: BoxFit.fitWidth,
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Carousel indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        state.carouselImages.length,
                            (index) => Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: state.currentPage == index
                                ? const Color.fromRGBO(16, 50, 124, 1.0)
                                : Colors.grey[300],
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Service cards
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              context.push('/home/travels');
                            },
                            child: const ServiceCard(
                              color: Color.fromARGB(202, 22, 116, 137),
                              rating: 4.8,
                              reviews: 1743,
                              title: AppStrings.homeTravelTitle,
                              subtitle: AppStrings.homeTravelSubtitle,
                              isHighlighted: true,
                              bookmarkColor: Color(0xFF167489),
                              imagePath: AppImages.travelImage,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const ServiceCard(
                            color: Colors.white,
                            rating: 4.6,
                            reviews: 1287,
                            title: AppStrings.homeFoodTitle,
                            subtitle: AppStrings.homeFoodSubtitle,
                            imagePath: AppImages.homeService,
                            showBookmark: false,
                            isComingSoon: true,
                          ),
                          const SizedBox(height: 20),
                          const ServiceCard(
                            color: Colors.white,
                            rating: 4.9,
                            reviews: 3284,
                            title: AppStrings.homeEntertainmentTitle,
                            subtitle: AppStrings.homeEntertainmentSubtitle,
                            imagePath: AppImages.entertainmentImage,
                            showBookmark: false,
                            isComingSoon: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}