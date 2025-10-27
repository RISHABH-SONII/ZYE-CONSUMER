import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ScrollableDateTimeBottomSheet extends StatefulWidget {
  final DateTime? initialDateTime;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String title;
  final Color primaryColor;

  const ScrollableDateTimeBottomSheet({
    Key? key,
    this.initialDateTime,
    this.firstDate,
    this.lastDate,
    this.title = 'Select date and time',
    this.primaryColor = const Color(0xFF167489),
  }) : super(key: key);

  @override
  State<ScrollableDateTimeBottomSheet> createState() => _ScrollableDateTimeBottomSheetState();
}

class _ScrollableDateTimeBottomSheetState extends State<ScrollableDateTimeBottomSheet> {
  late DateTime _selectedDate;
  late int _selectedHour;
  late int _selectedMinute;
  late bool _isAm;
  late List<DateTime> _availableDates;
  late List<int> _hours;
  late List<int> _minutes;
  late List<String> _amPmOptions;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    final initialDateTime = widget.initialDateTime ?? now.add(const Duration(minutes: 30));
    _selectedDate = DateTime(initialDateTime.year, initialDateTime.month, initialDateTime.day);
    _selectedHour = initialDateTime.hour % 12 == 0 ? 12 : initialDateTime.hour % 12;
    _selectedMinute = initialDateTime.minute;
    _isAm = initialDateTime.hour < 12;

    // Generate available dates (next 30 days)
    final firstDate = widget.firstDate ?? now;
    final lastDate = widget.lastDate ?? now.add(const Duration(days: 30));
    _availableDates = [];
    for (int i = 0; i <= lastDate.difference(firstDate).inDays; i++) {
      _availableDates.add(firstDate.add(Duration(days: i)));
    }

    // Generate hours (1 to 12 for 12-hour format)
    _hours = List.generate(12, (index) => index + 1);

    // Generate minutes (0 to 59)
    _minutes = List.generate(60, (index) => index);

    // AM/PM options
    _amPmOptions = ['AM', 'PM'];
  }

  String _formatDate(DateTime date) {
    return DateFormat('EEE dd MMM').format(date);
  }

  DateTime _getSelectedDateTime() {
    int hour = _selectedHour;
    if (!_isAm && _selectedHour != 12) hour += 12;
    if (_isAm && _selectedHour == 12) hour = 0;
    return DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      hour,
      _selectedMinute,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.45, // Increased from 0.35 to 0.45
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color:  Color(0xFF167489), // Changed to match app theme
                ),
              ),
            ),
          ),
          Divider(height: 1, color: Colors.grey.shade300),

          // Wheel selection
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Date wheel
                SizedBox(
                  width: 120,
                  child: CupertinoPicker(
                    itemExtent: 40,
                    onSelectedItemChanged: (index) {
                      setState(() {
                        _selectedDate = _availableDates[index];
                      });
                    },
                    children: _availableDates
                        .map((date) => Center(
                              child: Text(
                                _formatDate(date),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                // Hour wheel
                SizedBox(
                  width: 50,
                  child: CupertinoPicker(
                    itemExtent: 40,
                    onSelectedItemChanged: (index) {
                      setState(() {
                        _selectedHour = _hours[index];
                      });
                    },
                    children: _hours
                        .map((hour) => Center(
                              child: Text(
                                hour.toString().padLeft(2, '0'),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                // Minute wheel
                SizedBox(
                  width: 50,
                  child: CupertinoPicker(
                    itemExtent: 40,
                    onSelectedItemChanged: (index) {
                      setState(() {
                        _selectedMinute = _minutes[index];
                      });
                    },
                    children: _minutes
                        .map((minute) => Center(
                              child: Text(
                                minute.toString().padLeft(2, '0'),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                // AM/PM wheel
                SizedBox(
                  width: 50,
                  child: CupertinoPicker(
                    itemExtent: 40,
                    onSelectedItemChanged: (index) {
                      setState(() {
                        _isAm = _amPmOptions[index] == 'AM';
                      });
                    },
                    children: _amPmOptions
                        .map((period) => Center(
                              child: Text(
                                period,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),

          // Buttons
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: 16 + MediaQuery.of(context).padding.bottom, // Add bottom safe area
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: Colors.grey.shade200,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'CANCEL',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context, _getSelectedDateTime()),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: const Color(0xFF167489), // Changed to match app theme
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'SUBMIT',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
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
}

// Helper function to show the bottom sheet
Future<DateTime?> showScrollableDateTimePicker({
  required BuildContext context,
  DateTime? initialDateTime,
  DateTime? firstDate,
  DateTime? lastDate,
  String title = 'Select date and time',
  Color primaryColor = const Color(0xFF167489),
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => ScrollableDateTimeBottomSheet(
      initialDateTime: initialDateTime,
      firstDate: firstDate,
      lastDate: lastDate,
      title: title,
      primaryColor: primaryColor,
    ),
  );
}
