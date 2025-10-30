import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/constants/app_strings.dart';
import '../../../../core/widgets/app_header.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/widgets/continue_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_events.dart';
import '../bloc/auth_state.dart';
import 'Otpscreen.dart';

class ContactNumberScreen extends StatefulWidget {
  final String? selectedLanguage;

  const ContactNumberScreen({super.key, this.selectedLanguage});

  @override
  State<ContactNumberScreen> createState() => _ContactNumberScreenState();
}

class _ContactNumberScreenState extends State<ContactNumberScreen> {
  final TextEditingController _controller = TextEditingController();
  String _countryCode = '+91';

  void _submitPhoneNumber(BuildContext context) {
    context.read<AuthBloc>().add(
          PhoneNumberSubmitted(
            phoneNumber: _controller.text,
            countryCode: _countryCode,
            selectedLanguage: widget.selectedLanguage,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    const inputHeight = 64.0;

    if (widget.selectedLanguage != null) {
      print('Contact Screen - Selected Language: ${widget.selectedLanguage}');
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            context.push(
              '/onboarding/otp',
              extra: {
                'phoneNumber': state.phoneNumber,
                'selectedLanguage': widget.selectedLanguage,
                'isNewUser': state.isNewUser,
              },
            );
            // Navigator.push(
            //   context,
            //   MaterialPageRoute(
            //     builder: (_) => OtpScreen(
            //       phoneNumber: state.phoneNumber,
            //       selectedLanguage: widget.selectedLanguage,
            //       isNewUser: state.isNewUser,
            //     ),
            //   ),
            // );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          var errorText = state is AuthFailure ? state.message : null;
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage(AppImages.appBackground),
                fit: BoxFit.cover,
              ),
            ),
            child: Stack(
              children: [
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
                  top: 180,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(0, 255, 255, 255)
                          .withOpacity(0.4),
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(40),
                        topLeft: Radius.circular(40),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 40, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 4.0, bottom: 24),
                          child: Text(
                            AppStrings.enterValidMobile,
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              letterSpacing: -1,
                              color: const Color(0xFF727292),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Container(
                          height: inputHeight,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F2FF),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.08),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                height: inputHeight,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF10455F),
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(18),
                                    bottomLeft: Radius.circular(18),
                                  ),
                                ),
                                child: CountryCodePicker(
                                  onChanged: (code) {
                                    setState(() {
                                      _countryCode = code.dialCode ?? '+91';
                                    });
                                  },
                                  initialSelection: 'IN',
                                  favorite: const ['+91', 'IN'],
                                  showCountryOnly: false,
                                  showOnlyCountryWhenClosed: false,
                                  alignLeft: false,
                                  textStyle: GoogleFonts.inter(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w300,
                                      fontSize: 16,
                                      letterSpacing: -0.72),
                                  dialogTextStyle:
                                      GoogleFonts.inter(color: Colors.black),
                                  flagWidth: 25,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 0),
                                ),
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _controller,
                                  keyboardType: TextInputType.phone,
                                  style: GoogleFonts.inter(
                                      fontSize: 18, color: Colors.black),
                                  textAlign: TextAlign.center,
                                  onChanged: (value) {
                                    if (errorText != null) {
                                      setState(() {
                                        errorText = null;
                                      });
                                    }
                                  },
                                  decoration: InputDecoration(
                                    hintText: AppStrings.mobileNumberHint,
                                    hintStyle: GoogleFonts.inter(
                                        color: const Color(0xFF9E9E9E)),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 0),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _buildErrorMessage(errorText),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 40.0),
                          child: Center(
                            child: isLoading
                                ? const CircularProgressIndicator()
                                : ContinueButton(
                                    text: AppStrings.continueText,
                                    height: 60,
                                    enabled: !isLoading,
                                    onPressed: () =>
                                        _submitPhoneNumber(context),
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
        },
      ),
    );
  }

  Widget _buildErrorMessage(String? message) {
    if (message == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE57373), width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFD32F2F), size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.inter(
                color: const Color(0xFFD32F2F),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
