# ZYE Onboarding Screen - Asset Integration Guide

## 📋 Required Assets

To complete the exact design implementation, please add the following assets to your project:

### 1. ZYE Logo (SVG)
**File:** `assets/svg/zye_logo.svg`
- Place your ZYE logo SVG file in the `assets/svg/` directory
- The logo will automatically be used in both the top and bottom sections
- If SVG is not provided, the app will use a custom fallback design

### 2. Car Illustration (PNG)
**File:** `assets/images/car_illustration.png`
- Place your car illustration PNG file in the `assets/images/` directory
- Recommended size: 140x80 pixels (or higher resolution with same aspect ratio)
- The car should include the pink color scheme as shown in the design
- If PNG is not provided, the app will use a custom fallback design

## 🎨 Design Features Implemented

### ✅ Exact Color Matching
- **Primary Teal:** `#0993AC`
- **Dark Teal:** `#165E80`
- **Light Blue Sky:** `#87CEEB`
- **Orange Gradient:** `#FFB347` to `#FF8C42`

### ✅ Patterns & Elements
- **Cloud patterns** scattered across the sky background
- **Curved orange background** with custom clipper
- **Ring patterns** near the car area (concentric circles)
- **Building silhouettes** with window lights
- **Chat bubble** near the person
- **Location pin** marker
- **Page indicators** (3 dots with first one active)

### ✅ Typography
- **Font Family:** Inter (via Google Fonts)
- **Main Text:** "in just Rs. 10" (48px, bold)
- **Subtitle:** "Your next ride is ready" (20px, regular)

### ✅ Layout Structure
- **Top Section (60%):** Sky gradient with illustrations
- **Bottom Section (40%):** Dark teal with curved top corners
- **Responsive design** that adapts to different screen sizes

### ✅ Interactive Elements
- **SVG logo integration** with automatic fallback
- **PNG car integration** with automatic fallback
- **Custom geometric patterns** for visual appeal

## 🚀 How to Add Your Assets

1. **Add ZYE Logo:**
   ```
   assets/
   └── svg/
       └── zye_logo.svg  ← Place your logo here
   ```

2. **Add Car Illustration:**
   ```
   assets/
   └── images/
       └── car_illustration.png  ← Place your car image here
   ```

3. **Run the app:**
   ```bash
   flutter pub get
   flutter run
   ```

## 🔧 Customization Options

The onboarding screen is built as a modular component with easy customization:

- **Colors:** Update the color constants at the top of each method
- **Sizes:** Adjust dimensions in the respective build methods
- **Positions:** Modify the `Positioned` widgets' coordinates
- **Patterns:** Add or remove decorative elements in `_buildDecorativePatterns()`

## 📱 Asset Requirements

### ZYE Logo SVG
- **Format:** SVG (Scalable Vector Graphics)
- **Colors:** Should work with color filters for the bottom section
- **Size:** Optimized for 40x40px and 48x48px display sizes

### Car Illustration PNG
- **Format:** PNG with transparency
- **Resolution:** 140x80px minimum (higher res acceptable)
- **Style:** Pink car matching the design aesthetic
- **Background:** Transparent

Once you add these assets, the onboarding screen will automatically use them and display the exact design from your reference image!
