# Experiment 5 – Multithreading Using Dart Isolates

## 1. Experiment Title
Implementation of Multithreading in Flutter Using Dart Isolates (`compute()`).

## 2. Aim
To demonstrate multithreading in Flutter by offloading a CPU-intensive prime-number computation to a background Dart Isolate using `compute()`, keeping the main UI thread smooth, animated, and responsive.

## 3. Algorithm
1. Start the Flutter application and display the Background Processing screen (`Exp5MultithreadingScreen`).
2. Accept a numeric upper limit from the user (or via quick preset chips: `50,000`, `200,000`, `500,000`, `1,000,000`).
3. Validate that the input is a whole number within the supported range (`2` to `2,000,000`).
4. Disable the **Start Computation** button while running to prevent duplicate submissions and show an animated `CircularProgressIndicator`.
5. Call `IsolateService.computePrimes(upperLimit)`, which invokes Flutter's `compute(_findPrimesInRange, upperLimit)` to run the prime search in a separate background isolate.
6. Inside the isolate, start a `Stopwatch`, iterate from `2` to `upperLimit` checking primality up to $\sqrt{n}$, track total count, largest prime, and the last 10 sample primes, then stop the stopwatch and return a `PrimeComputationResult`.
7. While the isolate runs, the user can tap the **UI Responsiveness Check** button on the main thread to confirm the UI never freezes.
8. When the isolate finishes, display total primes found, largest prime, execution time in milliseconds, and the last 10 sample primes; handle errors gracefully via inline error cards and floating `SnackBar` alerts.
9. Provide a **Reset** action to clear results and restore the default input range.

## 4. Software Required
- Flutter SDK `3.50.2` (Dart `^3.14.2`)
- Android Studio / Visual Studio Code
- Android Emulator or Physical Android Device (for mobile screenshot capture)
- Packages:
  - `material_ui: ^1.12.0`
  - `cupertino_icons: ^1.0.8`
  - `google_fonts: ^9.0.0`

## 5. Program / Implementation Details
- `lib/services/isolate_service.dart` — Implements `PrimeComputationResult`, the top-level `_findPrimesInRange()` worker function, and `IsolateService.computePrimes()` using Dart's `compute()`.
- `lib/screens/exp5_multithreading_screen.dart` — Modern mobile UI styled with IdeaSphere's Obsidian/Flame/Warm Ivory theme, featuring range validation, preset chips, Start/Reset controls, animated loading state, live UI responsiveness tap counter, result metric tiles, and last-10 sample prime chips.
- `lib/theme/app_theme.dart` — Centralized IdeaSphere Material 3 theme (Obsidian Black, Flame Red, Magma Dark Red, Midnight Blue, Warm Ivory; Big Shoulders + Manrope).
- `lib/main.dart` — Lightweight standalone entry point launching `Exp5MultithreadingScreen`.
- `test/exp5_isolate_service_test.dart` — Unit tests verifying exact prime counts, largest primes, sample primes, elapsed time, and `ArgumentError` validation.

## 6. Output
- Verified unit test results (`flutter test test/exp5_isolate_service_test.dart`): **All 4 tests passed**
  - Range `2–100`: `25` primes, largest prime `97`
  - Range `2–10,000`: `1,229` primes, largest prime `9,973`
  - Invalid input `< 2`: throws `ArgumentError`
  - Invalid input `> 2,000,000`: throws `ArgumentError`
- Static analysis (`flutter analyze`): **0 errors, 0 warnings** in EXP 5 files.
- Genuine mobile portrait screenshots can be added to `Screenshots/` once captured from a running Android device or emulator.

## 7. Result
Multithreading in Flutter was successfully implemented using Dart Isolates (`compute()`). CPU-intensive prime-number calculation executes off the main thread while keeping the UI fully responsive, and all unit tests passed.
