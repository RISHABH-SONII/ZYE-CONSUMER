import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:zye/core/constants/app_strings.dart';
import 'package:zye/core/helpers/responsive_fonts.dart';
import 'package:zye/core/widgets/leftPartHeader.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_bloc.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_event.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_state.dart';

class CabBookingScreen extends StatefulWidget {
  const CabBookingScreen({super.key});

  @override
  State<CabBookingScreen> createState() => _CabBookingScreenState();
}

class _CabBookingScreenState extends State<CabBookingScreen> {
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _stopController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<CabBookingBloc>().add(LoadInitialBookingData());
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _stopController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      resizeToAvoidBottomInset: false,
      body: BlocConsumer<CabBookingBloc, CabBookingState>(
        listener: (context, state) {
          if (state.status == CabBookingStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage ?? 'Unknown error')),
            );
          }

          // Keep controllers in sync when bloc updates
          if (_pickupController.text != state.pickupText) {
            _pickupController.text = state.pickupText;
            _pickupController.selection = TextSelection.fromPosition(
              TextPosition(offset: _pickupController.text.length),
            );
          }
          if (_stopController.text != state.stopText) {
            _stopController.text = state.stopText;
            _stopController.selection = TextSelection.fromPosition(
              TextPosition(offset: _stopController.text.length),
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
          return SafeArea(
            child: Stack(
              children: [
                // Main content using NestedScrollView for proper scroll coordination
                NestedScrollView(
                  headerSliverBuilder:
                      (BuildContext context, bool innerBoxIsScrolled) {
                    return <Widget>[
                      SliverToBoxAdapter(
                        child: _buildMapSection(context, state),
                      ),
                    ];
                  },
                  body: Container(
                    decoration: const BoxDecoration(
                      color: Color(
                          0xFFF8F9FA), // Light gray background instead of gradient
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      physics: const ClampingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // _buildBookYourCabSection(),
                        ],
                      ),
                    )
                    // SingleChildScrollView(
                    //   padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    //   // Add bottom padding for action buttons
                    //   physics: const ClampingScrollPhysics(),
                    //   // Better scroll behavior
                    //   child: Column(
                    //     crossAxisAlignment: CrossAxisAlignment.start,
                    //     children: [
                    //       _buildBookYourCabSection(),
                    //       const SizedBox(height: 20),
                    //       _buildTimeSelectionSection(),
                    //       const SizedBox(height: 20),
                    //       _buildVehicleSelectionSection(),
                    //       const SizedBox(height: 20),
                    //       _buildSavedLocationsSection(),
                    //     ],
                    //   ),
                    // ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMapSection(BuildContext context, CabBookingState state) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300), // Smooth height animation
      height: state.hasStop ? 350 : 300, // Increase height when stop is added
      // height: 350,
      child: Stack(
        children: [
          // Real Google Map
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
                child: GoogleMap(
                  onMapCreated: (GoogleMapController controller) {
                    context
                        .read<CabBookingBloc>()
                        .add(UpdateMapController(controller));
                    // _mapController = controller;
                  },
                  initialCameraPosition: CameraPosition(
                    target:
                        state.pickupLocation ?? const LatLng(22.7196, 75.8577),
                    zoom: 15.0,
                  ),
                  markers: state.markers,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapType: MapType.normal,
                  onTap: (LatLng position) {
                    // Handle map tap if needed
                  },
                ),
              ),
            ),
          ),
          // Gradient overlay for better text visibility
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [
                    Color.fromARGB(120, 22, 116, 137),
                    Color.fromARGB(0, 255, 255, 255),
                  ],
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
              children: [
                // _buildUserProfile(),
                LeftPartHeader(
                  userName: state.userName,
                  isNotificationVisible: false,
                ),
                const SizedBox(height: 90),
                _buildLocationInputs(context, state),
              ],
            ),
          ),
          // Add a stop button
          AnimatedPositioned(
            duration:
                const Duration(milliseconds: 300), // Smooth position animation
            top: state.hasStop ? 210 : 186, // Move down when stop is active
            right: state.hasStop
                ? 60
                : 80, // Move closer when stop is active to avoid overlap
            child: Column(
              children: [
                GestureDetector(
                  onTap: () {
                    context.read<CabBookingBloc>().add(ToggleStop());
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: state.hasStop ? Colors.red : Colors.green,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF167489),
                        width: 10,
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
                      size: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationInputs(BuildContext context, CabBookingState state) {
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width:
            MediaQuery.of(context).size.width * (state.hasStop ? 0.85 : 0.75),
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
              state: state,
              // controller: _currentLocationController,
              // focusNode: _currentLocationFocus,
              // isFocused: _focusedField == 'current',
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
                state: state,
                // controller: _stopLocationController,
                // focusNode: _stopLocationFocus,
                // isFocused: _focusedField == 'stop',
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
              state: state,
              // controller: _destinationController,
              // focusNode: _destinationFocus,
              // isFocused: _focusedField == 'destination',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeAheadField({
    required BuildContext context,
    required String fieldType, // 'pickup', 'stop', 'destination'
    required TextEditingController controller,
    required IconData icon,
    required String hintText,
    required Color color,
    required CabBookingState state,
    // required FocusNode focusNode,
    // required bool isFocused,
  }) {
    return Row(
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
            // focusNode: focusNode,
            hideOnEmpty: false,
            hideOnError: false,
            hideOnLoading: false,
            debounceDuration: const Duration(milliseconds: 300),
            suggestionsCallback: (query) async {
              if (query.isEmpty) {
                context.read<CabBookingBloc>().add(ClearSuggestions());
                return [];
              }
              context
                  .read<CabBookingBloc>()
                  .add(FetchLocationSuggestions(query));
              return state.suggestions;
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
              );
            },
            onSelected: (dynamic suggestion) async {
              FocusScope.of(context).unfocus();
              context
                  .read<CabBookingBloc>()
                  .add(LocationSuggestionSelected(fieldType, suggestion));
            },

            builder: (context, controller, focusNode) {
              return TextField(
                controller: controller,
                focusNode: focusNode,
                onChanged: (value) {
                  if (fieldType == 'pickup') {
                    context
                        .read<CabBookingBloc>()
                        .add(PickupTextChanged(value));
                  } else if (fieldType == 'stop') {
                    context.read<CabBookingBloc>().add(StopTextChanged(value));
                  } else {
                    context
                        .read<CabBookingBloc>()
                        .add(DestinationTextChanged(value));
                  }
                },
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: ResponsiveFonts.bodySmall(context).copyWith(
                    color: Colors.grey,
                    fontWeight: FontWeight.w400,
                    height: 1.0,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                ),
                style: ResponsiveFonts.bodySmall(context).copyWith(
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                  height: 1.0,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Widget _buildBookYourCabSection() {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       const SizedBox(
  //         height: 16,
  //       ),
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Text(
  //             AppStrings.bookYourCab,
  //             style: ResponsiveFonts.headlineMedium(context).copyWith(
  //                 fontWeight: FontWeight.w500,
  //                 color: const Color(0xFF2D2F32),
  //                 fontSize: 20),
  //           ),
  //           GestureDetector(
  //             onTap: () {
  //               setState(() {
  //                 if (bookingType == 'Book for self') {
  //                   bookingType = 'Someone else';
  //                   isBookingForSomeone = true;
  //                 } else {
  //                   bookingType = 'Book for self';
  //                   isBookingForSomeone = false;
  //                 }
  //               });
  //             },
  //             child: Container(
  //               padding:
  //               const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  //               decoration: BoxDecoration(
  //                 color: const Color(0xFF167489),
  //                 borderRadius: BorderRadius.circular(20),
  //               ),
  //               child: Row(
  //                 mainAxisSize: MainAxisSize.min,
  //                 children: [
  //                   Text(
  //                     bookingType,
  //                     style: ResponsiveFonts.bodySmall(context).copyWith(
  //                       color: Colors.white,
  //                       fontWeight: FontWeight.w500,
  //                     ),
  //                   ),
  //                   const SizedBox(width: 4),
  //                   const Icon(
  //                     Icons.keyboard_arrow_down,
  //                     color: Colors.white,
  //                     size: 16,
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //       if (isBookingForSomeone) ...[
  //         const SizedBox(height: 16),
  //         Column(
  //           children: [
  //             Container(
  //               width: double.infinity,
  //               padding:
  //               const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
  //               decoration: BoxDecoration(
  //                 color: Colors.white,
  //                 borderRadius: BorderRadius.circular(25),
  //                 boxShadow: [
  //                   BoxShadow(
  //                     color: Colors.black.withOpacity(0.05),
  //                     blurRadius: 4,
  //                     offset: const Offset(0, 2),
  //                   ),
  //                 ],
  //               ),
  //               child: TextField(
  //                 decoration: InputDecoration(
  //                   hintText: AppStrings.forWhomYouAreBooking,
  //                   hintStyle: ResponsiveFonts.bodyMedium(context).copyWith(
  //                     color: Colors.grey.shade500,
  //                     fontWeight: FontWeight.w400,
  //                   ),
  //                   border: InputBorder.none,
  //                   contentPadding: EdgeInsets.zero,
  //                 ),
  //               ),
  //             ),
  //             const SizedBox(height: 8),
  //             Container(
  //               width: double.infinity,
  //               padding:
  //               const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
  //               decoration: BoxDecoration(
  //                 color: Colors.white,
  //                 borderRadius: BorderRadius.circular(25),
  //                 boxShadow: [
  //                   BoxShadow(
  //                     color: Colors.black.withOpacity(0.05),
  //                     blurRadius: 4,
  //                     offset: const Offset(0, 2),
  //                   ),
  //                 ],
  //               ),
  //               child: TextField(
  //                 decoration: InputDecoration(
  //                   hintText: AppStrings.enterMobileNumberOfPerson,
  //                   hintStyle: ResponsiveFonts.bodyMedium(context).copyWith(
  //                     color: Colors.grey.shade500,
  //                     fontWeight: FontWeight.w400,
  //                   ),
  //                   border: InputBorder.none,
  //                   contentPadding: EdgeInsets.zero,
  //                 ),
  //               ),
  //             ),
  //           ],
  //         ),
  //       ],
  //       const SizedBox(height: 16),
  //       Row(
  //         children: rideTypes
  //             .asMap()
  //             .entries
  //             .expand((entry) {
  //           int index = entry.key;
  //           Map<String, dynamic> type = entry.value;
  //           bool isSelected = selectedRideType == type['name'];
  //
  //           List<Widget> widgets = [
  //             Expanded(
  //               child: GestureDetector(
  //                 onTap: () => setState(() => selectedRideType = type['name']),
  //                 child: Container(
  //                   padding: const EdgeInsets.symmetric(vertical: 16),
  //                   decoration: BoxDecoration(
  //                     color:
  //                     isSelected ? const Color(0xFF167489) : Colors.white,
  //                     borderRadius: BorderRadius.circular(12),
  //                   ),
  //                   child: Column(
  //                     children: [
  //                       if (type['icon'] is IconData)
  //                         Icon(
  //                           type['icon'],
  //                           color: isSelected
  //                               ? Colors.white
  //                               : const Color(0xFFC8C8C8),
  //                           size: 24,
  //                         )
  //                       else
  //                         if (type['icon'] is String)
  //                           Image.asset(
  //                             type['icon'],
  //                             width: 24,
  //                             height: 24,
  //                             color: isSelected
  //                                 ? Colors.white
  //                                 : const Color(0xFFC8C8C8),
  //                           ),
  //                       const SizedBox(height: 8),
  //                       Text(
  //                         type['name'],
  //                         style: ResponsiveFonts.bodySmall(context).copyWith(
  //                           fontWeight: FontWeight.w500,
  //                           color: isSelected
  //                               ? Colors.white
  //                               : const Color(0xFFC8C8C8),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ];
  //
  //           // Add vertical divider after each card except the last one
  //           if (index < rideTypes.length - 1) {
  //             widgets.add(
  //               Container(
  //                 width: 1,
  //                 height: 46,
  //                 margin: const EdgeInsets.symmetric(horizontal: 16),
  //                 decoration: BoxDecoration(
  //                   border: Border.all(
  //                     color: const Color(0xFF9696BE),
  //                     width: 1,
  //                   ),
  //                 ),
  //               ),
  //             );
  //           }
  //
  //           return widgets;
  //         }).toList(),
  //       ),
  //     ],
  //   );
  // }
}
