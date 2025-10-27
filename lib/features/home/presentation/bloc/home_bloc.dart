import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/helpers/database_helper.dart';
import 'home_events.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final DatabaseHelper _dbHelper;
  Timer? _timer;

  HomeBloc(this._dbHelper) : super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomePageChanged>(_onPageChanged);
    on<HomeAutoScrollTriggered>(_onAutoScroll);

  }

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    final images = [
      'assets/images/home.png',
      'assets/images/home.png',
      'assets/images/home.png',
      'assets/images/home.png',
    ];

    emit(state.copyWith(carouselImages: images, isLoading: true));
    try {
      final user = await _dbHelper.getCurrentUser();
      emit(state.copyWith(
        userName: user?['name'],
        userPhone: user?['phone_number'],
        isLoading: false,
      ));
      _timer = Timer.periodic(const Duration(seconds: 4), (_) {
        add(HomeAutoScrollTriggered());
      });
    } catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }

  void _onPageChanged(HomePageChanged event, Emitter<HomeState> emit) {
    emit(state.copyWith(currentPage: event.page));
  }

  void _onAutoScroll(HomeAutoScrollTriggered event, Emitter<HomeState> emit) {
    if (state.carouselImages.isEmpty) return;
    final next = (state.currentPage + 1) % state.carouselImages.length;
    emit(state.copyWith(currentPage: next));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
