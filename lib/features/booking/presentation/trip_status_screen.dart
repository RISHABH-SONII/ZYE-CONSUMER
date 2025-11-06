import 'package:flutter/material.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/constants/app_strings.dart';

import '../../../core/helpers/responsive_fonts.dart';

enum TripStatusUI {
  driverArriving,
  arrivedDialog,
  rateDriver,
  rateDriverWithIssues,
}

class TripStatusScreen extends StatefulWidget {
  const TripStatusScreen({super.key});

  @override
  State<TripStatusScreen> createState() => _TripStatusScreenState();
}

class _TripStatusScreenState extends State<TripStatusScreen> {
  TripStatusUI _uiState = TripStatusUI.driverArriving;
  int _rating = 0;
  final List<String> _selectedIssues = [];

  final List<String> _issues = [
    AppStrings.wrongDriver,
    AppStrings.demandedExtraPayment,
    AppStrings.harshStopAndStart,
    AppStrings.aggressiveDriving,
    AppStrings.talkingOnPhone,
  ];

  void _showArrivedDialog() {
    setState(() => _uiState = TripStatusUI.arrivedDialog);
  }

  void _showRateDriver() {
    setState(() => _uiState = TripStatusUI.rateDriver);
  }

  void _showRateDriverWithIssues() {
    setState(() => _uiState = TripStatusUI.rateDriverWithIssues);
  }

  void _backToArriving() {
    setState(() => _uiState = TripStatusUI.driverArriving);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Map background with gradient overlay
          SizedBox.expand(
            child: Stack(
              children: [
                Image.asset(
                  AppImages.map,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white,
                        Color(0xFFb1b1dd),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Main content
          Column(
            children: [
              const SizedBox(height: 40),
              // Pickup and dropoff card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFFB6F5C9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.my_location,
                              color: Colors.black),
                        ),
                        title: Text(
                          '656 East Depot Lane Bronx, NY',
                          style: ResponsiveFonts.titleLarge(context).copyWith(
                            color: Colors.black87,
                          ),
                        ),
                        subtitle: Text(
                          'Pickup',
                          style: ResponsiveFonts.bodySmall(context).copyWith(
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.my_location,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      Container(
                        height: 1,
                        color: Colors.grey.shade200,
                      ),
                      ListTile(
                        title: Text(
                          '123 Main Street Bronx, NY',
                          style: ResponsiveFonts.titleLarge(context).copyWith(
                            color: Colors.black87,
                          ),
                        ),
                        subtitle: Text(
                          'Dropoff',
                          style: ResponsiveFonts.bodySmall(context).copyWith(
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Driver info card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              AppStrings.driverArrivingIn,
                              style: ResponsiveFonts.headlineMedium(context)
                                  .copyWith(
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              '2 mins',
                              style: ResponsiveFonts.headlineMedium(context)
                                  .copyWith(
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF167489),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: const Color(0xFF167489),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sushant Singh',
                                    style:
                                        ResponsiveFonts.headlineSmall(context)
                                            .copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'WB18P5834',
                                    style: ResponsiveFonts.bodyMedium(context)
                                        .copyWith(
                                      color: Colors.black54,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Toyota Calya',
                                    style: ResponsiveFonts.bodyMedium(context)
                                        .copyWith(
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '4.8',
                                      style: ResponsiveFonts.bodyMedium(context)
                                          .copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '245 rides',
                                  style: ResponsiveFonts.bodySmall(context)
                                      .copyWith(
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {},
                                icon: const Icon(Icons.phone, size: 16),
                                label: Text(
                                  AppStrings.call,
                                  style: ResponsiveFonts.bodyMedium(context)
                                      .copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {},
                                icon: const Icon(Icons.message, size: 16),
                                label: Text(
                                  AppStrings.message,
                                  style: ResponsiveFonts.bodyMedium(context)
                                      .copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF167489),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Spacer(),
              // Bottom action buttons
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _showArrivedDialog,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF167489),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          AppStrings.driverArrived,
                          style: ResponsiveFonts.titleLarge(context).copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.sos,
                          color: Colors.red,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Arrived at destination dialog
          if (_uiState == TripStatusUI.arrivedDialog)
            Center(
              child: Container(
                width: 320,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 24,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: Color(0xFFb1b1dd),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.location_on,
                          color: Colors.white, size: 40),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      AppStrings.youHaveArrivedAtYourDestination,
                      textAlign: TextAlign.center,
                      style: ResponsiveFonts.headlineLarge(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF167489),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppStrings.seeYouOnTheNextTrip,
                      textAlign: TextAlign.center,
                      style: ResponsiveFonts.titleLarge(context).copyWith(
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _showRateDriver,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF167489),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(AppStrings.ok,
                            style:
                                TextStyle(fontSize: 16, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          // Rate driver bottom sheet
          if (_uiState == TripStatusUI.rateDriver ||
              _uiState == TripStatusUI.rateDriverWithIssues)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 16,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            AppImages.user,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(AppStrings.rateDriver,
                                  style: ResponsiveFonts.headlineSmall(context)
                                      .copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF167489),
                                  )),
                              const SizedBox(height: 2),
                              Text('Sushant Singh',
                                  style: ResponsiveFonts.headlineSmall(context)
                                      .copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF167489),
                                  )),
                              Text('WB18P5834',
                                  style: ResponsiveFonts.bodyMedium(context)
                                      .copyWith(
                                    color: Colors.black,
                                  )),
                              Text('Toyota Calya',
                                  style: ResponsiveFonts.bodyMedium(context)
                                      .copyWith(
                                    color: Colors.black54,
                                  )),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.star,
                                color: Colors.amber, size: 20),
                            const SizedBox(width: 2),
                            Text('4.8',
                                style: ResponsiveFonts.bodyMedium(context)
                                    .copyWith(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(AppStrings.howDriver,
                        style: ResponsiveFonts.titleLarge(context)
                            .copyWith(fontWeight: FontWeight.bold)),
                    if (_uiState == TripStatusUI.rateDriverWithIssues)
                      const Padding(
                        padding: EdgeInsets.only(top: 2.0),
                        child: Text(AppStrings.plsRateDriver,
                            style:
                                TextStyle(fontSize: 13, color: Colors.black54)),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                          5,
                          (i) => IconButton(
                                icon: Icon(
                                  i < _rating ? Icons.star : Icons.star_border,
                                  color: Colors.amber,
                                  size: 32,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _rating = i + 1;
                                    if (_rating <= 3) {
                                      _uiState =
                                          TripStatusUI.rateDriverWithIssues;
                                    } else {
                                      _uiState = TripStatusUI.rateDriver;
                                    }
                                  });
                                },
                              )),
                    ),
                    if (_uiState == TripStatusUI.rateDriverWithIssues) ...[
                      const SizedBox(height: 8),
                      const Text(AppStrings.selectIssues,
                          style:
                              TextStyle(fontSize: 13, color: Colors.black54)),
                      const SizedBox(height: 2),
                      const Text(AppStrings.chooseUpTo5Issues,
                          style: TextStyle(fontSize: 13, color: Colors.red)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _issues.map((issue) {
                          final selected = _selectedIssues.contains(issue);
                          return ChoiceChip(
                            label: Text(issue,
                                style: const TextStyle(fontSize: 13)),
                            selected: selected,
                            selectedColor: const Color(0xFFb1b1dd),
                            onSelected: (val) {
                              setState(() {
                                if (selected) {
                                  _selectedIssues.remove(issue);
                                } else if (_selectedIssues.length < 5) {
                                  _selectedIssues.add(issue);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _backToArriving,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                  color: Color(0xFFB1B1DD), width: 2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text(AppStrings.cancel,
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFB1B1DD))),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFB1B1DD),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              elevation: 0,
                            ),
                            child: const Text(AppStrings.submit,
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      // Bottom navigation bar
      bottomNavigationBar: Container(
        height: 72,
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Icon(Icons.home_outlined, size: 32, color: Color(0xFFB1B1DD)),
            Icon(Icons.assignment_outlined, size: 32, color: Color(0xFFB1B1DD)),
            Icon(Icons.receipt_long_outlined,
                size: 32, color: Color(0xFFB1B1DD)),
            Icon(Icons.person_outline, size: 32, color: Color(0xFFB1B1DD)),
          ],
        ),
      ),
      floatingActionButton: _buildDemoFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildDemoFAB() {
    // For demo: switch between states
    return PopupMenuButton<TripStatusUI>(
      icon: const Icon(Icons.tune, color: Color(0xFF167489)),
      onSelected: (ui) => setState(() => _uiState = ui),
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: TripStatusUI.driverArriving,
          child: Text(AppStrings.driverArriving),
        ),
        const PopupMenuItem(
          value: TripStatusUI.arrivedDialog,
          child: Text(AppStrings.arrivedDialog),
        ),
        const PopupMenuItem(
          value: TripStatusUI.rateDriver,
          child: Text(AppStrings.rateDriver),
        ),
        const PopupMenuItem(
          value: TripStatusUI.rateDriverWithIssues,
          child: Text(AppStrings.rateDriverAndIssues),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;

  const _StatItem({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            if (icon != null)
              Icon(icon, color: iconColor ?? Colors.black54, size: 18),
            if (icon != null) const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF167489),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
      ],
    );
  }
}
