import 'package:equatable/equatable.dart';

enum PaymentStatus {
  initial,
  loading,
  loaded,
  paymentInProgress,
  paymentSuccess,
  paymentFailure,
}

class PaymentState extends Equatable {
  final PaymentStatus status;
  final int selectedIndex;
  final List<Map<String, dynamic>> paymentMethods;
  final String? errorMessage;

  const PaymentState({
    required this.status,
    required this.selectedIndex,
    required this.paymentMethods,
    this.errorMessage,
  });

  factory PaymentState.initial() => const PaymentState(
        status: PaymentStatus.initial,
        selectedIndex: 0,
        paymentMethods: [],
      );

  PaymentState copyWith({
    PaymentStatus? status,
    int? selectedIndex,
    List<Map<String, dynamic>>? paymentMethods,
    String? errorMessage,
  }) {
    return PaymentState(
      status: status ?? this.status,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, selectedIndex, paymentMethods, errorMessage];
}
