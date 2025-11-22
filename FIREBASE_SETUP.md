# SpecAware - Firebase Setup Guide

## Overview
This guide will help you set up Firebase for the SpecAware application.

## Prerequisites
- Flutter SDK installed
- Firebase CLI installed (`npm install -g firebase-tools`)
- A Google account for Firebase Console

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: `specaware` (or your preferred name)
4. Enable Google Analytics (recommended)
5. Click "Create project"

## Step 2: Add Android App

1. In Firebase Console, click the Android icon
2. Register app with package name: `com.example.specaware`
3. Download `google-services.json`
4. Place it in `android/app/` directory
5. Follow the Firebase setup instructions for Android

### Update android/build.gradle:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

### Update android/app/build.gradle:
```gradle
apply plugin: 'com.google.gms.google-services'

dependencies {
    implementation platform('com.google.firebase:firebase-bom:32.7.0')
}
```

## Step 3: Add iOS App (if targeting iOS)

1. In Firebase Console, click the iOS icon
2. Register app with bundle ID: `com.example.specaware`
3. Download `GoogleService-Info.plist`
4. Add it to `ios/Runner/` in Xcode
5. Follow the Firebase setup instructions for iOS

## Step 4: Enable Firebase Services

### Authentication
1. Go to Authentication → Sign-in method
2. Enable "Email/Password" provider
3. Click Save

### Firestore Database
1. Go to Firestore Database
2. Click "Create database"
3. Start in **test mode** (for development)
4. Choose a location closest to your users
5. Click Enable

### Security Rules (Update after testing):
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Screenings collection
    match /screenings/{screeningId} {
      allow read, write: if request.auth != null;
    }
    
    // Tasks collection
    match /tasks/{taskId} {
      allow read, write: if request.auth != null;
    }
    
    // Appointments collection
    match /appointments/{appointmentId} {
      allow read, write: if request.auth != null;
    }
    
    // Doctors collection (read-only for users)
    match /doctors/{doctorId} {
      allow read: if request.auth != null;
    }
    
    // Resources collection (read-only)
    match /resources/{resourceId} {
      allow read: if request.auth != null;
    }
    
    // Alerts collection
    match /alerts/{alertId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

### Firebase Storage
1. Go to Storage
2. Click "Get started"
3. Start in **test mode** (for development)
4. Click Done

### Storage Rules (Update after testing):
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /profiles/{userId}/{allPaths=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /exports/{userId}/{allPaths=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### Cloud Messaging
1. Go to Cloud Messaging
2. Click "Get started"
3. For Android, no additional setup needed (using google-services.json)
4. For iOS, upload your APNs certificate

## Step 5: Initialize Firebase in Flutter

Run the following command in your project root:

```bash
flutterfire configure
```

This will create `firebase_options.dart` file automatically.

If FlutterFire CLI is not installed:
```bash
dart pub global activate flutterfire_cli
```

## Step 6: Sample Data Setup (Optional)

### Add Sample Screening Questions

Go to Firestore and create a collection `screening_questions` with documents:

```json
{
  "id": "q1",
  "question": "Does your child make eye contact?",
  "category": "Social Skills",
  "ageRangeMin": 0,
  "ageRangeMax": 36,
  "options": {
    "Always": 0,
    "Sometimes": 5,
    "Never": 10
  }
}
```

### Add Sample Doctors

Create a collection `doctors` with documents:

```json
{
  "name": "Dr. Sarah Johnson",
  "specialty": "Speech Therapy",
  "photoUrl": "",
  "description": "Specialized in early childhood speech development",
  "fee": 150,
  "rating": 4.8,
  "reviewsCount": 127,
  "location": "New York, NY",
  "address": "123 Main St, New York, NY 10001",
  "phone": "+1-555-0123",
  "email": "dr.sarah@example.com",
  "availableDays": ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"],
  "startHour": 9,
  "endHour": 17,
  "languages": ["English", "Spanish"],
  "isAvailable": true
}
```

### Add Sample Therapy Resources

Create a collection `resources`:

```json
{
  "title": "Understanding Speech Delays",
  "category": "Speech Therapy",
  "content": "Speech delays can occur for various reasons...",
  "imageUrl": "",
  "videoUrl": "",
  "author": "Dr. Emily Roberts",
  "publishedAt": "2024-01-01T00:00:00Z",
  "tags": ["speech", "development", "toddlers"],
  "readTime": 5
}
```

## Step 7: Set up Cloud Functions (Advanced)

For high-risk screening alerts and appointment notifications:

```bash
npm install -g firebase-tools
firebase login
firebase init functions
```

Example Cloud Function (functions/index.js):

```javascript
const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

exports.sendHighRiskAlert = functions.firestore
  .document('screenings/{screeningId}')
  .onCreate(async (snap, context) => {
    const screening = snap.data();
    
    if (screening.riskLevel === 'HIGH') {
      const userDoc = await admin.firestore()
        .collection('users')
        .doc(screening.userId)
        .get();
      
      const user = userDoc.data();
      
      if (user.fcmToken) {
        await admin.messaging().send({
          token: user.fcmToken,
          notification: {
            title: 'Important Alert',
            body: 'Your recent screening shows high risk. Please consult with a specialist.',
          },
          data: {
            channel: 'alert_notifications',
            screeningId: context.params.screeningId,
          },
        });
      }
      
      // Create alert document
      await admin.firestore().collection('alerts').add({
        userId: screening.userId,
        type: 'HIGH_RISK_SCREENING',
        title: 'High Risk Screening Result',
        message: 'Your recent screening indicates areas that need attention. Please schedule an appointment with a specialist.',
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        isRead: false,
        screeningId: context.params.screeningId,
      });
    }
  });
```

Deploy functions:
```bash
firebase deploy --only functions
```

## Step 8: Install Dependencies

Run in your project root:

```bash
flutter pub get
```

## Step 9: Test the App

```bash
flutter run
```

## Troubleshooting

### Common Issues:

1. **Build errors on Android:**
   - Ensure `google-services.json` is in `android/app/`
   - Check that minSdkVersion is at least 21
   - Run `flutter clean` and rebuild

2. **iOS build errors:**
   - Ensure `GoogleService-Info.plist` is added in Xcode
   - Run `cd ios && pod install`
   - Clean build folder in Xcode

3. **Firebase not initializing:**
   - Check that `Firebase.initializeApp()` is called before `runApp()`
   - Verify internet connection
   - Check Firebase Console for any restrictions

## Security Reminders

1. **Never commit**:
   - `google-services.json`
   - `GoogleService-Info.plist`
   - Firebase API keys in public repositories

2. **Update Security Rules**:
   - Move from test mode to production rules before launch
   - Implement proper user authentication checks
   - Validate data on write operations

3. **Enable App Check** (recommended):
   - Protects your backend resources from abuse
   - Go to Firebase Console → App Check
   - Register your app

## Next Steps

1. Set up proper authentication flows
2. Test all Firebase operations
3. Add error handling and logging
4. Implement offline persistence
5. Set up analytics and monitoring
6. Configure proper security rules
7. Set up backup strategies

## Support

- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev)
- [Firebase Support](https://firebase.google.com/support)

---

**Important:** This app stores sensitive health information. Ensure you comply with HIPAA, GDPR, or relevant data protection regulations in your region.
