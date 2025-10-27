import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/helpers/responsive_fonts.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/continue_button.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_events.dart';
import '../bloc/auth_state.dart';
import 'contact_details_screen.dart';
import '../../../home/presentation/screens/HomePage.dart';


class OtpScreen extends StatefulWidget {
  final String phoneNumber;
  final String? selectedLanguage;
  final bool isNewUser;

  const OtpScreen({
    super.key,
    required this.phoneNumber,
    this.selectedLanguage,
    required this.isNewUser,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  String? _errorText;


  Widget _buildErrorMessage() {
    if (_errorText == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE57373),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: Color(0xFFD32F2F),
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorText!,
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

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }


  void _onOtpChanged(int index, String value) {
    setState(() {
      _errorText = null;
    });
    if (value.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }
  }

  String get _otp => _controllers.map((c) => c.text).join();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is OtpVerificationSuccess) {
            if (state.isNewUser) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ContactDetailsScreen(
                    phoneNumber: widget.phoneNumber,
                    selectedLanguage: widget.selectedLanguage,
                  ),
                ),
              );
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HomePage()),
              );
            }
          } else if (state is AuthFailure) {
            setState(() => _errorText = state.message);
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          return AppBackground(
            child: Stack(
              children: [
                // Header
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SimpleAppHeader(
                    height: 200,
                    showBackButton: true,
                  ),
                ),
                // White content container
                Positioned(
                  top: 180,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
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
                          padding: const EdgeInsets.only(left: 4.0, bottom: 4),
                          child: Text(
                            'Enter  6 Digit Code',
                            style: ResponsiveFonts.secondaryText(
                              context,
                              ResponsiveFonts.headlineLarge(context),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 4.0, bottom: 32),
                          child: Text(
                            'Verify the mobile number you entered',
                            style: ResponsiveFonts.mutedText(
                              context,
                              ResponsiveFonts.bodyLarge(context),
                            ),
                          ),
                        ),
                        // OTP input boxes
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Row(
                            children: List.generate(6, (idx) {
                              return Expanded(
                                child: Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 3.0),
                                  height: 55, // Fixed height for better appearance
                                  child: RawKeyboardListener(
                                    focusNode: FocusNode(),
                                    onKey: (RawKeyEvent event) {
                                      if (event is RawKeyDownEvent) {
                                        if (event.logicalKey == LogicalKeyboardKey.backspace) {
                                          if (_controllers[idx].text.isEmpty && idx > 0) {
                                            // If current field is empty and backspace is pressed,
                                            // move to previous field and clear it
                                            _focusNodes[idx - 1].requestFocus();
                                            _controllers[idx - 1].clear();
                                          }
                                        }
                                      }
                                    },
                                    child: TextField(
                                      controller: _controllers[idx],
                                      focusNode: _focusNodes[idx],
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      maxLength: 1,
                                      style: ResponsiveFonts.titleLarge(context).copyWith(
                                        color: Colors.grey[700],
                                      ),
                                      decoration: InputDecoration(
                                        counterText: '',
                                        filled: true,
                                        fillColor: const Color(0xFFF3F2FF),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide.none,
                                        ),
                                        contentPadding: EdgeInsets
                                            .zero, // Remove extra padding for perfect centering
                                      ),
                                      onChanged: (val) => _onOtpChanged(idx, val),
                                      onTap: () {
                                        // Ensure cursor is at the end when tapping
                                        _controllers[idx].selection = TextSelection.fromPosition(
                                          TextPosition(offset: _controllers[idx].text.length),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        // Error message below OTP boxes
                        _buildErrorMessage(),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 40.0),
                          child: Center(
                            child: isLoading
                                ? const CircularProgressIndicator()
                                : ContinueButton(
                                    text: 'Continue',
                                    height: 60,
                                    enabled: !isLoading,
                                    onPressed: () {
                                      if (_otp.length < 6 || _otp.contains(RegExp(r'[^0-9]'))) {
                                        setState(() {
                                          _errorText = 'Enter a valid 6 digit code';
                                        });
                                      } else {
                                        context.read<AuthBloc>().add(OtpSubmitted(
                                          phoneNumber: widget.phoneNumber,
                                          otp: _otp,
                                          selectedLanguage:
                                          widget.selectedLanguage,
                                          isNewUser: widget.isNewUser,
                                        ));
                                      }
                                    },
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
}
