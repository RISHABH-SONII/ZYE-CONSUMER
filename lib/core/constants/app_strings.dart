import 'package:flutter/foundation.dart';

@immutable
class AppStrings {
  const AppStrings._();

  // Common
  static const appName = 'ZYE';
  static const skip = 'Skip';
  static const continueText = 'Continue';
  static const errorPrefix = 'Error: ';

  // Onboarding
  static const onboardingPrice = 'in just Rs. 10';
  static const onboardingSubtitle = 'Your next ride is ready';

  // Language Selection
  static const selectLanguage = 'Select Language';
  static const searchHint = 'Search here';
  static const noLanguagesFound = 'No languages found';

  // Contact Number Screen
  static const enterValidMobile = 'Enter Valid Mobile Number';
  static const mobileNumberHint = 'Mobile Number';

  // OTP Screen
  static const enterOtpTitle = 'Enter 6 Digit Code';
  static const verifyNumberText = 'Verify the mobile number you entered';
  static const resendOtp = 'Resend OTP';
  static const resendCountdown = 'You can resend in';
  static const resendPrompt = "Didn't get the code?";
  static const otpSentAgain = 'OTP sent again';
  static const invalidOtp = 'Enter a valid 6 digit code';

  // Contact Details Screen
  static const createAccount = 'Create your Account';
  static const enterDetails = 'Enter your details so that we can communicate !';

  static const nameHint = 'Name';
  static const phoneHint = 'Mobile Number';
  static const emailHint = 'E-mail id';
  static const addressHint = 'Permanent address';
  static const genderHint = 'Gender';
  static const emergencyNameHint = 'Emergency contact person';
  static const emergencyNumberHint = 'Emergency contact number';
  static const referralCodeHint = 'Referral code (Optional)';

  static const termsText = 'I accept the terms and conditions';
  static const updatesText = 'I want to receive updates and notifications';

  // Validation errors
  static const nameRequired = 'Name is required';
  static const phoneRequired = 'Mobile number is required';
  static const emailRequired = 'Email is required';
  static const validEmail = 'Please enter a valid email';
  static const addressRequired = 'Permanent address is required';
  static const genderRequired = 'Please select gender';
  static const emergencyNameRequired = 'Emergency contact person is required';
  static const emergencyNumberRequired = 'Emergency contact number is required';
  static const termsRequired = 'Please accept terms and conditions';

  // Bottom Sheet
  static const selectTitlePrefix = 'Select';
  static const searchTitlePrefix = 'Search';
  static const noResultsFound = 'No results found';
  static const tryDifferentKeywords = 'Try searching with different keywords';

  // Snackbar
  static const accountCreated = 'Account created successfully!';

  // Home Page
  static const homeTravelTitle = 'Travel';
  static const homeTravelSubtitle = 'Book Cab, Flights, Train, Hotels';
  static const homeFoodTitle = 'Food';
  static const homeFoodSubtitle = 'Order from your favorite restaurant';
  static const homeEntertainmentTitle = 'Entertainment';
  static const homeEntertainmentSubtitle = 'Book Movie tickets and more.';
  static const comingSoon = 'Coming Soon';
  static const reviewsSuffix = 'reviews';
  static const ratingPrefix = 'Rating';

  // Profile Page
  static const myAccount = "My Account";
}
