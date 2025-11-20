# Firebase Setup Instructions

This project requires Firebase configuration files that are not included in the repository for security reasons.

## Prerequisites

1. Install Firebase CLI: `npm install -g firebase-tools`
2. Install FlutterFire CLI: `dart pub global activate flutterfire_cli`

## Setup Steps

### Option 1: Using FlutterFire CLI (Recommended)

1. Login to Firebase:
   ```bash
   firebase login
   ```

2. Configure FlutterFire for your project:
   ```bash
   flutterfire configure
   ```
   
   This will:
   - Create or select a Firebase project
   - Generate `lib/firebase_options.dart`
   - Generate platform-specific config files

### Option 2: Manual Configuration

1. **Create a Firebase Project**
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Create a new project or select an existing one

2. **Android Setup**
   - In Firebase Console, add an Android app
   - Download `google-services.json`
   - Place it in `android/app/google-services.json`

3. **iOS Setup**
   - In Firebase Console, add an iOS app
   - Download `GoogleService-Info.plist`
   - Place it in `ios/Runner/GoogleService-Info.plist`

4. **Web Setup**
   - In Firebase Console, add a Web app
   - Copy the configuration object
   - Update the web configuration in `lib/firebase_options.dart`

5. **Generate firebase_options.dart**
   - Copy `lib/firebase_options.example.dart` to `lib/firebase_options.dart`
   - Replace placeholder values with your actual Firebase credentials

## Required Firebase Services

Enable the following services in your Firebase project:

1. **Authentication**
   - Email/Password authentication
   - (Optional) Google Sign-In, Phone Auth

2. **Cloud Firestore**
   - Create a Firestore database
   - Deploy security rules from `firestore.rules`
   - Deploy indexes from `firestore.indexes.json`

3. **Cloud Storage**
   - Enable Cloud Storage for Firebase
   - Set up security rules for file uploads

4. **Firebase Cloud Messaging (Optional)**
   - For push notifications

## Deploying Firestore Rules and Indexes

```bash
# Deploy Firestore rules
firebase deploy --only firestore:rules

# Deploy Firestore indexes
firebase deploy --only firestore:indexes
```

## Security Notes

⚠️ **NEVER commit the following files to version control:**
- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
- Any files containing API keys or credentials

These files are already included in `.gitignore`.

## Troubleshooting

- If you encounter build errors, ensure all configuration files are in place
- Run `flutter clean` and `flutter pub get` after adding Firebase files
- For Android, ensure `google-services` plugin is applied in `android/app/build.gradle`
- For iOS, ensure `GoogleService-Info.plist` is added to Xcode project

## Additional Resources

- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)
- [FlutterFire CLI](https://firebase.flutter.dev/docs/cli/)
