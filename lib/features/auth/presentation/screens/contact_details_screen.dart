import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/constants/app_strings.dart';
import '../../../../core/helpers/database_helper.dart';
import '../../../../core/helpers/responsive_fonts.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/continue_button.dart';
import '../../../home/presentation/screens/HomePage.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_endpoints.dart'; // add updateUser here

class ContactDetailsScreen extends StatefulWidget {
  final String? phoneNumber;
  final String? selectedLanguage;

  const ContactDetailsScreen(
      {super.key, this.phoneNumber, this.selectedLanguage});

  @override
  State<ContactDetailsScreen> createState() => _ContactDetailsScreenState();
}

class _ContactDetailsScreenState extends State<ContactDetailsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _emergencyContactNameController =
      TextEditingController();
  final TextEditingController _emergencyContactNumberController =
      TextEditingController();
  final TextEditingController _referralCodeController = TextEditingController();

  String? selectedGender;
  bool acceptTermsAndConditions = false;
  bool acceptUpdatesAndNotifications = false;

  // Error messages for validation
  String? nameError;
  String? phoneError;
  String? emailError;
  String? addressError;
  String? genderError;
  String? emergencyContactNameError;
  String? emergencyContactNumberError;
  String? termsError;

  final List<String> genders = ['Male', 'Female', 'Other'];

  final DatabaseHelper _databaseHelper = DatabaseHelper();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill phone number if passed from previous screen
    if (widget.phoneNumber != null) {
      _phoneController.text = widget.phoneNumber!;
    }

    // Add listeners to all text controllers for real-time validation
    _nameController.addListener(_onFormChanged);
    _phoneController.addListener(_onFormChanged);
    _emailController.addListener(_onFormChanged);
    _addressController.addListener(_onFormChanged);
    _emergencyContactNameController.addListener(_onFormChanged);
    _emergencyContactNumberController.addListener(_onFormChanged);
  }

  @override
  void dispose() {
    _nameController.removeListener(_onFormChanged);
    _phoneController.removeListener(_onFormChanged);
    _emailController.removeListener(_onFormChanged);
    _addressController.removeListener(_onFormChanged);
    _emergencyContactNameController.removeListener(_onFormChanged);
    _emergencyContactNumberController.removeListener(_onFormChanged);
    super.dispose();
  }

  void _onFormChanged() {
    setState(() {
      // Clear errors when user types
      _validateFields(showErrors: false);
    });
  }

  void _validateFields({bool showErrors = true}) {
    if (showErrors) {
      setState(() {
        nameError = _nameController.text.trim().isEmpty
            ? AppStrings.nameRequired
            : null;
        phoneError = _phoneController.text.trim().isEmpty
            ? AppStrings.phoneRequired
            : null;
        emailError = _emailController.text.trim().isEmpty
            ? AppStrings.emailRequired
            : !_isValidEmail(_emailController.text.trim())
                ? AppStrings.validEmail
                : null;
        addressError = _addressController.text.trim().isEmpty
            ? AppStrings.addressRequired
            : null;
        genderError = selectedGender == null ? AppStrings.genderRequired : null;
        emergencyContactNameError =
            _emergencyContactNameController.text.trim().isEmpty
                ? AppStrings.emergencyNameRequired
                : null;
        emergencyContactNumberError =
            _emergencyContactNumberController.text.trim().isEmpty
                ? AppStrings.emergencyNumberRequired
                : null;
        termsError =
            !acceptTermsAndConditions ? AppStrings.termsRequired : null;
      });
    } else {
      // Clear errors when typing
      nameError = null;
      phoneError = null;
      emailError = null;
      addressError = null;
      genderError = null;
      emergencyContactNameError = null;
      emergencyContactNumberError = null;
      termsError = null;
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  bool get _isFormValid {
    return _nameController.text.trim().isNotEmpty &&
        _phoneController.text.trim().isNotEmpty &&
        _emailController.text.trim().isNotEmpty &&
        _isValidEmail(_emailController.text.trim()) &&
        _addressController.text.trim().isNotEmpty &&
        selectedGender != null &&
        _emergencyContactNameController.text.trim().isNotEmpty &&
        _emergencyContactNumberController.text.trim().isNotEmpty &&
        acceptTermsAndConditions;
    // Note: referral code and notifications are optional
  }

  Future<void> _showBottomSheet({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? currentValue,
    required Function(String) onSelected,
    required IconData icon,
  }) async {
    String searchQuery = '';
    List<String> filteredItems = List.from(items);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.6,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Handle bar
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF7373A9).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(icon,
                              color: const Color(0xFF7373A9), size: 24),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${AppStrings.selectTitlePrefix} $title',
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2D2D2D),
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 18,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Search bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: '${AppStrings.searchTitlePrefix} $title',
                          hintStyle: GoogleFonts.inter(
                            color: Colors.grey[500],
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                          prefixIcon: Icon(Icons.search,
                              color: Colors.grey[400], size: 20),
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 15),
                        ),
                        onChanged: (value) {
                          setModalState(() {
                            searchQuery = value.toLowerCase();
                            filteredItems = items
                                .where((item) =>
                                    item.toLowerCase().contains(searchQuery))
                                .toList();
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Items list
                  Expanded(
                    child: filteredItems.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.search_off,
                                  size: 48,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  AppStrings.noResultsFound,
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  AppStrings.tryDifferentKeywords,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: filteredItems.length,
                            itemBuilder: (context, index) {
                              final item = filteredItems[index];
                              final isSelected = item == currentValue;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF7373A9).withOpacity(0.1)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFF7373A9)
                                        : Colors.grey[200]!,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: ListTile(
                                  onTap: () {
                                    onSelected(item);
                                    Navigator.pop(context);
                                  },
                                  leading: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF7373A9)
                                          : Colors.grey[100],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      icon,
                                      size: 16,
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.grey[600],
                                    ),
                                  ),
                                  title: Text(
                                    item,
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: isSelected
                                          ? const Color(0xFF7373A9)
                                          : const Color(0xFF2D2D2D),
                                    ),
                                  ),
                                  trailing: isSelected
                                      ? const Icon(
                                          Icons.check_circle,
                                          color: Color(0xFF7373A9),
                                          size: 20,
                                        )
                                      : null,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // NEW: fire-and-forget background updater for backend user update
  //       This does NOT block the UI; it logs results and will be easy to extend
  //       to queue/persist on failure later.
  Future<void> _sendUpdateToBackend(Map<String, dynamic> userData) async {
    try {
      print(
          '🔁 _sendUpdateToBackend - start, endpoint=${ApiEndpoints.updateUserProfile}');
      // Attempt to get token (if any)
      String? token = await _databaseHelper
          .getAuthToken(); // existing method you already have

      if (token == null || token.isEmpty) {
        debugPrint('⚠️ No auth token found. Skipping update call.');
        return;
      }

      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept-Language': widget.selectedLanguage ?? 'en',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

      // Build payload expected by backend's UserDTO; adjust names if backend expects different ones
      // final payload = <String, dynamic>{
      //   'phoneNumber': userData['phone_number'],  // map your local DB snake_case → camelCase
      //   'name': userData['name'],
      //   'email': userData['email'],
      //   'currentCity': userData['city'],
      //   'currentState': userData['state'],
      //   'currentCountry': userData['country'] ?? 'India',
      //   'roles': [],
      //   'deviceDetails': null,
      // };

      final body = {
        "name": userData["name"] ?? "",
        "phoneNumber": userData["phone_number"] ?? "",
        "email": userData["email"] ?? "",
        "address": userData["address"] ?? "",
      };

      final response = await http.post(
        Uri.parse(ApiEndpoints.updateUserProfile),
        headers: headers,
        body: jsonEncode(body),
      );

      print("Request Body: ${jsonEncode(body)}");
      print("Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final user = responseData['user'];
        if (user != null) {
          // convert epoch timestamp to ISO string
          String createdAt = '';
          if (user['createdOn'] != null) {
            try {
              final millis = user['createdOn'] as int;
              createdAt =
                  DateTime.fromMillisecondsSinceEpoch(millis).toIso8601String();
            } catch (_) {}
          }

          final userMap = {
            'phone_number': user['phoneNumber'] ?? '',
            'name': user['name'] ?? '',
            'email': user['email'] ?? '',
            'address': userData['address'] ?? '',
            'gender': userData['gender'] ?? '',
            'emergency_contact_name': userData['emergency_contact_name'] ?? '',
            'emergency_contact_number':
                userData['emergency_contact_number'] ?? '',
            'referral_code': userData['referral_code'] ?? '',
            'accept_terms': userData['accept_terms'] ?? 0,
            'accept_notifications': userData['accept_notifications'] ?? 0,
            'language': widget.selectedLanguage ?? 'en',
            'created_at': createdAt.isNotEmpty
                ? createdAt
                : DateTime.now().toIso8601String(),
            'is_synced': 1,
          };

          // save to local db
          final exists =
              await _databaseHelper.userExists(userMap['phone_number']);
          if (exists) {
            await _databaseHelper.updateUser(userMap['phone_number'], userMap);
          } else {
            await _databaseHelper.insertUser(userMap);
          }
          debugPrint('✅ User profile updated successfully.');
        }
      } else {
        debugPrint(
            '❌ Failed to update user. Status: ${response.statusCode}, Body: ${response.body}');
      }
    } catch (e, s) {
      print('❌ _sendUpdateToBackend exception: $e\n$s');
      // Optionally: save to pending queue in DB for retry later
    }
  }

  Future<void> _saveUserData() async {
    if (_isLoading) return;

    // Validate all fields and show errors
    _validateFields(showErrors: true);

    // Check if form is valid after validation
    if (!_isFormValid) {
      return; // Don't proceed if form is invalid
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Note: Registration code validation removed as it's optional

      final userData = {
        'name': _nameController.text.trim(),
        'phone_number': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'address': _addressController.text.trim(),
        'gender': selectedGender,
        'emergency_contact_name': _emergencyContactNameController.text.trim(),
        'emergency_contact_number':
            _emergencyContactNumberController.text.trim(),
        'referral_code': _referralCodeController.text.trim(),
        'accept_terms': acceptTermsAndConditions ? 1 : 0,
        'accept_notifications': acceptUpdatesAndNotifications ? 1 : 0,
        'language': widget.selectedLanguage ?? 'English',
        'created_at': DateTime.now().toIso8601String(),
        'is_synced': 0, // NEW: default unsynced flag
      };

      // Always save locally first
      await _databaseHelper.insertUser(userData);

      if (mounted) {
        // Show success message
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
                Expanded(
                  child: Text(
                    AppStrings.accountCreated,
                    style: ResponsiveFonts.titleLarge(context).copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );

        // Navigate to home page

        if (mounted) context.go('/home');

        // Navigator.pushReplacementNamed(context, '/dashboard');

        // Navigator.pushReplacement(
        //   context,
        //   MaterialPageRoute(
        //     builder: (context) => const HomePage(),
        //   ),
        // );
      }

      // 4) NEW: fire-and-forget backend sync (does not block navigation)
      //    We intentionally don't await this to keep UX immediate.
      //    This will appear in device logs (adb logcat / run console) so you can confirm call.
      Future(() => _sendUpdateToBackend(userData));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppStrings.errorPrefix}: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              AppImages.appBackground,
              fit: BoxFit.cover,
            ),
          ),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SimpleAppHeader(
              height: 200,
              showBackButton: true,
            ),
          ),
          Positioned(
            top: 150,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: const Color.fromARGB(0, 255, 255, 255).withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(40),
                  topLeft: Radius.circular(40),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 40, 20, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4.0, bottom: 4),
                      child: Text(
                        AppStrings.createAccount,
                        style: GoogleFonts.inter(
                            fontSize: 20,
                            color: const Color(0xFF727292),
                            fontWeight: FontWeight.w400,
                            letterSpacing: -0.72),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 4.0, bottom: 16),
                      child: Text(
                        AppStrings.enterDetails,
                        style: GoogleFonts.inter(
                            fontSize: 14,
                            color: const Color(0xFFA3A3C3),
                            fontWeight: FontWeight.w300,
                            letterSpacing: -0.64),
                      ),
                    ),
                    _inputRow(
                      iconPath: AppImages.user,
                      controller: _nameController,
                      hint: AppStrings.nameHint,
                    ),
                    _buildErrorText(nameError),
                    const SizedBox(height: 8),
                    _inputRow(
                      iconPath: AppImages.test,
                      controller: _phoneController,
                      hint: AppStrings.phoneHint,
                      keyboardType: TextInputType.phone,
                    ),
                    _buildErrorText(phoneError),
                    const SizedBox(height: 8),
                    _inputRow(
                      iconPath: AppImages.email,
                      controller: _emailController,
                      hint: AppStrings.emailHint,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    _buildErrorText(emailError),
                    const SizedBox(height: 8),
                    _inputRow(
                      iconPath: AppImages.placeholder,
                      controller: _addressController,
                      hint: AppStrings.addressHint,
                    ),
                    _buildErrorText(addressError),
                    const SizedBox(height: 8),
                    _dropdownInput(
                      iconPath: AppImages.user,
                      value: selectedGender,
                      hint: AppStrings.genderHint,
                      items: genders,
                      bottomSheetIcon: Icons.person,
                      onChanged: (val) {
                        setState(() {
                          selectedGender = val;
                          genderError = null; // Clear error when selected
                        });
                      },
                    ),
                    _buildErrorText(genderError),
                    const SizedBox(height: 8),
                    _inputRow(
                      iconPath: AppImages.user,
                      controller: _emergencyContactNameController,
                      hint: AppStrings.emergencyNameHint,
                    ),
                    _buildErrorText(emergencyContactNameError),
                    const SizedBox(height: 8),
                    _inputRow(
                      iconPath: AppImages.test,
                      controller: _emergencyContactNumberController,
                      hint: AppStrings.emergencyNumberHint,
                      keyboardType: TextInputType.phone,
                    ),
                    _buildErrorText(emergencyContactNumberError),
                    const SizedBox(height: 8),
                    _inputRow1(
                      iconPath: AppImages.test,
                      controller: _referralCodeController,
                      hint: AppStrings.referralCodeHint,
                    ),
                    const SizedBox(height: 16),
                    // Terms and Conditions Checkbox
                    _buildCheckbox(
                      value: acceptTermsAndConditions,
                      text: AppStrings.termsText,
                      onChanged: (val) {
                        setState(() {
                          acceptTermsAndConditions = val ?? false;
                          termsError = null; // Clear error when accepted
                        });
                      },
                    ),
                    _buildErrorText(termsError),
                    const SizedBox(height: 8),
                    // Updates and Notifications Checkbox
                    _buildCheckbox(
                      value: acceptUpdatesAndNotifications,
                      text: AppStrings.updatesText,
                      onChanged: (val) {
                        setState(() {
                          acceptUpdatesAndNotifications = val ?? false;
                        });
                      },
                    ),
                    const SizedBox(height: 40),
                    Center(
                      child: _isLoading
                          ? const CircularProgressIndicator()
                          : ContinueButton(
                              text: AppStrings.continueText,
                              height: 67,
                              enabled: true,
                              // Always enabled so user can click to see validation
                              onPressed: _saveUserData, // Always allow click
                            ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _inputRow(
      {String? iconPath,
      required TextEditingController controller,
      required String hint,
      TextInputType keyboardType = TextInputType.text,
      Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          if (iconPath != null)
            Image.asset(iconPath, width: 26, height: 26)
          else
            const SizedBox(width: 26, height: 26),
          const SizedBox(width: 8), // Add proper spacing between icon and text
          Expanded(
            child: Stack(
              children: [
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: CustomPaint(
                    painter: DashedLinePainter(
                      color: Colors.grey[300]!,
                    ),
                    size: const Size(double.infinity, 2),
                  ),
                ),
                TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  style: ResponsiveFonts.bodyLarge(context).copyWith(
                    color: const Color(0xFF7373A9),
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: ResponsiveFonts.bodyLarge(context).copyWith(
                      color: const Color(0xFF000000),
                      fontWeight: FontWeight.w300,
                      height: 1.3,
                      letterSpacing: -0.64,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                  ),
                  maxLines: 1,
                  textAlignVertical: TextAlignVertical.center,
                ),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _inputRow1(
      {String? iconPath,
      required TextEditingController controller,
      required String hint,
      TextInputType keyboardType = TextInputType.text,
      Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          if (iconPath != null)
            Image.asset(iconPath, width: 26, height: 26)
          else
            const SizedBox(width: 26, height: 26),
          const SizedBox(width: 8), // Add proper spacing between icon and text
          Expanded(
            child: Stack(
              children: [
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: CustomPaint(
                    painter: DashedLinePainter(
                      color: Colors.grey[300]!,
                    ),
                    size: const Size(double.infinity, 2),
                  ),
                ),
                TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  style: ResponsiveFonts.bodyLarge(context).copyWith(
                    color: const Color(0xFF7373A9),
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: ResponsiveFonts.bodyLarge(context).copyWith(
                      color: const Color(0xFF000000),
                      fontWeight: FontWeight.w300,
                      height: 1.3,
                      letterSpacing: -0.64,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                  ),
                  maxLines: 1,
                  textAlignVertical: TextAlignVertical.center,
                ),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _buildErrorText(String? error) {
    if (error == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: 34, top: 4),
      // 26 (icon) + 8 (spacing) = 34
      child: Text(
        error,
        style: GoogleFonts.inter(
          fontSize: 12,
          color: Colors.red,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildCheckbox({
    required bool value,
    required String text,
    required ValueChanged<bool?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          const SizedBox(width: 26), // To align with other fields
          Expanded(
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: value,
                    onChanged: onChanged,
                    activeColor: const Color(0xFF7373A9),
                    checkColor: Colors.white,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => onChanged(!value),
                    child: Text(
                      text,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF000000),
                        fontWeight: FontWeight.w400,
                        height: 1.3,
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

  Widget _dropdownInput(
      {String? iconPath,
      String? value,
      required String hint,
      required List<String> items,
      required ValueChanged<String?> onChanged,
      IconData? bottomSheetIcon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          if (iconPath != null)
            Image.asset(iconPath, width: 26, height: 26)
          else
            const SizedBox(width: 26, height: 26),
          const SizedBox(width: 8), // Add proper spacing between icon and text
          Expanded(
            child: GestureDetector(
              onTap: () {
                _showBottomSheet(
                  context: context,
                  title: hint,
                  items: items,
                  currentValue: value,
                  onSelected: (selectedValue) {
                    onChanged(selectedValue);
                  },
                  icon: bottomSheetIcon ?? Icons.location_on,
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                child: Stack(
                  children: [
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: CustomPaint(
                        painter: DashedLinePainter(
                          color: Colors.grey[300]!,
                        ),
                        size: const Size(double.infinity, 2),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            value ?? hint,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              color: value != null
                                  ? const Color(0xFF7373A9)
                                  : const Color(0xFF000000),
                              fontWeight: value != null
                                  ? FontWeight.w700
                                  : FontWeight.w300,
                              height: 1.3,
                              letterSpacing: value != null ? 0 : -0.64,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          color: Color(0xFF7373A9),
                          size: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DashedLinePainter extends CustomPainter {
  final Color color;

  DashedLinePainter({this.color = const Color(0xFFE0E0E0)});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    const dashWidth = 6.0;
    const dashSpace = 4.0;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(startX + dashWidth, size.height / 2),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
