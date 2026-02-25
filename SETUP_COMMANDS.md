# 🚀 Setup Commands

## Quick Setup Guide

### 1. Install Dependencies

```bash
# Clean previous builds
flutter clean

# Get all packages
flutter pub get

# Verify installation
flutter doctor -v
```

---

### 2. Firebase Setup

#### Enable Services in Firebase Console:

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **Study Space**

#### Enable Cloud Messaging:
```
Firebase Console → Build → Cloud Messaging → Enable
```

#### Enable Analytics:
```
Firebase Console → Build → Analytics → Enable
(Usually auto-enabled)
```

#### Enable Crashlytics:
```
Firebase Console → Build → Crashlytics → Enable
```

#### Enable Performance Monitoring:
```
Firebase Console → Build → Performance → Enable
```

---

### 3. Android Configuration

#### Update build.gradle (if needed):

```bash
# Check Android build.gradle
cat android/app/build.gradle
```

Make sure you have:
```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}

dependencies {
    // Firebase
    implementation platform('com.google.firebase:firebase-bom:32.7.0')
    implementation 'com.google.firebase:firebase-analytics'
    implementation 'com.google.firebase:firebase-crashlytics'
    implementation 'com.google.firebase:firebase-messaging'
}
```

---

### 4. Test Installation

```bash
# Run the app
flutter run

# Check for errors
flutter analyze

# Run tests
flutter test
```

---

### 5. Build APK

```bash
# Debug build
flutter build apk --debug

# Release build
flutter build apk --release

# App bundle for Play Store
flutter build appbundle --release
```

---

### 6. Test Notifications

#### Test FCM Token:
```bash
# Run app and check logs for:
# "📱 FCM Token: YOUR_TOKEN_HERE"
flutter run
```

#### Send Test Notification:
1. Go to Firebase Console → Cloud Messaging
2. Click "Send your first message"
3. Enter title and body
4. Select your app
5. Send test message

---

### 7. Test Analytics

```bash
# Run app and perform actions
flutter run

# Check Firebase Console → Analytics → Events
# Wait 24 hours for data to appear
```

---

### 8. Test Crashlytics

```dart
// Add this to test crash reporting
throw Exception('Test crash');
```

```bash
# Run app, trigger crash, check Firebase Console → Crashlytics
flutter run
```

---

## 🔧 Troubleshooting

### Issue: Dependencies not resolving

```bash
flutter clean
flutter pub cache repair
flutter pub get
```

### Issue: Firebase not initialized

```bash
# Regenerate Firebase config
flutterfire configure
```

### Issue: Android build fails

```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk
```

### Issue: Notifications not working

1. Check AndroidManifest.xml has permissions
2. Check Firebase Console has FCM enabled
3. Check device has notifications enabled
4. Check logs for FCM token

### Issue: Analytics not showing data

1. Wait 24 hours for data to appear
2. Check Firebase Console → Analytics is enabled
3. Check app is in debug mode (analytics disabled in debug by default)
4. Use `--release` mode to test analytics

---

## 📱 Testing Checklist

- [ ] App builds successfully
- [ ] No analyzer errors
- [ ] Firebase initialized
- [ ] FCM token received
- [ ] Notifications working
- [ ] Analytics events logged
- [ ] Crashlytics catching errors
- [ ] Connectivity service working
- [ ] Storage service working
- [ ] Error handling working

---

## 🎯 Next Steps

1. **Integrate services** into existing features
2. **Test all features** with new services
3. **Enable Firebase services** in console
4. **Test notifications** on real device
5. **Monitor analytics** in Firebase Console
6. **Check crashlytics** for any errors

---

## 📚 Useful Commands

```bash
# Check Flutter version
flutter --version

# Check connected devices
flutter devices

# Run on specific device
flutter run -d <device-id>

# Hot reload
r (in terminal while app is running)

# Hot restart
R (in terminal while app is running)

# Clear app data
flutter run --clear-cache

# Profile mode (for performance testing)
flutter run --profile

# Generate code (for mockito)
flutter pub run build_runner build

# Watch for changes (for mockito)
flutter pub run build_runner watch

# Analyze code
flutter analyze

# Format code
flutter format .

# Check outdated packages
flutter pub outdated

# Upgrade packages
flutter pub upgrade
```

---

## 🔥 Firebase CLI Commands

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login

# List projects
firebase projects:list

# Select project
firebase use <project-id>

# Deploy Firestore rules
firebase deploy --only firestore:rules

# Deploy Cloud Functions (if you add them later)
firebase deploy --only functions
```

---

## 📊 Monitoring

### Check Logs:
```bash
# Android logs
adb logcat | grep -i flutter

# iOS logs (on Mac)
flutter logs
```

### Firebase Console URLs:
- Analytics: https://console.firebase.google.com/project/YOUR_PROJECT/analytics
- Crashlytics: https://console.firebase.google.com/project/YOUR_PROJECT/crashlytics
- Cloud Messaging: https://console.firebase.google.com/project/YOUR_PROJECT/messaging
- Performance: https://console.firebase.google.com/project/YOUR_PROJECT/performance

---

**Status:** ✅ Ready to build and test!
**Next:** Run `flutter pub get` and start testing!
