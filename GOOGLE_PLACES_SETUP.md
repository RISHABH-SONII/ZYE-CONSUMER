# Google Maps and Places API Setup

## Overview
This project now uses real Google Places API for location autocomplete suggestions instead of mock data. The default location has been changed from Kolkata to Bangalore.

## Setup Instructions

### 1. Get Google API Keys
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the following APIs:
   - **Maps SDK for Android** (for Google Maps)
   - **Places API** (for autocomplete suggestions)
   - **Geocoding API** (for address to coordinates conversion)

### 2. Create API Key
1. In Google Cloud Console, go to "Credentials"
2. Click "Create Credentials" → "API Key"
3. Copy the generated API key

### 3. Configure API Key in Project

#### For Android (GoogleMap widget):
Update `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data android:name="com.google.android.geo.API_KEY"
           android:value="YOUR_ACTUAL_API_KEY_HERE"/>
```

#### For Places API (autocomplete):
Update `lib/config/api_config.dart`:
```dart
static const String googlePlacesApiKey = 'YOUR_ACTUAL_API_KEY_HERE';
```

### 4. Secure Your API Key (Important!)
1. In Google Cloud Console, go to your API key settings
2. Add restrictions:
   - **Application restrictions**: Android apps
   - **Package name**: `com.example.zye` (or your actual package name)
   - **SHA-1 certificate fingerprint**: Your app's signing certificate

### 5. API Usage and Billing
- Google Places API has usage limits and may require billing
- Monitor your usage in Google Cloud Console
- Consider implementing caching to reduce API calls

## Features Implemented

### ✅ Real Google Places Autocomplete
- Fetches live location suggestions from Google Places API
- Filters results within 50km radius of current location
- Restricts to India (`components=country:in`)
- Shows up to 5 suggestions per query

### ✅ Bangalore as Default Location
- Changed default coordinates to Bangalore (12.9716, 77.5946)
- Map centers on Bangalore when location permission is not granted

### ✅ Location-Aware Suggestions
- API calls include current location for better local results
- Suggestions are relevant to the user's area

## Error Handling
- If API key is not set, autocomplete returns empty suggestions
- Network errors are handled gracefully
- Console logs API errors for debugging

## Testing
1. Set your API key in the config files
2. Run the app
3. Try typing in the location fields
4. Verify real place suggestions appear
5. Check Google Cloud Console for API usage

## Cost Optimization Tips
1. Implement debounced search (wait for user to stop typing)
2. Cache frequently used locations
3. Set appropriate radius limits
4. Consider using session tokens for billing optimization

## Next Steps
- Add session tokens for better billing management
- Implement place details API for more location info
- Add error UI for network failures
- Consider offline fallback suggestions
