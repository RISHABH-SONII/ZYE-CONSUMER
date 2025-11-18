import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zye/core/helpers/database_helper.dart';
import 'package:zye/features/notifications/presentation/bloc/notification_events.dart';
import 'package:zye/features/notifications/presentation/bloc/notification_state.dart';

import '../../../../core/constants/app_strings.dart';

class NotificationBloc extends Bloc<NotificationEvents, NotificationState> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  NotificationBloc() : super(NotificationInitial()) {
    on<LoadUserData>(_onLoadUserData);
  }

  Future<void> _onLoadUserData(LoadUserData event,
      Emitter<NotificationState> emit) async {
    emit(NotificationLoading());
    try {
      final user = await _databaseHelper.getCurrentUser();
      if (user != null && user['name'] != null) {
        emit(NotificationLoaded(user['name']));
      }
      else {

        emit(const NotificationError('User not found'));

        emit(const NotificationError(AppStrings.userNotFound));

      }

    } catch (e) {

      emit(NotificationError('Failed to load user data : $e'));

      emit(NotificationError('${AppStrings.failedToLoadUserData} : $e'));

    }
  }
}