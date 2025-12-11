import 'package:flutter/foundation.dart';

@immutable
class AppStrings {
  const AppStrings._();

  // Common
  static const appName = 'ZYE';
  static const headLine = 'Welcome to ZYE';
  static const skip = 'Skip';
  static const continueText = 'Continue';
  static const errorPrefix = 'Error: ';
  static const cancel = 'CANCEL';
  static const submit = 'SUBMIT';
  static const selectDateTime = 'Select date and time';
  static const close = 'Close';
  static const ok = 'OK';

  // Onboarding
  static const onboardingPrice = 'In just Rs. 10';
  static const onboardingSubtitle = 'Your next ride is ready';

  // Language Selection
  static const selectLanguage = 'Select Language';
  static const searchHint = 'Search here';
  static const noLanguagesFound = 'No languages found';
  static const notAvailable = 'Not Available';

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
  static const male = "Male";
  static const female = "Female";
  static const other = "Other";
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

  // Dialogue
  static const rateDriver = 'Rate Driver';
  static const howDriver = 'How is your Driver ?';
  static const plsRateDriver = 'Please rate your driver';
  static const selectIssues = 'Please select one or more issues';
  static const chooseUpTo5Issues = 'Choose up to 5 issues';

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

  // Auto Booking Page
  static const bookYourAuto = 'Book Your Auto';

  // Common In Cab Booking and Auto Booking
  static const plsEnterPickupLocation = 'Please enter your pickup location ↑';
  static const plsEnterDestination = 'Please enter your destination ↑';
  static const whereYouLikeToSetThisAddress = 'Where would you like to set this address?';
  static const pickup = "Pickup";
  static const drop = "Drop";
  static const stop = "Stop";
  static const forWhomYouAreBooking = 'For whom you are booking ?';
  static const enterMobileNumberOfPerson = 'Enter the mobile no. of the person';
  static const whenYouNeedYourRide = 'When do you need your ride?';
  static const selectVehicleType = 'Select Vehicle Type';
  static const otpShareWithDriver = 'OTP Share with Driver';
  static const ridesCompleted = 'Rides Completed';
  static const totalCost = 'Total Cost';
  static const paymentOption = 'Payment Option: Default';
  static const savedLocation = 'Saved Locations';
  static const noSavedLocation = 'No Saved Locations';
  static const frequentlyVisitedPlace = 'Add your frequently visited places to save time';
  static const cancelRide = 'CANCEL RIDE';
  static const retry = 'Retry';
  static const bookRide = 'BOOK RIDE';

  // Bookings Page
  static const loadYourBookings = 'Loading your bookings...';
  static const myBookings = 'My Bookings';
  static const allRides = 'All Rides';
  static const dateAndTime = 'Date & Time';

  // Cab Booking Page
  static const selectDateAndTime = "Select Date & Time";
  static const selectDeparture = 'Select Departure';
  static const bookYourCab = 'Book Your Cab';
  static const selectPackage = 'Select Package';
  static const tripType = 'Trip Type';

  //Driver Arriving Screen
  static const emergencySOS = 'Emergency SOS';
  static const sureToCallEmergency = 'Are you sure you want to call emergency services?';
  static const callEmergency = 'Call Emergency';
  static const emergencyServices = 'Emergency Services';
  static const emergencyContact = 'Emergency Contact:';
  static const emergencyNumberCopiedToClipBoard = 'Emergency number copied to clipboard';
  static const tapNumberToCopyAndCallManually = 'Tap number to copy and call manually';
  static const usePhonesDialerToCallThisNumber = '⚠️ Use your phone\'s dialer to call this number';
  static const callDriver = 'Call Driver';
  static const tapTheNumberToCallYourDriver = 'Tap the number below to call your driver:';
  static const phoneNumberCopiedToClipBoard = 'Phone number copied to clipboard';
  static const tapNumberToCopy = 'Tap number to copy';
  static const youHaveArrivedAtYourDestination = 'You have arrived at\nyour destination';
  static const seeYouOnTheNextTrip = 'See you on the next trip :)';
  static const driverArrivingIn = 'Driver arriving in ';
  static const rides = 'Rides';


  //Trip Status Screen
  static const wrongDriver = 'Wrong Driver';
  static const demandedExtraPayment = 'Demanded Extra Payment';
  static const harshStopAndStart = 'Harsh stop and start';
  static const aggressiveDriving = 'Aggressive Driving';
  static const talkingOnPhone = 'Talking on phone';
  static const call = 'Call';
  static const message = 'Message';
  static const driverArrived = 'Driver Arrived';
  static const driverArriving = 'Driver Arriving';
  static const arrivedDialog = 'Arrived Dialog';
  static const rateDriverAndIssues = 'Rate Driver w/ Issues';


  //DashBoard Screen
  static const home = 'Home';
  static const orders = 'Orders';
  static const feed = 'Feed';
  static const profile = 'Profile';

  //Notification Screen
  static const userNotFound = 'User not found';
  static const failedToLoadUserData = 'Failed to load user data';
  static const loadingNotifications = "Loading notifications...";
  static const notifications = "Notifications";
  static const today = "Today";
  static const todaysSpecialOffers = "Today's Special Offers";
  static const bookFirstRide = "Book your first ride & get 40% discount";
  static const paymentSuccessfull = 'Payment Successfull';
  static const paymentThroughDebitCardSuccessfully = 'Payment through Debit Card is successful';
  static const cabBookedSuccessfully =  'Cab booked Successfully';
  static const yourBookingSuccessfullyAndConfirmed =  'Your booking is successful and confirmed';
  static const yesterday = "Yesterday";
  static const extra20PercentOffOnFirstBooking = 'Extra 25% Off on first booking';
  static const newCategoryServices = 'New Category Services';
  static const newServiceCategoryAdded = 'New Service category added';
  static const creditCardConnected = 'Credit Card Connected';
  static const newPaymentMethodAdded = 'New payment method added';
  static const yourEmailAddressConfirmed = 'Your Email Address Confirmed';
  static const emailIdUpdated = 'Email ID updated';

  //OnBoarding Screens
  static const next = 'Next';

  //Payment Method Screen
  static const paymentFailedPlsTryAgain = "Payment failed, please try again";
  static const selectPaymentMethod = 'Select the payment method you want to use';
  static const processing = 'PROCESSING';
  static const payNow = 'PAY NOW';
  static const paymentMethod = 'Payment Method';

  //Profile Screens
  static const addressNotAvailable = 'Address not available';
  static const somethingWentWrong = 'Something went wrong';
  static const accountInfo = 'Account Info';
  static const profileInfo = 'Profile Info';
  static const savedAddress = 'Saved Address';
  static const myWallet = 'My Wallet';
  static const settings = 'Settings';
  static const helpAndSupport = "Help & Support";
  static const support = "Support";
  static const myAccount = "My Account";
  static const termsAndConditions = "Terms & Conditions";
  static const logout = 'Logout';
  static const sureForLogout = 'Are you sure you want to logout?';

  //Saved Addresses Screen
  static const addressDeletedSuccessfully = 'Address deleted successfully';
  static const errorDeletingAddress = 'Error deleting address:';
  static const savedAddresses = 'Saved Addresses';
  static const welcomeWithLogo = 'Welcome! 🎉';
  static const homeAddressReadyForBooking = 'Your home address is ready for quick booking!';
  static const addNewAddress = 'Add New Address';
  static const noSavedAddresses = 'No Saved Addresses';
  static const frequentlyUsedAddressesForQuickBooking = 'Add your frequently used addresses\nfor quick booking';
  static const quickTap = 'Quick Tip!';
  static const homeAddressAutomaticallySavedWhenRegister = 'Your home address is automatically saved when you register. Check if it appears here!';
  static const address = 'Address';
  static const edit = 'Edit';
  static const delete = 'Delete';
  static const addressSavedSuccessfully = 'Address saved successfully';
  static const errorSavingAddress = 'Error saving address:';
  static const addressName = 'Address Name';
  static const addressNameHint = 'e.g., Home, Office, Gym';
  static const streetAddress = 'Street Address';
  static const enterYourStreetAddress = 'Enter your street address';
  static const city = 'City';
  static const cityHint = 'Enter city';
  static const state = 'State';
  static const stateHint = 'Enter state';
  static const pinCode = 'PIN Code';
  static const pinCodeHint = 'Enter PIN code';
  static const saveAddress = 'Save Address';
  static const addressType = 'Address Type';

  //Travel Screen
  static const user = 'User';
  static const cab = 'Cab';
  static const auto = 'Auto';
  static const loadingTravelOptions = 'Loading your travel options...';
  static const travels = 'Travels';
  static const bookCabFlightsMore = 'Book Cab, Flights, Train, Hotels and more...';
  static const searchHear = "Search here";
  static const specialOffers = 'Special Offers';
  static const allServices = 'All Services';
  static const offerDiscount = '50%';
  static const bookCarAndGetDiscountOnFirstRide = 'Book any car and get upto 50% off on your 1st ride.';
  static const chooseYourDestinationAndTakeRide = 'Choose your destination & take a ride';
  static const chooseYourDestinationAndBook = 'Choose your destination and book';
  static const bestDeals = 'Best Deals';
  static const offers = 'Offers';
  static const rewards = 'Rewards';


  // Bloc State Messages
  static const plsEnterMobileNumber = 'Please enter your mobile number';
  static const plsSelectIndiaCountryCode = 'Please select India (+91) as country code';
  static const valid10DigitIndianNumber = 'Please enter a valid 10-digit Indian mobile number starting with 6, 7, 8, or 9';
  static const otpValidationFailed = 'OTP validation failed';
  static const errorVerifyingOtp = 'Error verifying OTP:';
  static const invalidPhoneNumber = 'Invalid phone number';
  static const failedToResendOtp = "Failed to resend OTP";
  static const errorResendingOtp = "Error resending OTP:";


}
