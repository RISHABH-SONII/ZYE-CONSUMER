import 'package:equatable/equatable.dart';
import '../../domain/entities/language.dart';

enum OnboardingStatus { initial, loading, loaded, error, saved }

class OnboardingState extends Equatable {
  final OnboardingStatus status;
  final List<Language> allLanguages;
  final List<Language> filteredLanguages;
  final int currentPage;
  final int totalPages;
  final int selectedIndex;
  final String? errorMessage;

  const OnboardingState({
    required this.status,
    required this.allLanguages,
    required this.filteredLanguages,
    required this.currentPage,
    required this.totalPages,
    required this.selectedIndex,
    this.errorMessage,
  });

  factory OnboardingState.initial() => const OnboardingState(
        status: OnboardingStatus.initial,
        allLanguages: [],
        filteredLanguages: [],
        currentPage: 0,
        totalPages: 3,
        selectedIndex: -1,
      );

  OnboardingState copyWith({
    OnboardingStatus? status,
    List<Language>? allLanguages,
    List<Language>? filteredLanguages,
    int? currentPage,
    int? totalPages,
    int? selectedIndex,
    String? errorMessage,
  }) {
    return OnboardingState(
      status: status ?? this.status,
      allLanguages: allLanguages ?? this.allLanguages,
      filteredLanguages: filteredLanguages ?? this.filteredLanguages,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        allLanguages,
        filteredLanguages,
        currentPage,
        totalPages,
        selectedIndex,
        errorMessage
      ];
}
