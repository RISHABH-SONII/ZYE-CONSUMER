import 'package:flutter/material.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/constants/app_strings.dart';
import '../helpers/responsive_fonts.dart';

class RateDriverDialog extends StatefulWidget {
  const RateDriverDialog({super.key});

  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) => const RateDriverDialog(),
    );
  }

  @override
  State<RateDriverDialog> createState() => _RateDriverDialogState();
}

class _RateDriverDialogState extends State<RateDriverDialog> {
  int _rating = 5;
  final List<String> _issues = [
    'Wrong Driver',
    'Demanded Extra Payment',
    'Harsh stop and start',
    'Aggressive Driving',
    'Talking on phone',
  ];
  final Set<String> _selectedIssues = {};

  @override
  Widget build(BuildContext context) {
    final bool showIssues = _rating <= 3;
    return SafeArea(
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: 0,
              right: 0,
              top: 0,
              bottom: 100, // enough space for the button box
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.rateDriver,
                    style: ResponsiveFonts.primaryText(
                      context,
                      ResponsiveFonts.headlineLarge(context),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFE0E0E0),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            AppImages.cabDriver,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sushant Singh',
                                style: ResponsiveFonts.primaryText(
                                  context,
                                  ResponsiveFonts.titleLarge(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'WB18P5834',
                                style: ResponsiveFonts.primaryText(
                                  context,
                                  ResponsiveFonts.titleLarge(context),
                                ).copyWith(letterSpacing: 1.2),
                              ),
                              const SizedBox(height: 2),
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
                        const SizedBox(width: 8),
                        Row(
                          children: [
                            Icon(Icons.star, color: Colors.amber, size: 24),
                            SizedBox(width: 4),
                            Text(
                              '4.8',
                              style: ResponsiveFonts.primaryText(
                                context,
                                ResponsiveFonts.headlineMedium(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Divider below driver info
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      color: Color(0xFFE0E0E0),
                    ),
                  ),
                  Text(
                    AppStrings.howDriver,
                    style: ResponsiveFonts.headlineLarge(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.plsRateDriver,
                    style: ResponsiveFonts.bodyLarge(context).copyWith(
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          Icons.star,
                          color:
                          index < _rating ? Colors.amber : Colors.grey[300],
                          size: 36,
                        ),
                        onPressed: () {
                          setState(() {
                            _rating = index + 1;
                            if (_rating > 3) _selectedIssues.clear();
                          });
                        },
                      );
                    }),
                  ),
                  if (showIssues) ...[
                    const SizedBox(height: 16),
                    Text(
                      AppStrings.selectIssues,
                      style: ResponsiveFonts.titleLarge(context).copyWith(
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppStrings.chooseUpTo5Issues,
                      style: ResponsiveFonts.bodyLarge(context).copyWith(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: _issues.map((issue) {
                          final selected = _selectedIssues.contains(issue);
                          return ChoiceChip(
                            label: Text(issue),
                            selected: selected,
                            selectedColor: Colors.purple[50],
                            backgroundColor: Colors.white,
                            labelStyle:
                            ResponsiveFonts.titleMedium(context).copyWith(
                              color: selected
                                  ? const Color(0xFF167489)
                                  : Colors.black87,
                              fontWeight: FontWeight.w500,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                              side: BorderSide(
                                color: selected
                                    ? const Color(0xFFB2A9D2)
                                    : Colors.grey[300]!,
                              ),
                            ),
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
                    ),
                  ],
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: -5,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white,
                    Color(0xFFF6F7FB),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.13),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.purple[100]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(32),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        AppStrings.cancel,
                        style: ResponsiveFonts.titleLarge(context).copyWith(
                          color: const Color(0xFFB2A9D2),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB2A9D2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(32),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        AppStrings.submit,
                        style: ResponsiveFonts.titleLarge(context).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
