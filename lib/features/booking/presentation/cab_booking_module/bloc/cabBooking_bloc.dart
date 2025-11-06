// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:zye/core/helpers/database_helper.dart';
// import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_event.dart';
// import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_state.dart';
//
// class CabBookingBloc extends Bloc<CabBookingEvent, CabBookingState> {
//   final DatabaseHelper _databaseHelper = DatabaseHelper();
//
//   CabBookingBloc() : super(CabBookingState.initial()) {
//     on<LoadUserData>(_onLoadUserData);
//   }
//
//   Future<void> _onLoadUserData(
//       LoadUserData event, Emitter<CabBookingState> emit) async {
//     try {
//       final userData = await _databaseHelper.getCurrentUser();
//       emit(state.copyWith(
//           status: CabBookingStatus.userDataLoaded, userData: userData));
//     } catch (e) {
//       emit(state.copyWith(
//           status: CabBookingStatus.error, errorMessage: e.toString()));
//     }
//   }
// }
