// import 'package:equatable/equatable.dart';
//
// enum CabBookingStatus {
//   initial,
//   loading,
//   userDataLoaded,
//   locationLoaded,
//   vehiclesLoaded,
//   rideBooked,
//   error,
// }
//
// class CabBookingState extends Equatable {
//   final CabBookingStatus status;
//   final Map<String, dynamic> userData;
//   final String? errorMessage;
//
//   const CabBookingState({
//     required this.status,
//     required this.userData,
//     this.errorMessage,
// });
//
//   factory CabBookingState.initial() =>
//       const CabBookingState(
//         status: CabBookingStatus.initial,
//         userData: {},
//         errorMessage: null,
//       );
//
//   CabBookingState copyWith({
//     CabBookingStatus? status,
//     Map<String, dynamic>? userData,
//     String? errorMessage,
//   }) {
//     return CabBookingState(
//       status: status ?? this.status,
//       userData: userData ?? this.userData,
//       errorMessage: errorMessage,
//     );
//   }
//
//   @override
//   List<Object?> get props => [status, userData, errorMessage];
// }
