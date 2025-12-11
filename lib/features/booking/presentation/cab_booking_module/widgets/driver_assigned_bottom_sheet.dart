import 'package:flutter/material.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/helpers/responsive_fonts.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_state.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/model/assignment_model.dart';

class DriverAssignedBottomSheet extends StatefulWidget {
  const DriverAssignedBottomSheet({
    super.key,
    required this.otp,
    required this.driver,
    required this.assignment,
    required this.pickupText,
    required this.destinationText,
    required this.onTapCancel,
    required this.onTapRetry,
    required this.rideFlowStatus,
  });

  final AssignmentStatus? assignment;
  final String otp;
  final DriverDetails? driver;
  final String pickupText;
  final String destinationText;
  final VoidCallback onTapCancel;
  final VoidCallback onTapRetry;
  final RideFlowStatus rideFlowStatus;

  @override
  State<DriverAssignedBottomSheet> createState() =>
      _DriverAssignedBottomSheetState();
}

class _DriverAssignedBottomSheetState extends State<DriverAssignedBottomSheet> {
  bool _showTripDetails = false;

  @override
  Widget build(BuildContext context) {
    final driverName = (widget.driver?.name ?? 'Your driver').toUpperCase();
    return widget.assignment == null || widget.driver == null
        ? Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'Driver details not available',
                  style: ResponsiveFonts.titleLarge(context),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F7F8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF167489),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        AppImages.pickupLocationIcon,
                        height: 20,
                        width: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Pickup Location",
                              style:
                                  ResponsiveFonts.accentText(context).copyWith(
                                fontWeight: FontWeight.w400,
                                color: Colors.grey[600],
                                fontSize: 14,
                                // letterSpacing: 0.25
                              ),
                              // style: TextStyle(
                              //   fontSize: 12,
                              //   color: Colors.grey,
                              // ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.pickupText,
                              style: ResponsiveFonts.headlineSmall(context)
                                  .copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF2D2F32),
                                      fontSize: 16,
                                      letterSpacing: 0.25),
                              // style: const TextStyle(
                              //   fontSize: 15,
                              //   fontWeight: FontWeight.w600,
                              // ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F7F8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF167489),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        AppImages.destinationLocationIcon,
                        height: 20,
                        width: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Drop Location",
                              style:
                                  ResponsiveFonts.accentText(context).copyWith(
                                fontWeight: FontWeight.w400,
                                color: Colors.grey[600],
                                fontSize: 14,
                                // letterSpacing: 0.25
                              ),
                              // style: TextStyle(
                              //   fontSize: 12,
                              //   color: Colors.grey,
                              // ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.destinationText,
                              style: ResponsiveFonts.headlineSmall(context)
                                  .copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF2D2F32),
                                      fontSize: 16,
                                      letterSpacing: 0.25),
                              // style: const TextStyle(
                              //   fontSize: 15,
                              //   fontWeight: FontWeight.w600,
                              // ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: widget.onTapCancel,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          alignment: Alignment.center,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, -2),
                              ),
                            ],
                          ),
                          child: Text(
                            "Cancel Ride",
                            style: ResponsiveFonts.headlineSmall(context)
                                .copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                    fontSize: 16,
                                    letterSpacing: 0.25),
                            // style: TextStyle(
                            //   fontSize: 15,
                            //   fontWeight: FontWeight.w600,
                            //   color: Colors.white,
                            // ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 8,
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: widget.onTapRetry,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          alignment: Alignment.center,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0993AC),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, -2),
                              ),
                            ],
                          ),
                          child: Text(
                            "Retry",
                            style: ResponsiveFonts.headlineSmall(context)
                                .copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                    fontSize: 16,
                                    letterSpacing: 0.25),
                            // style: TextStyle(
                            //   fontSize: 15,
                            //   fontWeight: FontWeight.w600,
                            //   color: Colors.white,
                            // ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        : Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Top texts: "Pick-up in 1 min" / "Leave now to meet ..."
                Text(
                  widget.rideFlowStatus == RideFlowStatus.driverAssigned
                      ? 'Pick-up in 1 min'
                      : "Ride Started",
                  style: ResponsiveFonts.headlineMedium(context)
                      .copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.rideFlowStatus == RideFlowStatus.driverAssigned
                      ? 'Leave now to meet $driverName'
                      : "Trip in progress",
                  style: ResponsiveFonts.titleMedium(context).copyWith(
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                widget.rideFlowStatus == RideFlowStatus.driverAssigned
                    ? const SizedBox(height: 16)
                    : const SizedBox.shrink(),

                // Share PIN row
                widget.rideFlowStatus == RideFlowStatus.driverAssigned
                    ? _buildShareOtp(
                        context: context, otpDigits: widget.otp.split(''))
                    : const SizedBox.shrink(),

                const SizedBox(height: 16),

                // Trip details card
                _tripDetailsCard(context, widget.pickupText,
                    widget.destinationText, widget.rideFlowStatus),

                const SizedBox(height: 12),

                // Driver + car card
                _driverCard(context: context, driver: widget.driver),
              ],
            ),
          );
  }

  Widget _buildShareOtp(
      {required BuildContext context, required List<String> otpDigits}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: const Color(0xFF0993AC),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                color: Colors.grey.shade500,
                offset: const Offset(0, 1),
                spreadRadius: 0.25,
                blurRadius: 0.25)
          ]),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Share PIN',
              style: ResponsiveFonts.whiteText(
                context,
                ResponsiveFonts.titleMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ).copyWith(
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Row(
            children: otpDigits.map((d) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                decoration: BoxDecoration(
                  color: const Color(0xFF165E80),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  d,
                  style: ResponsiveFonts.whiteText(
                    context,
                    ResponsiveFonts.titleMedium(context).copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              );
            }).toList(),
          )
        ],
      ),
    );
  }

  Widget _tripDetailsCard(BuildContext context, String pickupText,
      String destinationText, RideFlowStatus rideFlowStatus) {
    // Colors.grey.shade200
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                    color: Colors.grey.shade200,
                    spreadRadius: 1.8,
                    blurRadius: 0.5)
              ]),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Trip details',
                      style: ResponsiveFonts.accentText(context).copyWith(
                        fontWeight: FontWeight.w400,
                        color: Colors.grey[600],
                        fontSize: 14,
                        // letterSpacing: 0.25
                      ),
                    ),
                    Text(
                      rideFlowStatus == RideFlowStatus.driverAssigned
                          ? 'Meet at the pickup point'
                          : "See Trip Details Below",
                      style: ResponsiveFonts.headlineSmall(context).copyWith(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2D2F32),
                          fontSize: 16,
                          letterSpacing: 0.25),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _showTripDetails = !_showTripDetails;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    _showTripDetails
                        ? Icons.keyboard_arrow_up_sharp
                        : Icons.keyboard_arrow_down_sharp,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            final offsetAnimation = Tween<Offset>(
              begin: const Offset(0, -0.05),
              end: Offset.zero,
            ).animate(animation);

            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: offsetAnimation,
                child: child, // ✅ this is the real child
              ),
            );
          },
          child: _showTripDetails
              ? AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: Column(
                    key: const ValueKey("tripDetailsExpanded"),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF6F7F8),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF167489),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, -2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              AppImages.pickupLocationIcon,
                              height: 20,
                              width: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Pickup Location",
                                    style: ResponsiveFonts.accentText(context)
                                        .copyWith(
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                      // letterSpacing: 0.25
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    pickupText,
                                    style:
                                        ResponsiveFonts.headlineSmall(context)
                                            .copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: const Color(0xFF2D2F32),
                                                fontSize: 16,
                                                letterSpacing: 0.25),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF6F7F8),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF167489),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, -2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              AppImages.destinationLocationIcon,
                              height: 20,
                              width: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Drop Location",
                                    style: ResponsiveFonts.accentText(context)
                                        .copyWith(
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                      // letterSpacing: 0.25
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    destinationText,
                                    style:
                                        ResponsiveFonts.headlineSmall(context)
                                            .copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: const Color(0xFF2D2F32),
                                                fontSize: 16,
                                                letterSpacing: 0.25),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: widget.onTapCancel,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          alignment: Alignment.center,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, -2),
                              ),
                            ],
                          ),
                          child: Text(
                            "Cancel Ride",
                            style: ResponsiveFonts.headlineSmall(context)
                                .copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                    fontSize: 16,
                                    letterSpacing: 0.25),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _driverCard({required BuildContext context, DriverDetails? driver}) {
    final name = driver?.name ?? 'Your driver';
    final vehicle = driver?.vehicles != null && driver!.vehicles!.isNotEmpty
        ? driver.vehicles!.first
        : null;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: avatar + plate + car
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.grey.shade300,
                    child: Text(
                      _initials(name),
                      style: ResponsiveFonts.titleLarge(context).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -4,
                    right: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                          )
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 12,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '4.7',
                            style: ResponsiveFonts.labelSmall(context).copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle != null
                          ? vehicle.registrationNumber ?? 'N/A'
                          : 'N/A',
                      style: ResponsiveFonts.titleLarge(context).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      vehicle != null
                          ? vehicle.model ?? 'Unknown Vehicle'
                          : 'Unknown Vehicle',
                      style: ResponsiveFonts.bodySmall(context).copyWith(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 64,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.directions_car),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Driver name + "Top-rated driver" chip
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: ResponsiveFonts.titleMedium(context).copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5E0),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Top-rated driver',
                      style: ResponsiveFonts.labelSmall(context).copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Bottom actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    // TODO: open in-app chat
                  },
                  icon: const Icon(
                    Icons.chat_bubble_outline,
                    size: 18,
                  ),
                  label: Text(
                    'Send a message',
                    style: ResponsiveFonts.labelLarge(context),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {
                  final phone = driver?.phoneNumber;
                  // TODO: launch dialer with phone
                },
                icon: const Icon(Icons.call),
              ),
              IconButton(
                onPressed: () {
                  // TODO: extra actions menu
                },
                icon: const Icon(Icons.more_horiz),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _initials(String? name) {
  if (name == null || name.isEmpty) return '?';
  final parts = name.trim().split(' ');
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}
