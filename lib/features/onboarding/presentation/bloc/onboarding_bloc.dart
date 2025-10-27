import 'package:bloc/bloc.dart';
import '../../domain/entities/language.dart';
import '../../data/repositories/language_repository.dart';
import 'onboarding_state.dart';
import 'onboarding_event.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  final LanguageRepository repository;

  OnboardingBloc({required this.repository})
      : super(OnboardingState.initial()) {
    on<LoadLanguages>(_onLoadLanguages);
    on<SearchLanguages>(_onSearchLanguages);
    on<SelectLanguage>(_onSelectLanguage);
    on<ConfirmSelection>(_onConfirmSelection);
    on<OnboardingPageChanged>(_onPageChanged);

  }

  Future<void> _onLoadLanguages(
      LoadLanguages event, Emitter<OnboardingState> emit) async {
    emit(state.copyWith(status: OnboardingStatus.loading));
    try {
      final all = await repository.fetchAllLanguages();
      final persisted = await repository.getPersistedSelectedLanguage();
      int preselectIndex = -1;
      if (persisted != null) {
        preselectIndex = all.indexWhere((l) => l.code == persisted.code);
      }

      emit(state.copyWith(
        status: OnboardingStatus.loaded,
        allLanguages: all,
        filteredLanguages: List<Language>.from(all),
        selectedIndex: preselectIndex >= 0 ? preselectIndex : 0,
      ));
    } catch (e) {
      emit(state.copyWith(
          status: OnboardingStatus.error,
          errorMessage: e.toString(),
          allLanguages: [],
          filteredLanguages: [],
          selectedIndex: -1));
    }
  }

  void _onSearchLanguages(
      SearchLanguages event, Emitter<OnboardingState> emit) {
    final query = event.query.toLowerCase().trim();
    List<Language> filtered;
    if (query.isEmpty) {
      filtered = List<Language>.from(state.allLanguages);
    } else {
      final exact = <Language>[];
      final starts = <Language>[];
      final contains = <Language>[];

      for (final language in state.allLanguages) {
        final lower = language.name.toLowerCase();
        if (lower == query) {
          exact.add(language);
        } else if (lower.startsWith(query)) {
          starts.add(language);
        } else if (lower.contains(query)) {
          contains.add(language);
        }
      }

      filtered = [...exact, ...starts, ...contains];
    }

    final selIndex = filtered.isNotEmpty ? 0 : -1;

    emit(state.copyWith(filteredLanguages: filtered, selectedIndex: selIndex));
  }

  void _onSelectLanguage(SelectLanguage event, Emitter<OnboardingState> emit) {
    final idx = event.index;
    if (idx < 0 || idx >= state.filteredLanguages.length) return;
    emit(state.copyWith(selectedIndex: idx));
  }

  Future<void> _onConfirmSelection(
      ConfirmSelection event, Emitter<OnboardingState> emit) async {
    if (state.selectedIndex < 0 ||
        state.selectedIndex >= state.filteredLanguages.length) {
      emit(state.copyWith(
          status: OnboardingStatus.error,
          errorMessage: 'No language selected'));
      return;
    }

    final selected = state.filteredLanguages[state.selectedIndex];

    emit(state.copyWith(status: OnboardingStatus.loading));
    try {
      await repository.persistSelectedLanguage(selected);
      emit(state.copyWith(status: OnboardingStatus.saved));
    } catch (e) {
      emit(state.copyWith(
          status: OnboardingStatus.error, errorMessage: e.toString()));
    }
  }


  void _onPageChanged(OnboardingPageChanged event, Emitter<OnboardingState> emit) {
    emit(state.copyWith(currentPage: event.pageIndex));
  }
}
