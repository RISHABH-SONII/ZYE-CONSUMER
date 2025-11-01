abstract class PaymentEvent {}

class LoadPaymentMethods extends PaymentEvent {}

class SelectPaymentMethod extends PaymentEvent {
  final int selectedIndex;
  SelectPaymentMethod(this.selectedIndex);
}

class ConfirmPayment extends PaymentEvent {}
