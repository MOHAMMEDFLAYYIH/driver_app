# Taxi Driver App (Captain App)

This is the Driver module for the Taxi App, built with Flutter and GetX.

## Project Structure

- `lib/main.dart`: Entry point of the application.
- `lib/controllers`: Contains GetX controllers (Auth, Home, Ride).
- `lib/services`: Contains services for Firebase and Location.
- `lib/screens`: UI screens grouped by feature.
- `lib/models`: Data models.
- `lib/widgets`: Reusable widgets.

## Prerequisites

1.  **Flutter SDK**: Ensure you have the latest stable version installed.
2.  **Firebase Project**: You must configure a Firebase project.
    - Run `flutterfire configure` in this directory to generate `firebase_options.dart`.
    - Enable Authentication (Phone) and Firestore/Realtime Database in Firebase Console.
3.  **Google Maps API Key**:
    - Get an API key from Google Cloud Console.
    - Add it to `android/app/src/main/AndroidManifest.xml` and `ios/Runner/AppDelegate.swift`.

## How to Run

1.  Navigate to the project directory:
    ```bash
    cd driver_app
    ```
2.  Install dependencies:
    ```bash
    flutter pub get
    ```
3.  Run the app:
    ```bash
    flutter run
    ```

## Features Implemented (Skeleton)

-   **Project Structure**: Scalable MVC/Clean Architecture.
-   **Authentication**: Placeholder for Phone Login.
-   **Home/Map**: Google Maps integration with Online/Offline toggle.
-   **State Management**: GetX for reactive state management.
# driver_app
