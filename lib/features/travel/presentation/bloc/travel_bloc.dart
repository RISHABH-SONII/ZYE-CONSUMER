import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zye/core/constants/app_strings.dart';
import 'package:zye/core/helpers/database_helper.dart';
import 'package:zye/features/travel/presentation/bloc/travel_event.dart';
import 'package:zye/features/travel/presentation/bloc/travel_state.dart';

class TravelBloc extends Bloc<TravelEvent, TravelState> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  TravelBloc() : super(TravelState.initial()) {
    on<LoadUserData>(_onLoadUserData);
    on<SelectService>(_onSelectService);
    on<CabPressed>(_onCabPressed);
    on<AutoPressed>(_onAutoPressed);
  }

  Future<void> _onLoadUserData(
      LoadUserData event, Emitter<TravelState> emit) async {
    emit(state.copyWith(status: TravelStatus.loading));
    try {
      final user = await _databaseHelper.getCurrentUser();
      emit(state.copyWith(
          status: TravelStatus.loaded, userName: user?['name'] ?? AppStrings.user));
    } catch (e) {
      emit(state.copyWith(
          status: TravelStatus.error, errorMessage: e.toString()));
    }
  }

  void _onSelectService(SelectService event, Emitter<TravelState> emit) {
    emit(state.copyWith(selectedService: event.serviceType));
  }

  void _onCabPressed(CabPressed event, Emitter<TravelState> emit) {
    emit(state.copyWith(isCabPressed: true, isAutoPressed: false));
  }

  void _onAutoPressed(AutoPressed event, Emitter<TravelState> emit) {
    emit(state.copyWith(isAutoPressed: true, isCabPressed: false));
  }
}
