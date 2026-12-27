# Studentology

Studentology is a cross-platform student management application built with Flutter and Firebase. It provides separate experiences for administrators and students, bringing academic and campus activities into one centralized interface.

## Overview

The app supports student administration, user authentication, academic scheduling, library resources, student leave requests, events, discussions, and peer-to-peer book exchange.

### Admin Features

- Manage students and users
- Maintain and view student records
- Create and manage timetables
- Add, update, search, and organize library books
- Review and manage student leave requests
- Add and manage campus activities
- Use an centralized admin dashboard

### Student Features

- Create an account and sign in
- View the student dashboard
- Access timetables and activities
- Browse and search library books
- Submit leave requests
- Review books and participate in forum discussions
- List books for sale and reserve books from other students

## Technology Stack

- **Flutter** and **Dart** for the cross-platform user interface
- **Material 3** for responsive application components and theme support
- **Firebase Authentication** for account and session management
- **Cloud Firestore** for application data storage
- **Firebase Core** for Firebase initialization
- **shared_preferences** for local preferences
- **intl** for date and internationalization utilities

## Project Structure

```text
lib/
├── main.dart                 # App entry point, theme, and route configuration
├── App.dart                  # Additional application-level widget
├── dashboard/
│   ├── AdminDashboard.dart   # Admin dashboard
│   ├── student_home.dart     # Student dashboard
│   └── categories/           # Feature modules
├── pages/auth/               # Splash, login, signup, and password recovery
├── services/                 # Firebase and application services
└── widgets/                  # Reusable UI components
```

## Prerequisites

Before running the project, install:

- [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart included
- Android Studio or Visual Studio Code with the Flutter and Dart extensions
- An Android emulator or a physical device
- A [Firebase project](https://console.firebase.google.com/) for authentication and Firestore
- Git

Verify the Flutter installation:

```bash
flutter doctor
```

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/MargiMaradia/MAD_MINI_PROJECT.git
cd MAD_MINI_PROJECT
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Configure Firebase

1. Create or open a Firebase project in the Firebase Console.
2. Enable **Email/Password** authentication under **Authentication**.
3. Create a Firestore database under **Firestore Database**.
4. Register the application using the existing Android package name: `com.example.studentology`.
5. Download `google-services.json` and place it in:

```text
android/app/google-services.json
```

The repository includes Android Firebase configuration, so replace its configuration file with the file for your own Firebase project before running the app.

### 4. Run the application

List available devices:

```bash
flutter devices
```

Start the app:

```bash
flutter run
```

To run on a specific device:

```bash
flutter run -d <device-id>
```

## Testing

Run the Flutter test suite with:

```bash
flutter test
```

Run static analysis with:

```bash
flutter analyze
```

## Supported Platforms

The repository includes Flutter platform folders for Android, iOS, web, Windows, macOS, and Linux. Firebase configuration and platform-specific permissions may need to be completed before deploying to a platform other than Android.

## Development Notes

- Firebase must be initialized before the app starts.
- The app uses system light/dark mode with an indigo Material 3 theme.
- The splash screen is the application entry point.
- Named routes are defined in `lib/main.dart`; routes that require dynamic data use `onGenerateRoute`.

## Contributing

Contributions are welcome.

1. Fork the repository.
2. Create a feature branch.
3. Make your changes and run analysis/tests.
4. Commit the changes with a clear message.
5. Open a pull request.

## License

No license has been declared for this project. All rights are reserved by the repository owner unless a license is added.
