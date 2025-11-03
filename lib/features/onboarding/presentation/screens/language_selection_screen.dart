import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/constants/app_strings.dart';

import '../../../../core/helpers/responsive_fonts.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/continue_button.dart';
import '../../../auth/presentation/screens/contact_number_screen.dart';
import '../bloc/onboarding_bloc.dart';
import '../bloc/onboarding_event.dart';
import '../bloc/onboarding_state.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<OnboardingBloc>().add(LoadLanguages());

    _searchController.addListener(() {
      context.read<OnboardingBloc>().add(
            SearchLanguages(_searchController.text),
          );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OnboardingBloc, OnboardingState>(
      listener: (context, state) {
        if (state.status == OnboardingStatus.saved) {
          final selectedLanguage = state.filteredLanguages[state.selectedIndex];
          context.push(
            "/onboarding/contact-number",
            extra: {
              'selectedLanguage': selectedLanguage.name,
            },
          );
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(
          //     builder: (context) => ContactNumberScreen(
          //       selectedLanguage: selectedLanguage.name,
          //     ),
          //   ),
          // );
        }
      },
      builder: (context, state) {
        if (state.status == OnboardingStatus.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state.status == OnboardingStatus.error) {
          return Scaffold(
            body: Center(
              child: Text(
                '${AppStrings.errorPrefix}: ${state.errorMessage}',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }
        if (state.filteredLanguages.isEmpty) {
          return const Scaffold(
            body: Center(child: Text(AppStrings.noLanguagesFound)),
          );
        }
        return Scaffold(
          body: Stack(
            children: [
              AppBackground(
                child: Container(),
              ),
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SimpleAppHeader(
                  height: 200,
                  showBackButton: true,
                ),
              ),
              // White content container
              Positioned(
                top: 180,
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(40),
                      topLeft: Radius.circular(40),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 40, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.selectLanguage,
                        style: ResponsiveFonts.secondaryText(
                          context,
                          ResponsiveFonts.headlineLarge(context).copyWith(
                              color: const Color(0xFF727292),
                              fontWeight: FontWeight.w400),
                        ),
                      ),
                      const SizedBox(height: 25),

                      // Search bar
                      Align(
                        alignment: Alignment.center,
                        child: _buildSearchBar(context),
                      ),

                      const SizedBox(height: 30),
                      // Language buttons grid
                      Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.only(top: 10),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 2.8,
                          ),
                          itemCount: state.filteredLanguages.length,
                          itemBuilder: (context, index) {
                            final lang = state.filteredLanguages[index];
                            final isSelected = index == state.selectedIndex;

                            return GestureDetector(
                              onTap: () {
                                context
                                    .read<OnboardingBloc>()
                                    .add(SelectLanguage(index));
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: isSelected
                                      ? const LinearGradient(
                                          begin: Alignment(-0.5, -1.0),
                                          end: Alignment(1.0, 1.0),
                                          colors: [
                                            Color(0xFF095867),
                                            Color(0xFF10455F),
                                          ],
                                        )
                                      : null,
                                  color: isSelected
                                      ? null
                                      : const Color(0xFFE8E8FF),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Stack(
                                  children: [
                                    // Text
                                    Center(
                                      child: Text(
                                        lang.name,
                                        style:
                                            ResponsiveFonts.titleLarge(context)
                                                .copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: isSelected
                                              ? Colors.white
                                              : Colors.black,
                                        ),
                                      ),
                                    ),
                                    // Tick mark
                                    if (isSelected)
                                      const Positioned(
                                        right: 18,
                                        top: 17.5,
                                        child: CircleAvatar(
                                          radius: 12.5,
                                          backgroundColor: Colors.white,
                                          child: Icon(
                                            Icons.check,
                                            size: 20,
                                            color: Color(0xE734D567),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Bottom "Continue" Button
              Positioned(
                bottom: 30,
                left: 0,
                right: 0,
                child: Center(
                  child: ContinueButton(
                    onPressed: () {
                      context.read<OnboardingBloc>().add(ConfirmSelection());
                    },
                    text: AppStrings.continueText,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.950,
      height: MediaQuery.of(context).size.height * 0.06,
      decoration: BoxDecoration(
        color: const Color(0xFFECECFF),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 20),
              child: TextField(
                controller: _searchController,
                style: ResponsiveFonts.bodySmall(context).copyWith(
                  color: const Color(0xFF2D2D2D),
                ),
                decoration: InputDecoration(
                  hintText: AppStrings.searchHint,
                  hintStyle: ResponsiveFonts.mutedText(
                    context,
                    ResponsiveFonts.bodySmall(context),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),
          Container(
            width: 42,
            height: 40,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFCECEE9),
              borderRadius: BorderRadius.circular(50),
            ),
            child: GestureDetector(
              onTap: () => _searchController.clear(),
              child: Center(
                child: Image.asset(
                    color: Colors.white,
                    height: _searchController.text.isNotEmpty ? 20 : 28,
                    width: 28,
                    _searchController.text.isNotEmpty
                        ? AppImages.delete
                        : AppImages.searchIcon),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
