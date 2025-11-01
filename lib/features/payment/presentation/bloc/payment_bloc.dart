import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zye/features/payment/presentation/bloc/payment_event.dart';
import 'package:zye/features/payment/presentation/bloc/payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc() : super(PaymentState.initial()) {
    on<LoadPaymentMethods>(_onLoadPaymentMethods);
    on<SelectPaymentMethod>(_onSelectPaymentMethod);
    on<ConfirmPayment>(_onConfirmPayment);
  }

  void _onLoadPaymentMethods(LoadPaymentMethods event,
      Emitter<PaymentState> emit) async {
    emit(state.copyWith(status: PaymentStatus.loading));
    await Future.delayed(const Duration(milliseconds: 400));

    final methods = [
      {
        'icon': 'assets/images/icons/wallet (1) 1.png',
        'title': 'My Wallet',
        'subtitle': 'Balance ₹ 433.00',
      },
      {
        'icon': 'assets/images/icons/google-pay 1.png',
        'title': 'Google Pay',
        'subtitle': '',
      },
      {
        'icon': 'assets/images/icons/visa.png',
        'title': 'VISA',
        'subtitle': 'XXXX XXXX XXXX 4323',
      },
      {
        'icon': 'assets/images/icons/money.png',
        'title': 'Mastercard',
        'subtitle': 'XXXX XXXX XXXX 1223',
      },
      {
        'icon': 'assets/images/icons/rupee.png',
        'title': 'Cash',
        'subtitle': '',
      },
    ];

    emit(state.copyWith(
      status: PaymentStatus.loaded,
      paymentMethods: methods,
    ));
  }

  void _onSelectPaymentMethod(SelectPaymentMethod event, Emitter<PaymentState> emit) {
    emit(state.copyWith(selectedIndex: event.selectedIndex));
  }

  void _onConfirmPayment(ConfirmPayment event, Emitter<PaymentState> emit) async {
    emit(state.copyWith(status: PaymentStatus.paymentInProgress));
    await Future.delayed(const Duration(seconds: 2)); // simulate API/payment
    emit(state.copyWith(status: PaymentStatus.paymentSuccess));
  }
}
