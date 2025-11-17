import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/constants/app_strings.dart';
import 'package:zye/core/core_data/booking_data.dart';
import 'package:zye/core/helpers/recent_rides_model.dart';
import 'package:zye/core/helpers/responsive_fonts.dart';
import 'package:zye/core/widgets/leftPartHeader.dart';
import 'package:zye/features/booking/presentation/common_booking_widgets/driver_assigned_bottom_sheet.dart';
import 'package:zye/features/booking/presentation/common_booking_widgets/timed_progress_bar.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_bloc.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_event.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_state.dart';
import 'package:zye/features/booking/presentation/helper/helper.dart';

import '../../../../../core/helpers/shared_preference_helper.dart';

class CabBookingScreen extends StatefulWidget {
  const CabBookingScreen({super.key});

  @override
  State<CabBookingScreen> createState() => _CabBookingScreenState();
}

class _CabBookingScreenState extends State<CabBookingScreen> {
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _stopController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();

  // Focus nodes for tracking which field is focused
  final FocusNode _pickupLocationFocus = FocusNode();
  final FocusNode _destinationFocus = FocusNode();
  final FocusNode _stopLocationFocus = FocusNode();

  // Add the GlobalKey here
  // final GlobalKey<DraggableScrollableSheetState> _sheetKey = GlobalKey();

  // Add this controller to programmatically control the sheet
  DraggableScrollableController? _draggableScrollableController;
  ScrollController? localScrollController;

  String _focusedField = 'none';
  List<Map<String, dynamic>> savedLocations = [];
  late final CabBookingBloc bloc;

  double _sheetExtent = 0.22; // default value
  bool _showTripDetails = true;
  List<RecentRide> _recentRides = [];

  @override
  void initState() {
    super.initState();
    bloc = context.read<CabBookingBloc>();

    bloc.add(LoadInitialBookingData());
    _pickupLocationFocus.addListener(_onFocusChange);
    _destinationFocus.addListener(_onFocusChange);
    _stopLocationFocus.addListener(_onFocusChange);
    _draggableScrollableController = DraggableScrollableController();
    loadRecentRides();
  }

  void _onFocusChange() {
    if (_pickupLocationFocus.hasFocus) {
      setState(() {
        _focusedField = 'current';
      });
    } else if (_destinationFocus.hasFocus) {
      setState(() {
        _focusedField = 'destination';
      });
    } else if (_stopLocationFocus.hasFocus) {
      setState(() {
        _focusedField = 'stop';
      });
    } else {
      setState(() {
        _focusedField = 'none';
      });
    }
  }

  void loadRecentRides() async {
    final list = await SharedPrefHelper.getRides();
    setState(() {
      _recentRides = list;
    });
  }

  void _showValidationMessage(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.warning_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_upward,
              color: Colors.white,
              size: 16,
            ),
          ],
        ),
        backgroundColor: color,
        duration: const Duration(seconds: 4),
        // Longer duration for better visibility
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: const EdgeInsets.all(16),
        elevation: 8, // Higher elevation to make it more prominent
      ),
    );
  }

  void _showQuickFillAnimation(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showLocationSelectionDialog(
      Map<String, dynamic> location, CabBookingState state) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF167489).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  location['icon'],
                  color: const Color(0xFF167489),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Set ${location['name']}',
                  style: ResponsiveFonts.headlineSmall(context).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.whereYouLikeToSetThisAddress,
                style: ResponsiveFonts.bodyMedium(context).copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Text(
                  location['address'],
                  style: ResponsiveFonts.bodySmall(context).copyWith(
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.pop();
                      setState(() {
                        _pickupController.text = location['address'];
                      });
                      // Focus on the field that was just filled
                      _pickupLocationFocus.requestFocus();
                    },
                    icon: const Icon(Icons.my_location, size: 16),
                    label: const Text(
                      AppStrings.pickup,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                if (state.hasStop) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.pop();
                        setState(() {
                          _stopController.text = location['address'];
                        });
                        // Focus on the field that was just filled
                        _stopLocationFocus.requestFocus();
                      },
                      icon: const Icon(Icons.stop, size: 16),
                      label: const Text(
                        AppStrings.stop,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.pop();
                      setState(() {
                        _destinationController.text = location['address'];
                      });
                      // Focus on the field that was just filled
                      _destinationFocus.requestFocus();
                    },
                    icon: const Icon(Icons.location_on, size: 16),
                    label: const Text(
                      AppStrings.drop,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () {
                  context.pop();
                },
                child: const Text(AppStrings.cancel),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _draggableScrollableController?.dispose();
    bloc.add(ResetBookingForm());
    _pickupController.dispose();
    _stopController.dispose();
    _destinationController.dispose();
    _pickupLocationFocus.dispose();
    _destinationFocus.dispose();
    _stopLocationFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      resizeToAvoidBottomInset: false,
      body: BlocConsumer<CabBookingBloc, CabBookingState>(
        listener: (context, state) {
          if (state.rideFlowStatus == RideFlowStatus.driverAssigned) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Ride Booked Successfully")),
            );
          }
          if (state.rideFlowStatus == RideFlowStatus.noDriversFound) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("No Drivers Found, Try Again")),
            );
          }

          if (state.rideFlowStatus == RideFlowStatus.failed) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage.toString())),
            );
          }

          if (state.status == CabBookingStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage ?? 'Unknown error')),
            );
          }

          // if (state.isRideCancelled == true) {
          //   ScaffoldMessenger.of(context).showSnackBar(
          //     const SnackBar(content: Text('Ride canceled successfully')),
          //   );
          // }

          if (_pickupController.text != state.pickupText) {
            _pickupController.text = state.pickupText;
            _pickupController.selection = TextSelection.fromPosition(
              TextPosition(offset: _pickupController.text.length),
            );
          }

          if (_destinationController.text != state.destinationText) {
            _destinationController.text = state.destinationText;
            _destinationController.selection = TextSelection.fromPosition(
              TextPosition(offset: _destinationController.text.length),
            );
          }
        },
        builder: (context, state) {
          final hasActiveRide = state.rideFlowStatus == RideFlowStatus.idle;
          return SafeArea(
            child: Stack(
              children: [
                // Fixed bottom action buttons
                _buildMapSection(context, state),
                state.rideFlowStatus == RideFlowStatus.idle
                    ? _buildBookRideBottomSheet(context, state)
                    : state.rideFlowStatus == RideFlowStatus.searchingDriver
                        ? _buildProgressBarBottomSheet(context, state)
                        : state.rideFlowStatus == RideFlowStatus.noDriversFound
                            ? _buildNoDriversFoundBottomSheet(context, state)
                            : state.rideFlowStatus ==
                                    RideFlowStatus.driverAssigned
                                ? _buildDriverAssignedBottomSheet(
                                    context, state)
                                : _buildBookRideBottomSheet(context, state),

                // //⬇️ Here we use hasActiveRide
                hasActiveRide
                    ? AnimatedPositioned(
                        duration: const Duration(milliseconds: 150),
                        curve: Curves.easeOut,
                        left: 0,
                        right: 0,
                        bottom: MediaQuery.of(context).size.height *
                                (_sheetExtent - 0.1) *
                                0.89 +
                            90,
                        child: _buildLocationInputs(context, state),
                      )
                    : const SizedBox.shrink(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBookRideBottomSheet(
      BuildContext context, CabBookingState state) {
    return NotificationListener<DraggableScrollableNotification>(
      onNotification: (notification) {
        setState(() {
          if (state.rideFlowStatus == RideFlowStatus.idle) {
            _sheetExtent = notification.extent;
          }
        });
        return true;
      },
      child: DraggableScrollableSheet(
        controller: _draggableScrollableController,
        snap: false,
        initialChildSize: _sheetExtent,
        minChildSize: 0.22,
        maxChildSize: 0.6,
        builder: (context, scrollController) {
          localScrollController = scrollController;
          return GestureDetector(
            onVerticalDragStart: (_) {},
            behavior: HitTestBehavior.translucent,
            // allows gestures to pass through
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: CustomScrollView(
                controller: localScrollController,
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 12),
                            width: 40,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.grey[400],
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildRecentAddress(context, state),
                            const SizedBox(height: 20),
                            _buildBookYourCabSection(context, state),
                            const SizedBox(height: 20),
                            _buildTimeSelectionSection(context, state),
                            const SizedBox(height: 20),
                            state.selectVehicleTypeLoader
                                ? const Center(
                                    child: CircularProgressIndicator())
                                : _buildVehicleSelectionSection(context, state),

                            const SizedBox(height: 20),
                            // _buildSavedLocationsSection(context, state),
                            _buildActionButtons(context, state),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecentAddress(BuildContext context, CabBookingState state) {
    // Take only the last 3 rides
    final recentThree = _recentRides.length > 3
        ? _recentRides.sublist(_recentRides.length - 3)
        : _recentRides;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (recentThree.isNotEmpty) ...[
            Text(
              'Recent Destinations',
              style: ResponsiveFonts.headlineMedium(context).copyWith(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1D1E20),
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recentThree.length,
              itemBuilder: (_, i) {
                final ride = recentThree[i];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () {
                        final suggestion = {'description': ride.dropText};
                        bloc.add(LocationSuggestionSelected(
                            fieldType: 'destination', suggestion: suggestion));
                      },
                      behavior: HitTestBehavior.deferToChild,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 20,
                            color: Color(0xFF0993AC),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              ride.dropText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  ResponsiveFonts.buttonText(context).copyWith(
                                fontWeight: FontWeight.w500,
                                fontSize: 15,
                                color: const Color(0xFF2D2F32).withOpacity(0.6),
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_right_rounded,
                            size: 20,
                            color: Color(0xFF0993AC),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Dotted divider
                    LayoutBuilder(
                      builder: (context, constraints) {
                        return Row(
                          children: List.generate(
                            (constraints.maxWidth / 8).floor(),
                            (index) => Container(
                              width: 4,
                              height: 1,
                              margin: const EdgeInsets.only(right: 4),
                              color: Colors.grey.shade400,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNoDriversFoundBottomSheet(
    BuildContext context,
    CabBookingState state,
  ) {
    return DraggableScrollableSheet(
      snap: true,
      initialChildSize: 0.5,
      minChildSize: 0.5,
      maxChildSize: 0.55,
      builder: (context, scrollController) {
        return GestureDetector(
          onVerticalDragStart: (_) {},
          behavior: HitTestBehavior.translucent,
          // allows gestures to pass through
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
            ),
            child: CustomScrollView(
              controller: scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          width: 40,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "No drivers found",
                              style: ResponsiveFonts.headlineMedium(context)
                                  .copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF2D2F32),
                                      fontSize: 18,
                                      letterSpacing: 0.25),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "We could not find any drivers nearby. You can try again or cancel the request.",
                              style:
                                  ResponsiveFonts.accentText(context).copyWith(
                                fontWeight: FontWeight.w400,
                                color: Colors.grey[700],
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(
                              height: 205,
                              width: 600,
                              child: Image.asset(
                                AppImages.notFound,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      if (_showTripDetails == true) {
                                        setState(() {
                                          _showTripDetails = !_showTripDetails;
                                        });
                                      }
                                      loadRecentRides();
                                      context.read<CabBookingBloc>().add(
                                          RideSearchCancelled(
                                              rideId: state.rideId.toString()));
                                    },
                                    child: Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4.0, vertical: 8.0),
                                      decoration: BoxDecoration(
                                        color: Colors.redAccent,
                                        borderRadius: const BorderRadius.all(
                                            Radius.circular(8.0)),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.1),
                                            blurRadius: 10,
                                            offset: const Offset(0, -2),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        "Cancel",
                                        style: ResponsiveFonts.headlineSmall(
                                                context)
                                            .copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                                fontSize: 16,
                                                letterSpacing: 0.25),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      if (_showTripDetails == true) {
                                        setState(() {
                                          _showTripDetails = !_showTripDetails;
                                        });
                                      }
                                      context.read<CabBookingBloc>().add(
                                            AttemptBooking(
                                              isRideBooked: false,
                                              selectedVehicleDetails: {
                                                "vehicleType":
                                                    state.selectedVehicle,
                                                "ac": true,
                                                // or read from fetchedVehicles
                                              },
                                              pickupLatLng:
                                                  state.pickupLocation,
                                              pickupAddress: state.pickupText,
                                              stopLatLng: state.stopLocation,
                                              stopAddress: state.stopText,
                                              dropoffLatLng: state.dropLocation,
                                              dropoffAddress:
                                                  state.destinationText,
                                            ),
                                          );
                                    },
                                    child: Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4.0, vertical: 8.0),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0993AC),
                                        borderRadius: const BorderRadius.all(
                                            Radius.circular(8.0)),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.1),
                                            blurRadius: 10,
                                            offset: const Offset(0, -2),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        "Retry",
                                        style: ResponsiveFonts.headlineSmall(
                                                context)
                                            .copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                                fontSize: 16,
                                                letterSpacing: 0.25),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDriverAssignedBottomSheet(
    BuildContext context,
    CabBookingState state,
  ) {
    // Only show when driver is assigned
    if (state.rideFlowStatus != RideFlowStatus.driverAssigned) {
      return const SizedBox.shrink();
    }

    final assignment = state.assignmentStatus;
    final driver = assignment?.driver;
    final otp = (assignment?.otp ?? '').padLeft(4, '0');

    return DraggableScrollableSheet(
      snap: true,
      initialChildSize: 0.6,
      minChildSize: 0.22,
      maxChildSize: 0.6,
      builder: (context, scrollController) {
        return GestureDetector(
          onVerticalDragStart: (_) {},
          behavior: HitTestBehavior.translucent,
          // allows gestures to pass through
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
            ),
            child: CustomScrollView(
              controller: scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          width: 40,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      DriverAssignedBottomSheet(
                        onTapCancel: () {
                          loadRecentRides();
                          context.read<CabBookingBloc>().add(
                              RideSearchCancelled(
                                  rideId: state.rideId.toString()));
                        },
                        onTapRetry: () {
                          context.read<CabBookingBloc>().add(
                                AttemptBooking(
                                  isRideBooked: false,
                                  selectedVehicleDetails: {
                                    "vehicleType": state.selectedVehicle,
                                    "ac": true, // or read from fetchedVehicles
                                  },
                                  pickupLatLng: state.pickupLocation,
                                  pickupAddress: state.pickupText,
                                  stopLatLng: state.stopLocation,
                                  stopAddress: state.stopText,
                                  dropoffLatLng: state.dropLocation,
                                  dropoffAddress: state.destinationText,
                                ),
                              );
                        },
                        otp: otp,
                        driver: driver,
                        assignment: assignment,
                        pickupText: state.pickupText,
                        destinationText: state.destinationText,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMapSection(BuildContext context, CabBookingState state) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              child: ShaderMask(
                shaderCallback: (Rect bounds) {
                  return LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF0A5172).withOpacity(0.5),
                      // deep blue at top
                      const Color(0x00000000)
                      // fades away downward
                    ],
                    stops: const [0.0, 0.5], // fade ends before bottom
                  ).createShader(bounds);
                },
                blendMode: BlendMode.srcATop,
                child: state.pickupLocation == null
                    ? const SizedBox.shrink()
                    : GoogleMap(
                        onMapCreated: (GoogleMapController controller) {
                          context.read<CabBookingBloc>().add(
                                UpdateMapController(controller: controller),
                              );
                          Future.delayed(const Duration(milliseconds: 500), () {
                            _updateMapPadding(controller, state);
                          });
                        },
                        initialCameraPosition: CameraPosition(
                          target: state.pickupLocation!,
                          zoom: 15.0,
                        ),
                        markers: state.markers,
                        myLocationEnabled: true,
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                        mapType: MapType.normal,
                        gestureRecognizers: <Factory<
                            OneSequenceGestureRecognizer>>{
                          Factory<OneSequenceGestureRecognizer>(
                              () => EagerGestureRecognizer()),
                        },
                        polylines: state.polylines,
                        onTap: (LatLng position) {
                          FocusManager.instance.primaryFocus?.unfocus();
                          // Handle map tap if needed
                        },
                        padding: _getMapPadding(state),
                      ),
              ),
            ),
          ),
          // User profile and location inputs
          Positioned(
            top: 20,
            left: 20,
            right: 20,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                LeftPartHeader(
                  userName: state.userName,
                  isNotificationVisible: false,
                ),
              ],
            ),
          ),
          // Control buttons overlay
          Positioned(
            top: 20,
            right: 20,
            child: _buildMapControls(context, state),
          ),
        ],
      ),
    );
  }

  // Method to calculate dynamic padding based on state
  EdgeInsets _getMapPadding(CabBookingState state) {
    double topPadding = 100.0; // Space for header
    double bottomPadding = 0.0;
    double leftPadding = 0.0;
    double rightPadding = 0.0;

    // Adjust padding based on ride flow status and UI state
    if (state.rideFlowStatus == RideFlowStatus.searchingDriver) {
      bottomPadding = 280.0; // Space for progress bar sheet
    } else if (state.rideFlowStatus == RideFlowStatus.noDriversFound) {
      bottomPadding = 280.0; // Space for no drivers found sheet
    } else if (state.rideFlowStatus == RideFlowStatus.driverAssigned) {
      bottomPadding = 320.0; // Space for driver assigned sheet
    } else if (state.rideFlowStatus == RideFlowStatus.idle) {
      // Adjust for bottom sheet and location inputs
      bottomPadding = MediaQuery.of(context).size.height * _sheetExtent + 160;
    }

    // Adjust padding when polylines are present to ensure route visibility
    if (state.polylines.isNotEmpty) {
      // Add extra padding to ensure route is fully visible
      bottomPadding += 50.0;
      topPadding += 30.0;
    }

    return EdgeInsets.fromLTRB(
        leftPadding, topPadding, rightPadding, bottomPadding);
  }

// Method to update map padding programmatically
  void _updateMapPadding(
      GoogleMapController controller, CabBookingState state) {
    final padding = _getMapPadding(state);

    controller.setMapStyle(null); // Optional: reset style if needed

    // Animate camera to fit the visible area with padding
    if (state.polylines.isNotEmpty &&
        state.pickupLocation != null &&
        state.dropLocation != null) {
      // Calculate bounds to fit both pickup and drop locations
      final bounds =
          _calculateBounds(state.pickupLocation!, state.dropLocation!);

      controller.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 100.0), // 100px padding
      );
    }
  }

// Calculate bounds for pickup and drop locations
  LatLngBounds _calculateBounds(LatLng pickup, LatLng drop) {
    final southwest = LatLng(
      pickup.latitude < drop.latitude ? pickup.latitude : drop.latitude,
      pickup.longitude < drop.longitude ? pickup.longitude : drop.longitude,
    );
    final northeast = LatLng(
      pickup.latitude > drop.latitude ? pickup.latitude : drop.latitude,
      pickup.longitude > drop.longitude ? pickup.longitude : drop.longitude,
    );
    return LatLngBounds(southwest: southwest, northeast: northeast);
  }

// Build map control buttons
  Widget _buildMapControls(BuildContext context, CabBookingState state) {
    return Column(
      children: [
        // My Location Button
        Container(
          height: 35,
          width: 35,
          padding: const EdgeInsets.all(0),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF167489),
            border: Border.all(color: Colors.white, width: 1.5),
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 6,
                spreadRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(
              Icons.my_location,
              color: Colors.white,
              size: 16,
            ),
            onPressed: () {
              if (state.mapController != null && state.pickupLocation != null) {
                state.mapController!.animateCamera(
                  CameraUpdate.newLatLngZoom(state.pickupLocation!, 15.0),
                );
              }
            },
          ),
        ),

        // Zoom In Button
        Container(
          height: 35,
          width: 35,
          padding: const EdgeInsets.all(0),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF167489),
            border: Border.all(color: Colors.white, width: 1.5),
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 6,
                spreadRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.add, color: Colors.white, size: 16),
            onPressed: () {
              if (state.mapController != null) {
                state.mapController!.animateCamera(
                  CameraUpdate.zoomIn(),
                );
              }
            },
          ),
        ),

        // Zoom Out Button
        Container(
          height: 35,
          width: 35,
          padding: const EdgeInsets.all(0),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF167489),
            border: Border.all(color: Colors.white, width: 1.5),
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 6,
                spreadRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.remove, color: Colors.white, size: 16),
            onPressed: () {
              if (state.mapController != null) {
                state.mapController!.animateCamera(
                  CameraUpdate.zoomOut(),
                );
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLocationInputs(BuildContext context, CabBookingState state) {
    return Center(
      child: Stack(children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: MediaQuery.of(context).size.width * 0.95,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildTypeAheadField(
                context: context,
                fieldType: 'pickup',
                controller: _pickupController,
                hintText: 'Your Location',
                color: Colors.green,
                icon: Icons.my_location,
                iconButton: IconButton(
                    padding: const EdgeInsets.all(0),
                    alignment: Alignment.center,
                    constraints: const BoxConstraints(
                        minWidth: 25,
                        maxWidth: 25,
                        minHeight: 25,
                        maxHeight: 25),
                    onPressed: () {
                      context.read<CabBookingBloc>().add(ClearLocationInputs(
                          fieldType: 'pickup',
                          clearText: '',
                          clearLatLng: null));
                    },
                    icon: const Icon(
                      Icons.clear,
                      size: 16,
                      color: Colors.green,
                    )),
                state: state,
                focusNode: _pickupLocationFocus,
                isFocused: _focusedField == 'current',
              ),
              if (state.hasStop) ...[
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  color: Colors.grey.shade300,
                ),
                _buildTypeAheadField(
                  context: context,
                  fieldType: 'stop',
                  controller: _stopController,
                  hintText: 'Add a stop',
                  color: Colors.orange,
                  icon: Icons.stop,
                  iconButton: IconButton(
                      padding: const EdgeInsets.all(0),
                      alignment: Alignment.center,
                      constraints: const BoxConstraints(
                          minWidth: 25,
                          maxWidth: 25,
                          minHeight: 25,
                          maxHeight: 25),
                      onPressed: () {
                        context.read<CabBookingBloc>().add(ClearLocationInputs(
                            fieldType: 'stop',
                            clearText: '',
                            clearLatLng: null));
                      },
                      icon: const Icon(Icons.clear,
                          size: 16, color: Colors.orange)),
                  state: state,
                  focusNode: _stopLocationFocus,
                  isFocused: _focusedField == 'stop',
                ),
              ],
              Container(
                height: 1,
                margin: const EdgeInsets.symmetric(vertical: 6),
                color: Colors.grey.shade300,
              ),
              _buildTypeAheadField(
                context: context,
                fieldType: 'destination',
                controller: _destinationController,
                hintText: 'Search for destination',
                color: Colors.red,
                icon: Icons.location_on,
                iconButton: IconButton(
                    padding: const EdgeInsets.all(0),
                    alignment: Alignment.center,
                    constraints: const BoxConstraints(
                        minWidth: 25,
                        maxWidth: 25,
                        minHeight: 25,
                        maxHeight: 25),
                    onPressed: () {
                      context.read<CabBookingBloc>().add(ClearLocationInputs(
                          fieldType: 'destination',
                          clearText: '',
                          clearLatLng: null));
                    },
                    icon: const Icon(Icons.clear, size: 16, color: Colors.red)),
                state: state,
                focusNode: _destinationFocus,
                isFocused: _focusedField == 'destination',
              ),
            ],
          ),
        ),
        state.hasStop
            ? const SizedBox.shrink()
            : Positioned(
                top: 54, // Move down when stop is active
                left: 14, //
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        if ((state.pickupText == '' &&
                                state.pickupLocation == null) ||
                            (state.destinationText == '' &&
                                state.dropLocation == null)) {
                          _showValidationMessage(
                              "Please fill both locations", Colors.red);
                        } else {
                          context.read<CabBookingBloc>().add(
                                ExchangeLocations(
                                  pickupLatLng: state.pickupLocation!,
                                  pickupText: state.pickupText,
                                  dropoffLatLng: state.dropLocation!,
                                  dropoffText: state.destinationText,
                                  isSwapped: !state.isSwapped,
                                ),
                              );
                        }
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF167489),
                            width: 6,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.swap_vert_sharp,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        // Add a stop button
        AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          // Smooth position animation
          top: state.hasStop ? 90 : 54,
          // Move down when stop is active
          right: state.hasStop ? 42 : 14,
          // Move closer when stop is active to avoid overlap
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  context.read<CabBookingBloc>().add(ToggleStop());
                },
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: state.hasStop ? Colors.red : Colors.green,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF167489),
                      width: 6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    state.hasStop ? Icons.remove : Icons.add,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _buildTypeAheadField({
    required BuildContext context,
    required String fieldType, // 'pickup', 'stop', 'destination'
    required TextEditingController controller,
    required IconData icon,
    required IconButton iconButton,
    required String hintText,
    required Color color,
    required CabBookingState state,
    required FocusNode focusNode,
    required bool isFocused,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              color: color,
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TypeAheadField<Map<String, dynamic>>(
              controller: controller,
              focusNode: focusNode,
              hideOnEmpty: true,
              hideOnError: false,
              hideOnLoading: false,
              debounceDuration: const Duration(milliseconds: 300),
              suggestionsCallback: (query) async {
                if (query.isEmpty) {
                  context.read<CabBookingBloc>().add(ClearSuggestions());
                  return [];
                }
                bloc.add(FetchLocationSuggestions(query: query));

                // Tell TypeAheadField it's loading now
                await Future.delayed(const Duration(milliseconds: 50));

                // Wait for Bloc to complete
                final results = await bloc.suggestionsCompleter?.future;
                // Wait until suggestions are updated
                return results;
              },

              // ADD THIS
              loadingBuilder: (context) {
                if (state.isLoadingSuggestions) {
                  return const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(
                      child: SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },

              itemBuilder: (context, Map<String, dynamic> suggestion) {
                return ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.location_on,
                    color: color,
                    size: 16,
                  ),
                  title: Text(
                    suggestion['description'],
                    style: ResponsiveFonts.bodySmall(context).copyWith(
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    controller.text = suggestion['description'];
                    focusNode.unfocus();
                    setState(() {
                      _sheetExtent = 0.22;
                    });
                    context.read<CabBookingBloc>().add(
                        LocationSuggestionSelected(
                            fieldType: fieldType, suggestion: suggestion));
                  },
                );
              },
              onSelected: (dynamic suggestion) async {
                controller.text = suggestion['description'];
                focusNode.unfocus();
              },
              builder: (context, controller, focusNode) {
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  onChanged: (value) {
                    if (fieldType == 'pickup') {
                      context
                          .read<CabBookingBloc>()
                          .add(PickupTextChanged(value: value));
                    } else if (fieldType == 'stop') {
                      context
                          .read<CabBookingBloc>()
                          .add(StopTextChanged(value: value));
                    } else {
                      context
                          .read<CabBookingBloc>()
                          .add(DestinationTextChanged(value: value));
                    }
                  },
                  onTap: () {
                    setState(() {
                      _sheetExtent = 0.22;
                    });

                    _draggableScrollableController?.animateTo(
                      0.22,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );

                    // Also scroll to the top to show the starting content
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      localScrollController?.animateTo(
                        0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    });
                  },
                  decoration: InputDecoration(
                    suffixIcon: iconButton,
                    suffixIconConstraints: const BoxConstraints(
                        minWidth: 25,
                        maxWidth: 25,
                        minHeight: 25,
                        maxHeight: 25),
                    hintText: hintText,
                    hintStyle: ResponsiveFonts.bodySmall(context).copyWith(
                      color: Colors.grey,
                      fontWeight: FontWeight.w400,
                      height: 1.0,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  style: ResponsiveFonts.bodySmall(context).copyWith(
                    overflow: TextOverflow.ellipsis,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                    height: 1.0,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Book Your cab Section Starts
  Widget _buildBookYourCabSection(BuildContext context, CabBookingState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.bookYourCab,
                style: ResponsiveFonts.headlineMedium(context).copyWith(
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF2D2F32),
                    fontSize: 20),
              ),
              GestureDetector(
                onTap: () {
                  context.read<CabBookingBloc>().add(ToggleBookingType());
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF167489),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.bookingType,
                        style: ResponsiveFonts.bodySmall(context).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.white,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (state.isBookingForSomeone) ...[
            const SizedBox(height: 16),
            _buildSomeoneElseFields(context),
          ],
          const SizedBox(height: 16),
          _buildRideTypeSelector(context, state),
        ],
      ),
    );
  }

  Widget _buildSomeoneElseFields(BuildContext context) {
    return Column(
      children: [
        _roundedTextField(context, AppStrings.forWhomYouAreBooking),
        const SizedBox(height: 8),
        _roundedTextField(context, AppStrings.enterMobileNumberOfPerson),
      ],
    );
  }

  Widget _roundedTextField(BuildContext context, String hint) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: ResponsiveFonts.bodyMedium(context).copyWith(
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w400,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildRideTypeSelector(BuildContext context, CabBookingState state) {
    return Row(
      children: Helper.rideTypes.asMap().entries.expand((entry) {
        int index = entry.key;
        Map<String, dynamic> type = entry.value;
        bool isSelected = state.selectedRideType == type['name'];

        List<Widget> widgets = [
          Expanded(
            child: GestureDetector(
              onTap: () => context
                  .read<CabBookingBloc>()
                  .add(SelectRideType(rideType: type['name'])),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF167489) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    if (type['icon'] is IconData)
                      Icon(
                        type['icon'],
                        color:
                            isSelected ? Colors.white : const Color(0xFFC8C8C8),
                        size: 24,
                      )
                    else if (type['icon'] is String)
                      Image.asset(
                        type['icon'],
                        width: 24,
                        height: 24,
                        color:
                            isSelected ? Colors.white : const Color(0xFFC8C8C8),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      type['name'],
                      style: ResponsiveFonts.bodySmall(context).copyWith(
                        fontWeight: FontWeight.w500,
                        color:
                            isSelected ? Colors.white : const Color(0xFFC8C8C8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ];

        if (index < Helper.rideTypes.length - 1) {
          widgets.add(Container(
            width: 1,
            height: 46,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF9696BE), width: 1),
            ),
          ));
        }

        return widgets;
      }).toList(),
    );
  }

  // Book Your Cab Section Ends

  Widget _buildTimeSelectionSection(
      BuildContext context, CabBookingState state) {
    if (state.selectedRideType == 'Rental') {
      return _buildRentalPackageSection(context, state);
    } else if (state.selectedRideType == 'Out Station') {
      return _buildOutstationTripSection(context, state);
    } else {
      return _buildRegularTimeSection(context, state);
    }
  }

  Widget _buildRegularTimeSection(BuildContext context, CabBookingState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.whenYouNeedYourRide,
            style: ResponsiveFonts.headlineMedium(context).copyWith(
                fontWeight: FontWeight.w400,
                color: const Color(0xFF2D2F32),
                fontSize: 16,
                letterSpacing: 1),
          ),
          const SizedBox(height: 12),
          Row(
            children: Helper.timeOptions.map((time) {
              bool isSelected = state.selectedTimeOption == time;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    context
                        .read<CabBookingBloc>()
                        .add(SelectedTime(selectedTimeOption: time));
                  },
                  // onTap: () => setState(() => selectedTime = time),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color:
                          isSelected ? const Color(0xFF167489) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFC8C8C8),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      time,
                      textAlign: TextAlign.center,
                      style: ResponsiveFonts.bodySmall(context).copyWith(
                        fontWeight: FontWeight.w500,
                        color:
                            isSelected ? Colors.white : const Color(0xFFC8C8C8),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRentalPackageSection(
      BuildContext context, CabBookingState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.selectPackage,
            style: ResponsiveFonts.headlineMedium(context).copyWith(
                fontWeight: FontWeight.w400,
                color: const Color(0xFF2D2F32),
                fontSize: 16,
                letterSpacing: 1),
          ),
          const SizedBox(height: 12),
          // Horizontal scrollable packages - Chip style in single line
          SizedBox(
            height: 35, // Compact height for single line
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: Helper.rentalPackages.length,
              itemBuilder: (context, index) {
                final package = Helper.rentalPackages[index];
                bool isSelected =
                    state.selectedRentalPackage == package['description'];
                return Container(
                  margin: EdgeInsets.only(
                      right: index < Helper.rentalPackages.length - 1 ? 8 : 0),
                  child: GestureDetector(
                    onTap: () {
                      context.read<CabBookingBloc>().add(SelectedRentalPackage(
                          packageDescription: package['description']));
                    },
                    // onTap: () =>
                    //     setState(
                    //             () =>
                    //         selectedRentalPackage = package['description']),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color:
                            isSelected ? const Color(0xFF167489) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF167489)
                              : const Color(0xFFC8C8C8),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${package['duration']}, ${package['distance']}',
                            style: ResponsiveFonts.bodySmall(context).copyWith(
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF2D2F32),
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            package['price'],
                            style: ResponsiveFonts.bodySmall(context).copyWith(
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF167489),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // Compact Date & Time Selection for Rental
          GestureDetector(
            onTap: () => Helper.showDateTimePicker(
                context: context, isRental: true, state: state),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFC8C8C8),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_today,
                    color: Color(0xFF167489),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${state.selectedRentalDateTime!.day}/${state.selectedRentalDateTime!.month}/${state.selectedRentalDateTime!.year} • ${TimeOfDay.fromDateTime(state.selectedRentalDateTime!).format(context)}',
                    style: ResponsiveFonts.bodySmall(context).copyWith(
                      color: const Color(0xFF2D2F32),
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: Color(0xFF167489),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutstationTripSection(
      BuildContext context, CabBookingState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.tripType,
            style: ResponsiveFonts.headlineMedium(context).copyWith(
                fontWeight: FontWeight.w400,
                color: const Color(0xFF2D2F32),
                fontSize: 16,
                letterSpacing: 1),
          ),
          const SizedBox(height: 12),
          // Compact trip type selection
          Wrap(
            spacing: 8,
            children: Helper.tripTypes.map((tripType) {
              bool isSelected = state.selectedTripType == tripType;
              return GestureDetector(
                onTap: () {
                  context
                      .read<CabBookingBloc>()
                      .add(SelectedTripType(selectedTripType: tripType));
                },
                // onTap: () => setState(() => selectedTripType = tripType),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF167489) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF167489)
                          : const Color(0xFFC8C8C8),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    tripType,
                    style: ResponsiveFonts.bodySmall(context).copyWith(
                      fontWeight: FontWeight.w600,
                      color:
                          isSelected ? Colors.white : const Color(0xFF2D2F32),
                      fontSize: 12,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          // Compact Departure Date & Time Selection for Outstation
          GestureDetector(
            onTap: () => Helper.showDateTimePicker(
                context: context, isRental: false, state: state),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFC8C8C8),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_today,
                    color: Color(0xFF167489),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Departure: ${state.selectedDepartureDateTime!.day}/${state.selectedDepartureDateTime!.month}/${state.selectedDepartureDateTime!.year} • ${TimeOfDay.fromDateTime(state.selectedDepartureDateTime!).format(context)}',
                    style: ResponsiveFonts.bodySmall(context).copyWith(
                      color: const Color(0xFF2D2F32),
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: Color(0xFF167489),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleSelectionSection(
      BuildContext context, CabBookingState state)
  {
    // Show only first 3 vehicles initially, or all if expanded
    List<Map<String, dynamic>> displayedVehicles = state.showAllVehicles
        ? state.fetchedVehicles
        : state.fetchedVehicles.take(3).toList();

    return state.fetchedVehicles.isEmpty || state.fetchedVehicles == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.selectVehicleType,
                  style: ResponsiveFonts.headlineMedium(context).copyWith(
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF2D2F32),
                      fontSize: 16,
                      letterSpacing: 1),
                ),
                const SizedBox(height: 22),
                // Vehicle list without scroll - shows 3 initially
                Column(
                  children: displayedVehicles.asMap().entries.expand((entry) {
                    Map<String, dynamic> vehicle = entry.value;
                    bool isSelected =
                        state.selectedVehicle == vehicle['vehicleType'];
                    bool isExpanded = isSelected && state.isRideBooked;

                    List<Widget> widgets = [
                      GestureDetector(
                        onTap: () {
                          context
                              .read<CabBookingBloc>()
                              .add(SelectedVehicle(vehicle['vehicleType']));
                        },
                        child: Container(
                          height: isExpanded ? 320 : 85,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Stack(
                            children: [
                              // Expanded details section (behind the main card)
                              if (isExpanded)
                                Positioned(
                                  top: 65,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.only(
                                        bottomLeft: Radius.circular(12),
                                        bottomRight: Radius.circular(12),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 24),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Vehicle Type : ${vehicle['vehicleType']}',
                                              style:
                                                  ResponsiveFonts.headlineLarge(
                                                          context)
                                                      .copyWith(
                                                fontWeight: FontWeight.w400,
                                                color: const Color(0xFF3D3D3D),
                                                letterSpacing: 0.88,
                                                fontSize: 12,
                                              ),
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                Row(
                                                  children: [
                                                    ...(vehicle['otp']
                                                                ?.toString() ??
                                                            '2354')
                                                        .split('')
                                                        .map(
                                                            (digit) =>
                                                                Container(
                                                                  margin: const EdgeInsets
                                                                      .symmetric(
                                                                    horizontal:
                                                                        3,
                                                                    vertical: 2,
                                                                  ),
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .symmetric(
                                                                    horizontal:
                                                                        4,
                                                                    vertical: 1,
                                                                  ),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: const Color(
                                                                        0xFF167489),
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(4),
                                                                  ),
                                                                  child: Text(
                                                                    digit,
                                                                    style: ResponsiveFonts.titleLarge(
                                                                            context)
                                                                        .copyWith(
                                                                      color: Colors
                                                                          .white,
                                                                      fontSize:
                                                                          16,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                    ),
                                                                  ),
                                                                )),
                                                  ],
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  AppStrings.otpShareWithDriver,
                                                  style:
                                                      ResponsiveFonts.bodySmall(
                                                              context)
                                                          .copyWith(
                                                    color:
                                                        const Color(0xFF165e80),
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        Container(
                                          height: 1,
                                          color: const Color(0xFF0a94ac),
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceAround,
                                          children: [
                                            Column(
                                              children: [
                                                Text(
                                                  AppStrings.ridesCompleted,
                                                  style: ResponsiveFonts
                                                          .bodySmall(context)
                                                      .copyWith(
                                                          color: const Color(
                                                              0xff676767),
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          fontSize: 12),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  vehicle['ridesCompleted']
                                                          ?.toString() ??
                                                      '245',
                                                  style: ResponsiveFonts
                                                          .bodyMedium(context)
                                                      .copyWith(
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          color: const Color(
                                                              0xFF167489),
                                                          fontSize: 20,
                                                          letterSpacing: 1),
                                                ),
                                              ],
                                            ),
                                            Container(
                                              width: 1,
                                              height: 46,
                                              color: const Color(0xFF167489),
                                            ),
                                            Column(
                                              children: [
                                                Text(
                                                  AppStrings.ratingPrefix,
                                                  style: ResponsiveFonts
                                                          .bodySmall(context)
                                                      .copyWith(
                                                          color: const Color(
                                                              0xff676767),
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          fontSize: 12),
                                                ),
                                                const SizedBox(height: 4),
                                                Row(
                                                  children: [
                                                    const Icon(
                                                      Icons.star,
                                                      size: 16,
                                                      color: Colors.amber,
                                                    ),
                                                    const SizedBox(width: 2),
                                                    Text(
                                                      '4.8',
                                                      style: ResponsiveFonts
                                                              .bodyMedium(
                                                                  context)
                                                          .copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                              color: const Color(
                                                                  0xFF2d2f32),
                                                              fontSize: 20,
                                                              letterSpacing: 1),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            Container(
                                              width: 1,
                                              height: 46,
                                              color: const Color(0xFF167489),
                                            ),
                                            Column(
                                              children: [
                                                Text(
                                                  AppStrings.totalCost,
                                                  style: ResponsiveFonts
                                                          .bodySmall(context)
                                                      .copyWith(
                                                          color: const Color(
                                                              0xff676767),
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          fontSize: 12),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  vehicle["estimatedFare"] !=
                                                          null
                                                      ? "${vehicle["estimatedFare"]?.toString()}"
                                                      : "360.00",
                                                  style: ResponsiveFonts
                                                          .bodyMedium(context)
                                                      .copyWith(
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          color: const Color(
                                                              0xFF167489),
                                                          fontSize: 20,
                                                          letterSpacing: 1),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        Container(
                                          height: 1,
                                          color: const Color(0xFF167489),
                                        ),
                                        const SizedBox(height: 12),
                                        Center(
                                          child: GestureDetector(
                                            onTap: () {
                                              // Create booking data for cab
                                              final bookingData = BookingData
                                                  .defaultCabBooking
                                                  .copyWith(
                                                pickupLocation:
                                                    state.pickupText.isNotEmpty
                                                        ? state.pickupText
                                                        : BookingData
                                                            .defaultCabBooking
                                                            .pickupLocation,
                                                dropoffLocation: state
                                                        .destinationText
                                                        .isNotEmpty
                                                    ? state.pickupText
                                                    : BookingData
                                                        .defaultCabBooking
                                                        .dropoffLocation,
                                                stopLocation: state.hasStop &&
                                                        state
                                                            .stopText.isNotEmpty
                                                    ? state.stopText
                                                    : null,
                                              );

                                              context.push(
                                                "/home/travels/cabBooking/payment",
                                                extra: {
                                                  "bookingData": bookingData
                                                },
                                              );
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                border: Border.all(
                                                  color:
                                                      const Color(0xFFdbdbdb),
                                                  width: 1,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    AppStrings.paymentOption,
                                                    style: ResponsiveFonts
                                                            .bodySmall(context)
                                                        .copyWith(
                                                      color: Colors.grey,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 32),
                                      ],
                                    ),
                                  ),
                                ),
                              // Main vehicle card section (on top)
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xfffB1B1DD)
                                            .withOpacity(0.9)
                                        : const Color(0xfff4f4fd),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: isExpanded
                                        ? [
                                            BoxShadow(
                                              color:
                                                  Colors.black.withOpacity(0.1),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          color: const Color.fromARGB(
                                              0, 255, 255, 255),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Center(
                                          child: Image.asset(
                                            vehicle['image'] ?? AppImages.mini,
                                            width: 90,
                                            height: 90,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                vehicle['vehicleType'],
                                                style: ResponsiveFonts
                                                        .displaySmall(context)
                                                    .copyWith(
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: 18,
                                                  color: isSelected
                                                      ? const Color(0xFF167489)
                                                      : Colors.black87,
                                                  letterSpacing: 1,
                                                  height: 1.0,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              vehicle["estimatedFare"] != null
                                                  ? "${vehicle["estimatedFare"]?.toString()}"
                                                  : "360.00",
                                              style: ResponsiveFonts.bodyMedium(
                                                      context)
                                                  .copyWith(
                                                color: const Color(0xFF919191),
                                                fontSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.person,
                                                size: 16,
                                                color: Color(0xFF919191),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                '4',
                                                // vehicle['capacity'],
                                                style:
                                                    ResponsiveFonts.bodySmall(
                                                            context)
                                                        .copyWith(
                                                  color:
                                                      const Color(0xFF919191),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Text(
                                                '★★★★★ ',
                                                style:
                                                    ResponsiveFonts.bodySmall(
                                                            context)
                                                        .copyWith(
                                                  color: Colors.amber,
                                                ),
                                              ),
                                              Text(
                                                '4.8',
                                                style:
                                                    ResponsiveFonts.bodySmall(
                                                            context)
                                                        .copyWith(
                                                  color:
                                                      const Color(0xFF122243),
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              Text(
                                                ' (12 Reviews)',
                                                style:
                                                    ResponsiveFonts.bodySmall(
                                                            context)
                                                        .copyWith(
                                                  color:
                                                      const Color(0xFF58617B),
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ];
                    return widgets;
                  }).toList(),
                ),

                // "See more options" or "Show less" button
                if (state.fetchedVehicles.length > 3)
                  GestureDetector(
                    onTap: () {
                      context
                          .read<CabBookingBloc>()
                          .add(SetShowAllVehicleFlag());
                      // setState(() {
                      //   showAllVehicles = !showAllVehicles;
                      // });
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      margin: const EdgeInsets.only(top: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF167489),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            state.showAllVehicles
                                ? 'Show less options'
                                : 'See more options',
                            style: ResponsiveFonts.bodyMedium(context).copyWith(
                              color: const Color(0xFF167489),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            state.showAllVehicles
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: const Color(0xFF167489),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
  }

  // Widget _buildSavedLocationsSection(
  //     BuildContext context, CabBookingState state) {
  //   return Padding(
  //     padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             Row(
  //               children: [
  //                 Text(
  //                   AppStrings.savedLocation,
  //                   style: ResponsiveFonts.headlineMedium(context).copyWith(
  //                       fontWeight: FontWeight.w400,
  //                       color: Colors.black,
  //                       fontSize: 16,
  //                       letterSpacing: 1),
  //                 ),
  //                 if (_focusedField != 'none') ...[
  //                   const SizedBox(width: 8),
  //                   Container(
  //                     padding: const EdgeInsets.symmetric(
  //                         horizontal: 8, vertical: 4),
  //                     decoration: BoxDecoration(
  //                       color: _focusedField == 'current'
  //                           ? Colors.green
  //                           : _focusedField == 'stop'
  //                               ? Colors.orange
  //                               : Colors.red,
  //                       borderRadius: BorderRadius.circular(12),
  //                     ),
  //                     child: Text(
  //                       _focusedField == 'current'
  //                           ? 'Pickup'
  //                           : _focusedField == 'stop'
  //                               ? 'Stop'
  //                               : 'Destination',
  //                       style: ResponsiveFonts.bodySmall(context).copyWith(
  //                         color: Colors.white,
  //                         fontWeight: FontWeight.w600,
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ],
  //             ),
  //             // TextButton.icon(
  //             //   onPressed: () async {
  //             //     final result = await Navigator.push(
  //             //       context,
  //             //       MaterialPageRoute(
  //             //         builder: (context) => const SavedAddressesScreen(),
  //             //       ),
  //             //     );
  //             //     if (result == true) {
  //             //       _loadSavedAddresses();
  //             //     }
  //             //   },
  //             //   icon: const Icon(Icons.settings, size: 16),
  //             //   label: Text(
  //             //     'Manage',
  //             //     style: ResponsiveFonts.bodyMedium(context).copyWith(
  //             //       color: const Color(0xFF167489),
  //             //       fontWeight: FontWeight.w600,
  //             //     ),
  //             //   ),
  //             // ),
  //           ],
  //         ),
  //         const SizedBox(height: 12),
  //         // Show empty state or saved locations
  //         if (_recentRides.isEmpty)
  //           Container(
  //             padding: const EdgeInsets.all(20),
  //             decoration: BoxDecoration(
  //               color: Colors.grey[50],
  //               borderRadius: BorderRadius.circular(12),
  //               border: Border.all(
  //                 color: Colors.grey[200]!,
  //                 width: 1,
  //               ),
  //             ),
  //             child: Column(
  //               children: [
  //                 Icon(
  //                   Icons.location_off,
  //                   size: 48,
  //                   color: Colors.grey[400],
  //                 ),
  //                 const SizedBox(height: 12),
  //                 Text(
  //                   AppStrings.noSavedLocation,
  //                   style: ResponsiveFonts.headlineSmall(context).copyWith(
  //                     color: Colors.grey[600],
  //                     fontWeight: FontWeight.w600,
  //                   ),
  //                 ),
  //                 const SizedBox(height: 8),
  //                 Text(
  //                   AppStrings.frequentlyVisitedPlace,
  //                   style: ResponsiveFonts.bodyMedium(context).copyWith(
  //                     color: Colors.grey[500],
  //                   ),
  //                   textAlign: TextAlign.center,
  //                 ),
  //               ],
  //             ),
  //           )
  //         else
  //           ...savedLocations.map(
  //             (location) => GestureDetector(
  //               onTap: () {
  //                 // Smart fill: if a field is focused, fill it directly
  //                 if (_focusedField == 'current') {
  //                   setState(() {
  //                     _pickupController.text = location['address'];
  //                   });
  //                   // Show a brief success animation
  //                   _showQuickFillAnimation(
  //                       'Pickup location filled!', Colors.green);
  //                 } else if (_focusedField == 'stop') {
  //                   setState(() {
  //                     _stopController.text = location['address'];
  //                   });
  //                   // Show a brief success animation
  //                   _showQuickFillAnimation(
  //                       'Stop location filled!', Colors.orange);
  //                 } else if (_focusedField == 'destination') {
  //                   setState(() {
  //                     _destinationController.text = location['address'];
  //                   });
  //                   // Show a brief success animation
  //                   _showQuickFillAnimation('Destination filled!', Colors.red);
  //                 } else {
  //                   // Show dialog to select destination or current location
  //                   _showLocationSelectionDialog(location, state);
  //                 }
  //               },
  //               child: Container(
  //                 margin: const EdgeInsets.only(bottom: 12),
  //                 padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
  //                 decoration: BoxDecoration(
  //                   color: const Color.fromARGB(255, 177, 177, 221),
  //                   borderRadius: BorderRadius.circular(12),
  //                   border: Border.all(
  //                     color: const Color(0xFFF0F0F8),
  //                     width: 1,
  //                   ),
  //                 ),
  //                 child: Row(
  //                   children: [
  //                     Container(
  //                       width: 40,
  //                       height: 40,
  //                       decoration: BoxDecoration(
  //                         color: Colors.white,
  //                         borderRadius: BorderRadius.circular(8),
  //                       ),
  //                       child: Icon(
  //                         location['icon'],
  //                         color: const Color.fromARGB(255, 177, 177, 221),
  //                         size: 20,
  //                       ),
  //                     ),
  //                     const SizedBox(width: 16),
  //                     Expanded(
  //                       child: Column(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           Text(
  //                             location['name'],
  //                             style: ResponsiveFonts.headlineSmall(context)
  //                                 .copyWith(
  //                               fontWeight: FontWeight.bold,
  //                               color: Colors.black87,
  //                             ),
  //                           ),
  //                           const SizedBox(height: 4),
  //                           Text(
  //                             location['address'],
  //                             style:
  //                                 ResponsiveFonts.bodySmall(context).copyWith(
  //                               color: Colors.black87,
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                     Container(
  //                       width: 32,
  //                       height: 32,
  //                       decoration: BoxDecoration(
  //                         color: Colors.white,
  //                         borderRadius: BorderRadius.circular(16),
  //                       ),
  //                       child: const Icon(
  //                         Icons.arrow_forward_ios_outlined,
  //                         color: Color.fromARGB(255, 177, 177, 221),
  //                         size: 16,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           ),
  //         const SizedBox(height: 16),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildActionButtons(BuildContext context, CabBookingState state) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: 16, // Reduced bottom padding since SafeArea handles it
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          children: [
            const SizedBox(height: 8),
            if (state.isRideBooked)
              GestureDetector(
                onTap: () {
                  loadRecentRides();
                  context.read<CabBookingBloc>().add(
                      CancelRide(isRideBooked: false, selectedVehicle: ''));
                },
                child: Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Center(
                    child: Text(
                      AppStrings.cancelRide,
                      style: ResponsiveFonts.titleLarge(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              )
            else
              // Two buttons when ride is not booked
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        context.pop();
                      },
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: const Color(0xFFC8C8C8)),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Center(
                          child: Text(
                            AppStrings.cancel,
                            style: ResponsiveFonts.titleLarge(context).copyWith(
                              color: const Color(0xFFC8C8C8),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: state.selectedVehicle == ''
                          ? null
                          : () async {
                              if (_pickupController.text.trim().isEmpty) {
                                _showValidationMessage(
                                    AppStrings.plsEnterPickupLocation,
                                    Colors.orange);
                                return;
                              }

                              if (_destinationController.text.trim().isEmpty) {
                                _showValidationMessage(
                                    AppStrings.plsEnterDestination, Colors.red);
                                return;
                              }

                              if (state.pickupLocation == null ||
                                  state.dropLocation == null) {
                                _showValidationMessage(
                                    "Please select locations from suggestions.",
                                    Colors.red);
                                return;
                              }

                              final Map<String, dynamic>
                                  selectedVehicleDetails =
                                  state.fetchedVehicles.firstWhere(
                                (vehicle) =>
                                    vehicle['vehicleType'] ==
                                    state.selectedVehicle,
                                orElse: () => {},
                              );
                              final ride = RecentRide(
                                pickupText: state.pickupText,
                                pickupLat: state.pickupLocation!.latitude,
                                pickupLng: state.pickupLocation!.longitude,
                                dropText: state.destinationText,
                                dropLat: state.dropLocation!.latitude,
                                dropLng: state.dropLocation!.longitude,
                              );

                              await SharedPrefHelper.saveRide(ride);
                              bloc.add(
                                AttemptBooking(
                                  isRideBooked: true,
                                  selectedVehicleDetails:
                                      selectedVehicleDetails,
                                  pickupLatLng: state.pickupLocation,
                                  pickupAddress: state.pickupText,
                                  stopLatLng: state.stopLocation,
                                  stopAddress: state.stopText,
                                  dropoffLatLng: state.dropLocation,
                                  dropoffAddress: state.destinationText,
                                ),
                              );
                            },
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: state.selectedVehicle == ''
                              ? Colors.white
                              : const Color(0xFF167489), // Always enabled
                          border: Border.all(
                              color: state.selectedVehicle == ''
                                  ? const Color(0xFFC8C8C8)
                                  : const Color(0xFF167489)),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Center(
                          child: Text(
                            AppStrings.bookRide,
                            style: ResponsiveFonts.titleLarge(context).copyWith(
                              fontWeight: FontWeight.bold,
                              color: state.selectedVehicle == ''
                                  ? const Color(0xFFC8C8C8)
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBarBottomSheet(
      BuildContext context, CabBookingState state) {
    return DraggableScrollableSheet(
      snap: true,
      initialChildSize: 0.28,
      minChildSize: 0.28,
      maxChildSize: 0.6,
      builder: (context, scrollController) {
        return GestureDetector(
          onVerticalDragStart: (_) {},
          behavior: HitTestBehavior.translucent,
          // allows gestures to pass through
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
            ),
            child: CustomScrollView(
              controller: scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          width: 40,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title
                            Text(
                              "Trip requested",
                              style: ResponsiveFonts.headlineMedium(context)
                                  .copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF2D2F32),
                                      fontSize: 18,
                                      letterSpacing: 0.25),
                            ),
                            const SizedBox(height: 4),

                            // Subtitle
                            Text(
                              "Finding drivers nearby",
                              style:
                                  ResponsiveFonts.accentText(context).copyWith(
                                fontWeight: FontWeight.w400,
                                color: Colors.grey[700],
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),

                            TimedProgressBar(
                              duration: const Duration(seconds: 180),
                              color: const Color(0xFF167489),
                              backgroundColor: Colors.grey[300]!,
                              height: 5,
                            ),
                            const SizedBox(height: 20),

                            // Trip details
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                  color: const Color(0xFFF6F7F8),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFF167489),
                                  )),
                              child: Row(
                                children: [
                                  const Icon(Icons.directions_car,
                                      color: Color(0xFF167489)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Trip details",
                                          style: ResponsiveFonts.accentText(
                                                  context)
                                              .copyWith(
                                            fontWeight: FontWeight.w400,
                                            color: Colors.grey[600],
                                            fontSize: 14,
                                            // letterSpacing: 0.25
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "Meet at the pickup point",
                                          style: ResponsiveFonts.headlineSmall(
                                                  context)
                                              .copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                      const Color(0xFF2D2F32),
                                                  fontSize: 16,
                                                  letterSpacing: 0.25),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _showTripDetails = !_showTripDetails;
                                        });
                                      },
                                      icon: Icon(
                                          _showTripDetails
                                              ? Icons.keyboard_arrow_up_sharp
                                              : Icons.keyboard_arrow_down_sharp,
                                          color: Colors.grey[600])),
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
                                      duration:
                                          const Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                      child: Column(
                                        key: const ValueKey(
                                            "tripDetailsExpanded"),
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF6F7F8),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: const Color(0xFF167489),
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.1),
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
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        "Pickup Location",
                                                        style: ResponsiveFonts
                                                                .accentText(
                                                                    context)
                                                            .copyWith(
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          color:
                                                              Colors.grey[600],
                                                          fontSize: 14,
                                                          // letterSpacing: 0.25
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        state.pickupText,
                                                        style: ResponsiveFonts
                                                                .headlineSmall(
                                                                    context)
                                                            .copyWith(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: const Color(
                                                                    0xFF2D2F32),
                                                                fontSize: 16,
                                                                letterSpacing:
                                                                    0.25),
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
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: const Color(0xFF167489),
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.1),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, -2),
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              children: [
                                                Image.asset(
                                                  AppImages
                                                      .destinationLocationIcon,
                                                  height: 20,
                                                  width: 20,
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        "Drop Location",
                                                        style: ResponsiveFonts
                                                                .accentText(
                                                                    context)
                                                            .copyWith(
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          color:
                                                              Colors.grey[600],
                                                          fontSize: 14,
                                                          // letterSpacing: 0.25
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        state.destinationText,
                                                        style: ResponsiveFonts
                                                                .headlineSmall(
                                                                    context)
                                                            .copyWith(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: const Color(
                                                                    0xFF2D2F32),
                                                                fontSize: 16,
                                                                letterSpacing:
                                                                    0.25),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                _showTripDetails =
                                                    !_showTripDetails;
                                              });
                                              loadRecentRides();
                                              context
                                                  .read<CabBookingBloc>()
                                                  .add(RideSearchCancelled(
                                                      rideId: state.rideId
                                                          .toString()));
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 8),
                                              alignment: Alignment.center,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                color: Colors.redAccent,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black
                                                        .withOpacity(0.1),
                                                    blurRadius: 10,
                                                    offset: const Offset(0, -2),
                                                  ),
                                                ],
                                              ),
                                              child: Text(
                                                "Cancel Ride",
                                                style: ResponsiveFonts
                                                        .headlineSmall(context)
                                                    .copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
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
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
