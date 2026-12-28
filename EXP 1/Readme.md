# Experiment 1 – Login and Landing Page

## 1. Experiment Title
Design and Implementation of the IdeaSphere Landing Page and User Login / Authentication Screen in Flutter.

## 2. Aim
To design and implement a modern, responsive Landing Page and Login/Registration interface in Flutter with form validation, session persistence, and REST API authentication integration for the IdeaSphere mobile application.

## 3. Algorithm
1. Start the Flutter application and apply the IdeaSphere Material 3 theme (`AppTheme.lightTheme`).
2. Load any saved user session (`token`, `user`, `baseUrl`) using `SessionService` (`shared_preferences`).
3. If no active session exists, display the `LandingPage` with brand identity, feature highlights, and call-to-action buttons to navigate to authentication.
4. When the user selects Login or Sign Up, navigate to `LoginPage`.
5. Validate user inputs (name for registration, email format, password) using Flutter form controls and validation logic.
6. Submit credentials via `ApiService` to the configured backend URL (`SessionService.defaultBaseUrl`).
7. On successful authentication, optionally persist the session token and user profile locally via `SessionService.saveSession`.
8. Display appropriate loading indicators and error messages for invalid credentials or unreachable backend errors.

## 4. Software Requirements
- Flutter SDK `3.50.2` (Dart `^3.14.2`)
- Android Studio / Visual Studio Code
- Android Emulator or Physical Android Device (optional for runtime testing)
- Packages:
  - `material_ui: ^1.12.0`
  - `cupertino_icons: ^1.0.8`
  - `shared_preferences: ^2.5.6`
  - `http: ^1.6.0`

## 5. Program / Implementation Details
- `lib/screens/landing_page.dart`: Branded IdeaSphere landing page presenting platform overview, value propositions, and navigation actions to sign in or get started.
- `lib/screens/login_page.dart`: Login and Sign Up screen with input fields, password visibility toggle, form validation, remember-session toggle, and API integration.
- `lib/services/api_service.dart`: HTTP client service handling authentication requests (`/auth/login`, `/auth/register`, `/auth/me`) and platform API calls.
- `lib/services/session_service.dart`: Local persistence helper using `SharedPreferences` for storing authentication token, user info, and backend base URL.
- `lib/models/user_model.dart`: User data model with JSON serialization/deserialization.
- `lib/models/idea_model.dart`, `project_model.dart`, `join_request_model.dart`: Supporting models referenced by `ApiService`.
- `lib/theme/app_theme.dart`: Shared Material 3 theme using deep indigo, electric violet, warm off-white surfaces, and soft lavender accents.

## 6. Output
- Displays the IdeaSphere Landing Page introducing the platform.
- Navigates cleanly to the Login / Sign Up screen.
- Validates user inputs and shows feedback messages on login/registration errors or backend connectivity issues.
- Genuine screenshots will be placed inside the `Screenshots/` folder once captured on an Android device or emulator.

## 7. Result
The Login and Landing Page module for IdeaSphere was implemented cleanly in Flutter with reusable theming, input validation, API service abstraction, and local session persistence.
