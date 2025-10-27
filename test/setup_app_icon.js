#!/usr/bin/env node
/**
 * Simple App Icon Setup
 * Uses existing PNG file as app icon for all platforms
 */

const fs = require('fs');
const path = require('path');

// Source PNG file
const sourceIcon = path.join(__dirname, 'assets', 'images', 'logo', 'blackIcon.jpg');

function copyFile(source, destination) {
  try {
    // Create directory if it doesn't exist
    const dir = path.dirname(destination);
    if (!fs.existsSync(dir)) {
      fs.mkdirSync(dir, { recursive: true });
    }
    
    // Copy the file
    fs.copyFileSync(source, destination);
    console.log(`✓ Copied: ${destination}`);
    return true;
  } catch (error) {
    console.log(`✗ Failed to copy: ${destination}`);
    console.log(`  Error: ${error.message}`);
    return false;
  }
}

function setupAndroidIcons() {
  console.log('\n📱 Setting up Android icons...');
  
  const androidIconSizes = {
    'mipmap-mdpi': 'ic_launcher.png',
    'mipmap-hdpi': 'ic_launcher.png', 
    'mipmap-xhdpi': 'ic_launcher.png',
    'mipmap-xxhdpi': 'ic_launcher.png',
    'mipmap-xxxhdpi': 'ic_launcher.png'
  };
  
  let successCount = 0;
  for (const [folder, filename] of Object.entries(androidIconSizes)) {
    const destPath = path.join(__dirname, 'android', 'app', 'src', 'main', 'res', folder, filename);
    if (copyFile(sourceIcon, destPath)) {
      successCount++;
    }
  }
  
  console.log(`📊 Android: ${successCount}/${Object.keys(androidIconSizes).length} icons set up`);
  return successCount === Object.keys(androidIconSizes).length;
}

function setupIosIcons() {
  console.log('\n🍎 Setting up iOS icons...');
  
  const iosIconFiles = [
    'Icon-App-20x20@1x.png',
    'Icon-App-20x20@2x.png', 
    'Icon-App-20x20@3x.png',
    'Icon-App-29x29@1x.png',
    'Icon-App-29x29@2x.png',
    'Icon-App-29x29@3x.png',
    'Icon-App-40x40@1x.png',
    'Icon-App-40x40@2x.png',
    'Icon-App-40x40@3x.png',
    'Icon-App-60x60@2x.png',
    'Icon-App-60x60@3x.png',
    'Icon-App-76x76@1x.png',
    'Icon-App-76x76@2x.png',
    'Icon-App-83.5x83.5@2x.png',
    'Icon-App-1024x1024@1x.png'
  ];
  
  let successCount = 0;
  for (const filename of iosIconFiles) {
    const destPath = path.join(__dirname, 'ios', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset', filename);
    if (copyFile(sourceIcon, destPath)) {
      successCount++;
    }
  }
  
  console.log(`📊 iOS: ${successCount}/${iosIconFiles.length} icons set up`);
  return successCount === iosIconFiles.length;
}

function setupWebIcons() {
  console.log('\n🌐 Setting up Web icons...');
  
  const webIconFiles = [
    'favicon.png',
    'Icon-192.png',
    'Icon-512.png',
    'Icon-maskable-192.png',
    'Icon-maskable-512.png'
  ];
  
  let successCount = 0;
  for (const filename of webIconFiles) {
    const destPath = path.join(__dirname, 'web', filename);
    if (copyFile(sourceIcon, destPath)) {
      successCount++;
    }
  }
  
  console.log(`📊 Web: ${successCount}/${webIconFiles.length} icons set up`);
  return successCount === webIconFiles.length;
}

function main() {
  console.log('🎨 Simple App Icon Setup');
  console.log('=' .repeat(40));
  
  // Check if source file exists
  if (!fs.existsSync(sourceIcon)) {
    console.log(`❌ Source icon not found: ${sourceIcon}`);
    console.log('Please make sure the PNG file exists in assets/images/logo/');
    process.exit(1);
  }
  
  console.log(`✓ Using source icon: ${sourceIcon}`);
  
  // Setup icons for all platforms
  const results = {
    android: setupAndroidIcons(),
    ios: setupIosIcons(),
    web: setupWebIcons()
  };
  
  console.log('\n🎉 App icon setup completed!');
  
  const allSuccess = Object.values(results).every(result => result);
  if (allSuccess) {
    console.log('\n✅ All icons set up successfully!');
  } else {
    console.log('\n⚠️  Some icons failed to set up. Check the output above.');
  }
  
  console.log('\nNext steps:');
  console.log('1. Clean and rebuild your Flutter project:');
  console.log('   flutter clean && flutter pub get');
  console.log('2. For Android: The icons will be automatically used');
  console.log('3. For iOS: Open ios/Runner.xcworkspace in Xcode and build');
  console.log('4. For web: The icons will be automatically used');
  console.log('\nNote: You may want to resize the icons to proper dimensions later');
}

if (require.main === module) {
  main();
}

module.exports = { setupAndroidIcons, setupIosIcons, setupWebIcons }; 