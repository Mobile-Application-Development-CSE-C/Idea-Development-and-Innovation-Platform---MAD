# Experiment 3 – SQLite Database Application

## 1. Experiment Title
Design and Implementation of an Offline SQLite Database CRUD Application in Flutter (`ideasphere_exp3.db`).

## 2. Aim
To develop a Flutter mobile application that uses an SQLite database (`sqflite` and `path`) to store, retrieve, update, and delete ideas persistently on the device.

## 3. Algorithm
1. Initialize the SQLite database `ideasphere_exp3.db` using `sqflite`'s `openDatabase` and `path.join`.
2. Create the `ideas` table with columns:
   - `id INTEGER PRIMARY KEY AUTOINCREMENT`
   - `title TEXT NOT NULL`
   - `category TEXT NOT NULL`
   - `description TEXT NOT NULL`
   - `createdAt TEXT NOT NULL`
3. Display a header summary showing total stored ideas, unique category count, and persistence status.
4. Load all saved ideas from SQLite (`ORDER BY id DESC`) and display them in responsive cards with category filter chips.
5. **Create:** Open the Add Idea modal bottom sheet, validate title/description, insert into `ideas`, show a confirmation `SnackBar`, and reload the list.
6. **Read:** Render saved ideas with category badge, record ID, description, and formatted timestamp; display an empty state if no records exist.
7. **Update:** Open the Edit Idea modal pre-filled with the selected record, validate edits, update the row by `id`, and refresh the list.
8. **Delete:** Show a confirmation `AlertDialog` before deleting by `id`, then reload the list and display feedback.
9. Because data is written to SQLite on disk, ideas persist across closing and reopening the application.

## 4. Software Requirements
- Flutter SDK `3.50.2` (Dart `^3.14.2`)
- Android Studio / Visual Studio Code
- Android Emulator or Physical Android Device (for runtime testing)
- Packages:
  - `material_ui: ^1.12.0`
  - `cupertino_icons: ^1.0.8`
  - `sqflite: ^2.4.8`
  - `path: ^1.9.1`

## 5. Program / Implementation Details
- `lib/services/sqlite_db_service.dart`: Defines the `SqliteIdea` model and `SqliteDbService` helper managing database initialization and CRUD methods (`insertIdea`, `getIdeas`, `updateIdea`, `deleteIdea`) on `ideasphere_exp3.db`.
- `lib/screens/experiments/exp3_sqlite_ideas_screen.dart`: Modern, responsive UI with gradient summary header, category filter chips, Add/Edit modal bottom sheet with validation, idea cards, delete confirmation dialog, pull-to-refresh, empty/error states, and floating action button.
- `lib/theme/app_theme.dart`: IdeaSphere Material 3 visual theme.
- `lib/main.dart`: Minimal standalone entry point that launches `Exp3SqliteIdeasScreen`.

## 6. Output
- Add, view, filter, edit, and delete ideas locally using SQLite.
- Success and error feedback displayed via floating `SnackBar` notifications.
- Confirmation prompt shown before deleting any record.
- Empty state shown when the database has no ideas.
- Genuine screenshots will be placed inside `Screenshots/` once tested on an Android device or emulator.

## 7. Result
The SQLite CRUD database experiment was implemented with full local persistence and verified with `flutter analyze` (zero errors). Runtime testing on an Android device/emulator was not available in this environment.
