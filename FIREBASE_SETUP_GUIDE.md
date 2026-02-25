# 🔥 Firebase Setup Guide - Study Space App

**Date:** February 25, 2026  
**Language:** Hindi/Urdu + English  
**Status:** Step-by-Step Complete Guide

---

## 📋 Table of Contents

1. [Firebase Console Setup](#1-firebase-console-setup)
2. [Authentication Setup](#2-authentication-setup)
3. [Firestore Database Setup](#3-firestore-database-setup)
4. [Cloud Messaging Setup](#4-cloud-messaging-setup)
5. [Analytics Setup](#5-analytics-setup)
6. [Crashlytics Setup](#6-crashlytics-setup)
7. [Performance Monitoring Setup](#7-performance-monitoring-setup)
8. [Storage Setup (Optional)](#8-storage-setup-optional)
9. [Testing & Verification](#9-testing--verification)

---

## 1. Firebase Console Setup

### Step 1: Firebase Console Open Karo
1. Browser mein jao: https://console.firebase.google.com/
2. Google account se login karo
3. Apna project select karo (Study Space)

### Step 2: Project Settings Check Karo
1. Left sidebar mein **⚙️ Project Settings** click karo
2. **General** tab mein check karo:
   - ✅ Project name: Study Space
   - ✅ Project ID: (apka unique ID)
   - ✅ Android app registered hai

---

## 2. Authentication Setup

### Kya Enable Karna Hai:
- ✅ Email/Password Authentication
- ✅ Google Sign-In (optional but recommended)

### Steps:

#### Email/Password Enable Karo:
1. Left sidebar mein **🔐 Authentication** click karo
2. **Get Started** button click karo (agar pehli baar hai)
3. **Sign-in method** tab click karo
4. **Email/Password** provider click karo
5. **Enable** toggle ON karo
6. **Save** click karo

#### Google Sign-In Enable Karo (Optional):
1. Same **Sign-in method** tab mein
2. **Google** provider click karo
3. **Enable** toggle ON karo
4. **Project support email** select karo
5. **Save** click karo

### ✅ Verification:
- Authentication tab mein **Users** tab check karo
- Jab app run karoge, users yahan dikhenge

---

## 3. Firestore Database Setup

### Step 1: Firestore Create Karo
1. Left sidebar mein **🗄️ Firestore Database** click karo
2. **Create database** button click karo
3. **Start in production mode** select karo (rules already configured hain)
4. **Location** select karo: `asia-south1` (Mumbai - fastest for India)
5. **Enable** click karo

### Step 2: Security Rules Deploy Karo

**Main already rules create kar chuka hoon!** File: `firebase/firestore.rules`

Rules deploy karne ke liye:

```bash
# Firebase CLI install karo (agar nahi hai)
npm install -g firebase-tools

# Login karo
firebase login

# Project initialize karo
firebase init firestore

# Rules deploy karo
firebase deploy --only firestore:rules
```

**Ya manually deploy karo:**
1. Firestore Database → **Rules** tab
2. Neeche diye gaye rules copy karo
3. **Publish** click karo

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function isSignedIn() { return request.auth != null; }
    function uid() { return request.auth.uid; }

    // User data
    match /users/{userId} {
      allow read, write: if isSignedIn() && userId == uid();

      // User's tasks
      match /tasks/{taskId} {
        allow read, write: if isSignedIn() && userId == uid();
      }

      // User's focus sessions
      match /focus_sessions/{sessionId} {
        allow read, write: if isSignedIn() && userId == uid();
      }

      // User's blocked apps
      match /blocked_apps/{pkg} {
        allow read, write: if isSignedIn() && userId == uid();
      }

      // User's daily usage
      match /usageDaily/{date} {
        allow read, write: if isSignedIn() && userId == uid();
      }
    }

    // Study Together Rooms
    match /studyRooms/{roomId} {
      // Anyone can read active rooms
      allow read: if isSignedIn() && resource.data.isActive == true;
      
      // Only host can create
      allow create: if isSignedIn() && request.resource.data.hostId == uid();
      
      // Host can update/delete, participants can update to join/leave
      allow update: if isSignedIn() && (
        resource.data.hostId == uid() || 
        uid() in resource.data.participants
      );
      
      allow delete: if isSignedIn() && resource.data.hostId == uid();
    }

    // Achievements (read-only for users)
    match /achievements/{achievementId} {
      allow read: if isSignedIn();
      allow write: if false; // Only admin can write
    }

    // Goals
    match /goals/{goalId} {
      allow read, write: if isSignedIn() && resource.data.userId == uid();
    }
  }
}
```

### Step 3: Indexes Create Karo (Optional but Recommended)

Firestore Database → **Indexes** tab mein:

**Composite Index 1: Focus Sessions by Date**
- Collection: `users/{userId}/focus_sessions`
- Fields:
  - `startTime` - Descending
  - `endTime` - Descending

**Composite Index 2: Study Rooms by Active Status**
- Collection: `studyRooms`
- Fields:
  - `isActive` - Ascending
  - `createdAt` - Descending

### ✅ Verification:
- Firestore Database → **Data** tab check karo
- Collections automatically create honge jab app use karoge

---

## 4. Cloud Messaging Setup

### Step 1: Cloud Messaging Enable Karo
1. Left sidebar mein **☁️ Cloud Messaging** click karo
2. Agar disabled hai to **Enable** karo

### Step 2: Server Key Copy Karo (Optional - for backend)
1. Cloud Messaging → **Settings** (⚙️ icon)
2. **Cloud Messaging API (Legacy)** section mein
3. **Server key** copy karo (future use ke liye)

### Step 3: Android Configuration Check Karo
1. Project Settings → **General** tab
2. **Your apps** section mein Android app check karo
3. `google-services.json` file download karo (agar update chahiye)
4. File ko `android/app/` folder mein paste karo

### ✅ Verification:
App run karo, console mein FCM token dikhega:
```
🔷 StudySpace ℹ️ FCM Token: [your-token]
```

---

## 5. Analytics Setup

### Step 1: Analytics Enable Karo
1. Left sidebar mein **📊 Analytics** click karo
2. **Dashboard** automatically enabled hoga

### Step 2: Events Check Karo
App mein already 35+ events integrated hain:
- `app_opened`
- `focus_session_started`
- `focus_session_completed`
- `achievement_unlocked`
- `goal_completed`
- And many more...

### Step 3: Custom Definitions (Optional)
1. Analytics → **Events** tab
2. Custom events automatically track honge
3. **User Properties** tab mein user data dikhega

### ✅ Verification:
1. App run karo
2. Kuch actions perform karo (login, focus session, etc.)
3. Analytics → **Events** tab check karo (24 hours mein data dikhega)
4. **DebugView** use karo real-time testing ke liye:
   ```bash
   adb shell setprop debug.firebase.analytics.app com.studyspace.app
   ```

---

## 6. Crashlytics Setup

### Step 1: Crashlytics Enable Karo
1. Left sidebar mein **🔥 Crashlytics** click karo
2. **Enable Crashlytics** button click karo
3. Setup wizard follow karo

### Step 2: Test Crash Send Karo
App mein test crash trigger karne ke liye:
```dart
// Temporary test code (remove after testing)
FirebaseCrashlytics.instance.crash();
```

### ✅ Verification:
1. Test crash trigger karo
2. App restart karo
3. Crashlytics dashboard mein crash report dikhega (5-10 minutes mein)

---

## 7. Performance Monitoring Setup

### Step 1: Performance Enable Karo
1. Left sidebar mein **⚡ Performance** click karo
2. **Get Started** button click karo
3. Automatically enabled ho jayega

### Step 2: Custom Traces (Already Implemented)
App mein already performance monitoring hai:
- App startup time
- Screen load times
- Network requests
- Custom traces

### ✅ Verification:
1. App run karo
2. Kuch screens navigate karo
3. Performance dashboard check karo (24 hours mein data dikhega)

---

## 8. Storage Setup (Optional)

Agar aapko file storage chahiye (profile pictures, etc.):

### Step 1: Storage Enable Karo
1. Left sidebar mein **📦 Storage** click karo
2. **Get Started** button click karo
3. **Start in production mode** select karo
4. **Location** select karo: `asia-south1`
5. **Done** click karo

### Step 2: Security Rules Set Karo
Storage → **Rules** tab:
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // User profile pictures
    match /users/{userId}/profile/{fileName} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId
                   && request.resource.size < 5 * 1024 * 1024; // 5MB limit
    }
    
    // Study room attachments
    match /study_rooms/{roomId}/{fileName} {
      allow read: if request.auth != null;
      allow write: if request.auth != null
                   && request.resource.size < 10 * 1024 * 1024; // 10MB limit
    }
  }
}
```

---

## 9. Testing & Verification

### Complete Checklist:

#### Authentication ✅
```bash
# App run karo
flutter run

# Register/Login karo
# Firebase Console → Authentication → Users check karo
```

#### Firestore ✅
```bash
# App mein data create karo (focus session, goal, etc.)
# Firebase Console → Firestore → Data check karo
```

#### Cloud Messaging ✅
```bash
# App run karo
# Console mein FCM token check karo
# Firebase Console → Cloud Messaging → Send test notification
```

#### Analytics ✅
```bash
# DebugView enable karo
adb shell setprop debug.firebase.analytics.app com.studyspace.app

# App run karo
# Firebase Console → Analytics → DebugView check karo
```

#### Crashlytics ✅
```bash
# Test crash trigger karo
# App restart karo
# Firebase Console → Crashlytics check karo (5-10 min wait)
```

#### Performance ✅
```bash
# App run karo
# Multiple screens navigate karo
# Firebase Console → Performance check karo (24 hours wait)
```

---

## 🎯 Quick Setup Commands

### Firebase CLI Setup:
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Initialize project
firebase init

# Select:
# - Firestore
# - Storage (optional)
# - Hosting (optional)

# Deploy rules
firebase deploy --only firestore:rules
firebase deploy --only storage:rules
```

---

## 📊 Firebase Console URLs

### Quick Access Links:
```
Project Overview:
https://console.firebase.google.com/project/YOUR_PROJECT_ID/overview

Authentication:
https://console.firebase.google.com/project/YOUR_PROJECT_ID/authentication/users

Firestore:
https://console.firebase.google.com/project/YOUR_PROJECT_ID/firestore/data

Cloud Messaging:
https://console.firebase.google.com/project/YOUR_PROJECT_ID/notification

Analytics:
https://console.firebase.google.com/project/YOUR_PROJECT_ID/analytics

Crashlytics:
https://console.firebase.google.com/project/YOUR_PROJECT_ID/crashlytics

Performance:
https://console.firebase.google.com/project/YOUR_PROJECT_ID/performance
```

---

## 🔧 Troubleshooting

### Issue 1: "Default FirebaseApp is not initialized"
**Solution:**
```dart
// main.dart mein check karo
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### Issue 2: "Permission denied" in Firestore
**Solution:**
- Firestore rules check karo
- User authenticated hai ya nahi check karo
- Rules deploy kiye hain ya nahi verify karo

### Issue 3: FCM token nahi mil raha
**Solution:**
```bash
# google-services.json updated hai check karo
# Notification permissions granted hain check karo
# Internet connection check karo
```

### Issue 4: Analytics events nahi dikh rahe
**Solution:**
- 24 hours wait karo (normal delay)
- DebugView use karo real-time testing ke liye
- App properly initialized hai check karo

---

## 📱 Testing on Real Device

### Best Practices:
1. **Real device use karo** (emulator se better results)
2. **Internet connection** stable rakho
3. **Notifications allow** karo
4. **Location permissions** de do (agar required hai)
5. **Battery optimization** disable karo app ke liye

### Testing Checklist:
- [ ] Register/Login working
- [ ] Data save ho raha hai Firestore mein
- [ ] Notifications aa rahe hain
- [ ] Analytics events track ho rahe hain
- [ ] App crash nahi ho raha
- [ ] Performance smooth hai

---

## 🎉 Success Indicators

### Sab kuch sahi hai agar:
1. ✅ Authentication → Users tab mein users dikhe
2. ✅ Firestore → Data tab mein collections dikhe
3. ✅ Cloud Messaging → FCM token console mein dikhe
4. ✅ Analytics → Events track ho rahe hain
5. ✅ Crashlytics → No crashes (ya test crash dikhe)
6. ✅ Performance → Metrics collect ho rahe hain

---

## 📚 Additional Resources

### Firebase Documentation:
- Authentication: https://firebase.google.com/docs/auth
- Firestore: https://firebase.google.com/docs/firestore
- Cloud Messaging: https://firebase.google.com/docs/cloud-messaging
- Analytics: https://firebase.google.com/docs/analytics
- Crashlytics: https://firebase.google.com/docs/crashlytics

### Video Tutorials:
- Firebase Setup: https://www.youtube.com/watch?v=Mx24wiUilpg
- Firestore Rules: https://www.youtube.com/watch?v=eW5MdE3ZcAw
- FCM Setup: https://www.youtube.com/watch?v=k0zGEbiDJcQ

---

## 🎯 Summary - Kya Karna Hai

### Firebase Console Mein (Manual Steps):

1. **Authentication Enable Karo** (5 minutes)
   - Email/Password ON karo
   - Google Sign-In ON karo (optional)

2. **Firestore Database Create Karo** (5 minutes)
   - Production mode select karo
   - Location: asia-south1 (Mumbai)
   - Rules deploy karo (already provided)

3. **Cloud Messaging Enable Karo** (2 minutes)
   - Just enable button click karo

4. **Analytics Check Karo** (1 minute)
   - Already enabled hoga, just verify karo

5. **Crashlytics Enable Karo** (2 minutes)
   - Enable button click karo

6. **Performance Check Karo** (1 minute)
   - Already enabled hoga, just verify karo

**Total Time: ~15-20 minutes** ⏱️

---

## ✅ Final Checklist

- [ ] Firebase Console login kiya
- [ ] Authentication enabled
- [ ] Firestore database created
- [ ] Firestore rules deployed
- [ ] Cloud Messaging enabled
- [ ] Analytics verified
- [ ] Crashlytics enabled
- [ ] Performance verified
- [ ] App tested on device
- [ ] All features working

---

**Status:** 🔥 Firebase Setup Complete  
**Time Required:** 15-20 minutes  
**Difficulty:** Easy  

**Ab bas Firebase Console mein jao aur enable karo! 🚀**

---

**Made with ❤️ for Study Space**  
**Date:** February 25, 2026

**Agar koi problem aaye to mujhe batao! 💪**
