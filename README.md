# Messaging App - Flutter

A real-time messaging application built with Flutter and Firebase.

## Features

- 🔐 User Authentication (Sign up/Sign in)
- 💬 Real-time messaging
- 👥 User list with online status
- ✓ Message read receipts
- 🎨 Modern Material Design UI
- 📱 Cross-platform (iOS, Android, Web)

## Project Structure

```
lib/
├── models/           # Data models (User, Message)
├── providers/        # State management (Auth Provider)
├── screens/          # UI screens (Login, Chat List, Chat)
├── services/         # Backend services (Auth, Firestore)
├── widgets/          # Reusable widgets (Message Bubble)
└── main.dart         # App entry point
```

## Prerequisites

- Flutter SDK (3.41.2 or later)
- Dart SDK (3.11.0 or later)
- Firebase account
- Android Studio / Xcode (for mobile development)

## Setup Instructions

### 1. Install Flutter

If you haven't already installed Flutter:

```bash
# On Linux
sudo snap install flutter --classic

# Verify installation
flutter doctor
```

### 2. Install Dependencies

```bash
cd messaging_app
flutter pub get
```

### 3. Firebase Setup

#### Install FlutterFire CLI

```bash
dart pub global activate flutterfire_cli
```

#### Configure Firebase

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or select an existing one
3. Run the FlutterFire configuration command:

```bash
flutterfire configure
```

This will:
- Create a Firebase project (or select existing)
- Register your Flutter app
- Generate `firebase_options.dart` file

#### Enable Firebase Services

In Firebase Console:

1. **Authentication**:
   - Go to Authentication → Sign-in method
   - Enable "Email/Password" provider

2. **Firestore Database**:
   - Go to Firestore Database
   - Create database in test mode
   - Set up the following rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Chat rooms collection
    match /chatRooms/{chatRoomId} {
      allow read, write: if request.auth != null && 
        request.auth.uid in resource.data.participants;
      
      match /messages/{messageId} {
        allow read, write: if request.auth != null;
      }
    }
  }
}
```

3. **Firebase Storage** (Optional - for future image uploads):
   - Go to Storage
   - Get started with default settings

### 4. Run the App

```bash
# Check available devices
flutter devices

# Run on connected device
flutter run

# Run on specific device
flutter run -d chrome        # For web
flutter run -d android       # For Android
flutter run -d ios           # For iOS
```

## Dependencies

Key packages used in this project:

- `firebase_core` - Firebase initialization
- `firebase_auth` - User authentication
- `cloud_firestore` - Real-time database
- `firebase_messaging` - Push notifications
- `firebase_storage` - File storage
- `provider` - State management
- `cached_network_image` - Image caching
- `image_picker` - Image selection
- `intl` - Date formatting
- `uuid` - Unique ID generation

## Usage

### Sign Up
1. Launch the app
2. Click "Don't have an account? Sign Up"
3. Enter display name, email, and password
4. Click "Sign Up"

### Sign In
1. Enter your email and password
2. Click "Sign In"

### Start Chatting
1. From the chat list, tap on any user
2. Type your message in the text field
3. Press the send button or Enter

## Features to Add (Future Enhancements)

- [ ] Image/video sharing
- [ ] Voice messages
- [ ] Group chats
- [ ] Push notifications
- [ ] User profiles with avatars
- [ ] Message search
- [ ] Chat deletion
- [ ] Typing indicators
- [ ] Dark mode
- [ ] End-to-end encryption

## Troubleshooting

### Firebase initialization error
- Make sure you've run `flutterfire configure`
- Check that `firebase_options.dart` exists in `lib/`
- Verify your internet connection

### Build errors
- Run `flutter clean` then `flutter pub get`
- Check that all dependencies are installed
- Ensure Flutter SDK is up to date: `flutter upgrade`

### Authentication not working
- Verify Email/Password provider is enabled in Firebase Console
- Check Firebase Authentication rules

## Development

### Hot Reload
Press `r` in the terminal or click the hot reload button in your IDE

### Hot Restart
Press `R` in the terminal or click the hot restart button

### Debug Mode
```bash
flutter run --debug
```

### Release Build
```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

## Contributing

Feel free to submit issues and enhancement requests!

## License

This project is open source and available under the MIT License.

## Contact

For questions or support, please open an issue in the repository.

