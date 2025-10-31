import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:otp_autofill/otp_autofill.dart';
import 'package:path/path.dart';
import 'package:zye/core/constants/app_strings.dart';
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
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  String? _errorText;

  late OTPTextEditController _otpAutoFillController;
  final int _otpLength = 6;
  final RegExp _otpRegex = RegExp(r'\d{6}');

  int _secondsLeft = 0;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _startResendCooldown();
    _startListeningForOtp();
  }

  Future<void> _startListeningForOtp() async {
    _otpAutoFillController = OTPTextEditController(
      codeLength: _otpLength,
      otpInteractor: OTPInteractor(), // uses User Consent API
      onCodeReceive: (String code) {
        print('📩 Received OTP: $code');
        _autoFillOtp(code);
      },
    )..startListenUserConsent((code) {
        print('📲 Full message: $code');
        return _otpRegex.stringMatch(code ?? '') ?? '';
      });
  }

  void _autoFillOtp(String code) {
    for (int i = 0; i < code.length && i < _controllers.length; i++) {
      _controllers[i].text = code[i];
    }
    if (code.length == _controllers.length) {
      _focusNodes.last.requestFocus();
    } else if (code.isNotEmpty) {
      // Otherwise move focus to next empty field
      final nextIndex = code.length < _focusNodes.length ? code.length : _focusNodes.length - 1;
      _focusNodes[nextIndex].requestFocus();
    }
  }

  void _startResendCooldown([int seconds = 30]) {
    _resendTimer?.cancel();
    setState(() => _secondsLeft = seconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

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
    _resendTimer?.cancel();
    _otpAutoFillController.stopListen();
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
              context.go(
                '/onboarding/contact-details',
                extra: {
                  'phoneNumber': widget.phoneNumber,
                  'selectedLanguage': widget.selectedLanguage,
                },
              );
              // Navigator.pushReplacement(
              //   context,
              //   MaterialPageRoute(
              //     builder: (_) => ContactDetailsScreen(
              //       phoneNumber: widget.phoneNumber,
              //       selectedLanguage: widget.selectedLanguage,
              //     ),
              //   ),
              // );
            } else {
              context.go('/home');
            }
          } else if (state is AuthFailure) {
            setState(() => _errorText = state.message);
          } else if (state is ResendOtpSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text(AppStrings.otpSentAgain)),
            );
            _startResendCooldown(30);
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
                            AppStrings.enterOtpTitle,
                            style: ResponsiveFonts.secondaryText(
                              context,
                              ResponsiveFonts.headlineLarge(context),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 4.0, bottom: 32),
                          child: Text(
                            AppStrings.verifyNumberText,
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
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 3.0),
                                  height: 55,
                                  // Fixed height for better appearance
                                  child: RawKeyboardListener(
                                    focusNode: FocusNode(),
                                    onKey: (RawKeyEvent event) {
                                      if (event is RawKeyDownEvent) {
                                        if (event.logicalKey ==
                                            LogicalKeyboardKey.backspace) {
                                          if (_controllers[idx].text.isEmpty &&
                                              idx > 0) {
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
                                      style: ResponsiveFonts.titleLarge(context)
                                          .copyWith(
                                        color: Colors.grey[700],
                                      ),
                                      decoration: InputDecoration(
                                        counterText: '',
                                        filled: true,
                                        fillColor: const Color(0xFFF3F2FF),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: BorderSide.none,
                                        ),
                                        contentPadding: EdgeInsets
                                            .zero, // Remove extra padding for perfect centering
                                      ),
                                      onChanged: (val) =>
                                          _onOtpChanged(idx, val),
                                      onTap: () {
                                        // Ensure cursor is at the end when tapping
                                        _controllers[idx].selection =
                                            TextSelection.fromPosition(
                                          TextPosition(
                                              offset: _controllers[idx]
                                                  .text
                                                  .length),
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

                        Padding(
                          padding: const EdgeInsets.only(top: 16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _secondsLeft > 0
                                    ? '${AppStrings.resendCountdown} $_secondsLeft seconds'
                                    : AppStrings.resendPrompt,
                                style: ResponsiveFonts.mutedText(
                                  context,
                                  ResponsiveFonts.bodyMedium(context),
                                ),
                              ),
                              TextButton(
                                onPressed: (isLoading || _secondsLeft > 0)
                                    ? null
                                    : () async {
                                        for (final c in _controllers) {
                                          c.clear();
                                        }
                                        for (final f in _focusNodes) {
                                          f.unfocus();
                                        }
                                        _focusNodes.first.requestFocus();

                                        setState(() {
                                          // Move cursor back to first box
                                          _errorText = null;
                                        });

                                        try {
                                          await _otpAutoFillController
                                              .stopListen();
                                          await _startListeningForOtp();
                                        } catch (e) {
                                          print(
                                              "⚠️ Error restarting OTP listener: $e");
                                        }

                                        context.read<AuthBloc>().add(
                                              ResendOtpRequested(
                                                  phoneNumber:
                                                      widget.phoneNumber,
                                                  selectedLanguage:
                                                      widget.selectedLanguage),
                                            );
                                      },
                                child: const Text(AppStrings.resendOtp),
                              ),
                            ],
                          ),
                        ),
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
                                    onPressed: () {
                                      final code = _otp;
                                      if (code.length < 6 ||
                                          code.contains(RegExp(r'[^0-9]'))) {
                                        setState(() {
                                          _errorText = AppStrings.invalidOtp;
                                        });
                                      } else {
                                        context.read<AuthBloc>().add(
                                              OtpSubmitted(
                                                phoneNumber: widget.phoneNumber,
                                                otp: code,
                                                selectedLanguage:
                                                    widget.selectedLanguage,
                                                isNewUser: widget.isNewUser,
                                              ),
                                            );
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
