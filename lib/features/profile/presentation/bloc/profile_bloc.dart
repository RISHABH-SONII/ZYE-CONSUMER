import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zye/core/helpers/database_helper.dart';
import 'package:zye/features/profile/presentation/bloc/profile_event.dart';
import 'package:zye/features/profile/presentation/bloc/profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  ProfileBloc() : super(ProfileState.initial()) {
    on<LoadProfileData>(_loadProfileData);
    on<LogoutRequested>(_logout);
  }

  void _loadProfileData(
      LoadProfileData event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      final user = await _databaseHelper.getUser();
      emit(state.copyWith(
        status: ProfileStatus.loaded,
        userData: user,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void _logout(LogoutRequested event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      await _databaseHelper.clearAllUsers();
      await _databaseHelper.clearAuthToken();
      emit(
          ProfileState.initial().copyWith(status: ProfileStatus.logoutSuccess));
    } catch (e) {
      emit(state.copyWith(
        status: ProfileStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
