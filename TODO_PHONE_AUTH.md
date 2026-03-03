# Plan: Firebase Phone Authentication on Android

## Information Gathered:
- Flutter project with Firebase already configured and initialized
- `firebase_auth: ^6.1.4` is already in pubspec.yaml
- Firebase project "budget-tracker-a7009" is set up with google-services.json
- Currently has an onboarding screen that directly navigates to HomeScreen without authentication
- Android build.gradle.kts has Firebase Auth dependencies
- No authentication flow currently exists - app goes directly from Onboarding to Home

## Plan:

### Step 1: Create Auth Service
- Create `lib/services/auth_service.dart` with Firebase phone authentication methods:
  - `verifyPhoneNumber()` - Send OTP to phone number
  - `signInWithCredential()` - Verify OTP and sign in
  - `signOut()` - Sign out current user
  - `getCurrentUser()` - Get currently authenticated user

### Step 2: Create Phone Login Screen
- Create `lib/presentation/screen/phone_login_screen.dart`:
  - Phone number input with country code picker
  - "Send OTP" button
  - Error handling and loading states

### Step 3: Create OTP Verification Screen
- Create `lib/presentation/screen/otp_screen.dart`:
  - 6-digit OTP input field
  - Auto-submit on complete
  - Resend OTP functionality
  - Loading and error states

### Step 4: Update Onboarding Screen
- Modify `lib/presentation/screen/onboarding.dart`:
  - Change "Get Started" button to navigate to PhoneLoginScreen instead of HomeScreen

### Step 5: Update Main.dart
- Modify `lib/main.dart`:
  - Add auth state checking using StreamBuilder
  - Navigate to Onboarding if not authenticated, HomeScreen if authenticated

### Step 6: Android Configuration
- Verify AndroidManifest.xml has required internet permission (usually auto-added)
- Note: SHA-256 fingerprint may need to be added in Firebase Console for phone auth to work properly

## Dependent Files to be Edited:
- lib/main.dart
- lib/presentation/screen/onboarding.dart

## Files to be Created:
- lib/services/auth_service.dart
- lib/presentation/screen/phone_login_screen.dart
- lib/presentation/screen/otp_screen.dart
- lib/models/user_model.dart (optional, for user data)

## Followup Steps:
1. Run `flutter pub get` to ensure all dependencies are resolved
2. Test the authentication flow on a physical device (phone auth doesn't work on emulator)
3. Add SHA-256 fingerprint to Firebase Console if authentication fails

