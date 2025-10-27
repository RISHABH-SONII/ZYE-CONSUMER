import 'package:equatable/equatable.dart';

abstract class OnboardingEvent extends Equatable {
  const OnboardingEvent();

  @override
  List<Object?> get props => [];
}

class LoadLanguages extends OnboardingEvent {}

class SearchLanguages extends OnboardingEvent {
  final String query;
  const SearchLanguages(this.query);

  @override
  List<Object?> get props => [query];
}

class SelectLanguage extends OnboardingEvent {
  final int index;
  const SelectLanguage(this.index);

  @override
  List<Object?> get props => [index];
}

class ConfirmSelection extends OnboardingEvent {}

class OnboardingPageChanged extends OnboardingEvent {
  final int pageIndex;
  const OnboardingPageChanged(this.pageIndex);

  @override
  List<Object?> get props => [pageIndex];
}
