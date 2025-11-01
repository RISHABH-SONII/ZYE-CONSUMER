import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zye/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:zye/features/payment/presentation/bloc/payment_event.dart';
import 'package:zye/features/payment/presentation/bloc/payment_state.dart';
import 'package:zye/features/payment/presentation/widgets/custom_radio_selector.dart';
import 'package:zye/features/payment/presentation/widgets/payment_header.dart';

import '../../../core/helpers/responsive_fonts.dart';
import '../../booking/presentation/driver_arriving_screen.dart';
import '../../../core/core_data/booking_data.dart';

class PaymentMethodScreen extends StatefulWidget {
  final BookingData bookingData;

  const PaymentMethodScreen({super.key, required this.bookingData});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PaymentBloc>().add(LoadPaymentMethods());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: BlocConsumer<PaymentBloc, PaymentState>(
        listener: (context, state) {
          if (state.status == PaymentStatus.paymentSuccess) {
            Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    DriverArrivingScreen(bookingData: widget.bookingData),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  return FadeTransition(
                    opacity: animation,
                    child: child,
                  );
                },
              ),
            );
          } else if (state.status == PaymentStatus.paymentFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Payment failed, please try again")),
            );
          }
        },
        builder: (context, state) {
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFF5F5F5),
                  Color(0xFFb1b1dd),
                ],
              ),
            ),
            child: SafeArea(
              child: state.status == PaymentStatus.loading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      children: [
                        PaymentHeader(),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Select the payment method you want to use',
                              style: ResponsiveFonts.mutedText(
                                context,
                                ResponsiveFonts.bodyMedium(context),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: state.paymentMethods.length,
                            itemBuilder: (context, index) {
                              final method = state.paymentMethods[index];
                              final isSelected = state.selectedIndex == index;
                              return GestureDetector(
                                onTap: () {
                                  context
                                      .read<PaymentBloc>()
                                      .add(SelectPaymentMethod(index));
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: isSelected
                                            ? Colors.blueGrey.withOpacity(0.10)
                                            : Colors.grey.withOpacity(0.04),
                                        blurRadius: isSelected ? 12 : 4,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        method['icon'],
                                        width: 32,
                                        height: 32,
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              method['title'],
                                              style: ResponsiveFonts.titleLarge(
                                                  context),
                                            ),
                                            if (method['subtitle'] != null &&
                                                method['subtitle'] != '')
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 2.0),
                                                child: Text(
                                                  method['subtitle'],
                                                  style:
                                                      ResponsiveFonts.bodySmall(
                                                              context)
                                                          .copyWith(
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      CustomRadioSelector(selected: isSelected),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        _buildBottomButtons(context, state),
                        // Bottom white background for buttons
                        // Container(
                        //   width: double.infinity,
                        //   decoration: const BoxDecoration(
                        //     color: Colors.white,
                        //     boxShadow: [
                        //       BoxShadow(
                        //         color: Colors.black12,
                        //         blurRadius: 16,
                        //         offset: Offset(0, -4),
                        //       ),
                        //     ],
                        //   ),
                        //   padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
                        //   child: Row(
                        //     children: [
                        //       Expanded(
                        //         child: OutlinedButton(
                        //           onPressed: () => Navigator.pop(context),
                        //           style: OutlinedButton.styleFrom(
                        //             side: const BorderSide(
                        //                 color: Color(0xFFB1B1DD), width: 2),
                        //             shape: RoundedRectangleBorder(
                        //               borderRadius: BorderRadius.circular(25),
                        //             ),
                        //             padding: const EdgeInsets.symmetric(
                        //                 vertical: 16),
                        //           ),
                        //           child: Text(
                        //             'CANCEL RIDE',
                        //             style: ResponsiveFonts.titleLarge(context)
                        //                 .copyWith(
                        //               fontWeight: FontWeight.bold,
                        //               color: const Color(0xFFB1B1DD),
                        //             ),
                        //           ),
                        //         ),
                        //       ),
                        //       const SizedBox(width: 16),
                        //       Expanded(
                        //         child: ElevatedButton(
                        //           onPressed: () {
                        //             Navigator.of(context).push(
                        //               PageRouteBuilder(
                        //                 pageBuilder: (context, animation,
                        //                         secondaryAnimation) =>
                        //                     DriverArrivingScreen(
                        //                         bookingData:
                        //                             widget.bookingData),
                        //                 transitionsBuilder: (context, animation,
                        //                     secondaryAnimation, child) {
                        //                   return FadeTransition(
                        //                     opacity: animation,
                        //                     child: child,
                        //                   );
                        //                 },
                        //               ),
                        //             );
                        //           },
                        //           style: ElevatedButton.styleFrom(
                        //             backgroundColor: const Color(0xFFB1B1DD),
                        //             shape: RoundedRectangleBorder(
                        //               borderRadius: BorderRadius.circular(25),
                        //             ),
                        //             padding: const EdgeInsets.symmetric(
                        //                 vertical: 16),
                        //             elevation: 0,
                        //           ),
                        //           child: Text(
                        //             'PAY NOW',
                        //             style: ResponsiveFonts.titleLarge(context)
                        //                 .copyWith(
                        //               fontWeight: FontWeight.bold,
                        //               color: Colors.white,
                        //             ),
                        //           ),
                        //         ),
                        //       ),
                        //     ],
                        //   ),
                        // ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomButtons(BuildContext context, PaymentState state) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFB1B1DD), width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                'CANCEL RIDE',
                style: ResponsiveFonts.titleLarge(context).copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFB1B1DD),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: state.status == PaymentStatus.paymentInProgress
                  ? null
                  : () => context.read<PaymentBloc>().add(ConfirmPayment()),

              //     () {
              //   Navigator.of(context).push(
              //     PageRouteBuilder(
              //       pageBuilder: (context, animation,
              //           secondaryAnimation) =>
              //           DriverArrivingScreen(
              //               bookingData:
              //               widget.bookingData),
              //       transitionsBuilder: (context, animation,
              //           secondaryAnimation, child) {
              //         return FadeTransition(
              //           opacity: animation,
              //           child: child,
              //         );
              //       },
              //     ),
              //   );
              // },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB1B1DD),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 0,
              ),
              child: Text(
                state.status == PaymentStatus.paymentInProgress
                    ? "PROCESSING"
                    : "PAY NOW",
                style: ResponsiveFonts.titleLarge(context).copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
