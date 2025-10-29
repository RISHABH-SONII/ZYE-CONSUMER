import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zye/features/main_navigation/bloc/navigation_event.dart';
import 'package:zye/features/main_navigation/bloc/navigation_state.dart';

class NavigationBloc extends Bloc<NavigationEvent, NavigationState> {
  NavigationBloc() : super(const NavigationState(currentIndex: 0)) {
    on<NavigationTabChanged>(_onTabChanged);
  }

  void _onTabChanged(
      NavigationTabChanged event, Emitter<NavigationState> emit) {
    emit(state.copyWith(currentIndex: event.index));
  }
}
