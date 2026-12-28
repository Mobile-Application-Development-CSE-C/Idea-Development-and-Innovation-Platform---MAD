# Experiment 2 – Layout Managers and Event Listeners

## 1. Experiment Title
Implementation of Responsive Layout Managers and Interactive Event Listeners in Flutter (IdeaSphere Core Screens).

## 2. Aim
To demonstrate Flutter layout widgets (`Row`, `Column`, `ListView`, `Wrap`, `Container`, `Card`, `Stack`, `Expanded`, `SingleChildScrollView`) and interactive event listeners (`onPressed`, `onTap`, `onChanged`, `onSelected`, form submission, and modal sheets) across the IdeaSphere mobile screens.

## 3. Algorithm
1. Build reusable UI cards (`IdeaCard`, `ProjectCard`, `StatCard`) using nested `Row`, `Column`, `Wrap`, and `Expanded` layout widgets.
2. Construct the `DashboardScreen`, `ExploreScreen`, `MyProjectsScreen`, and detail/creation screens using scrollable containers (`ListView`, `SingleChildScrollView`).
3. Attach event listeners to buttons, chips, text inputs, list tiles, and cards:
   - Category filter chips (`onSelected`) to dynamically filter displayed content.
   - Search fields (`onChanged`) to update visible results.
   - Like, bookmark, and join-request actions (`onPressed` / `onTap`) updating UI state.
   - Form validation and modal bottom sheets (`JoinRequestModal`) for user input events.
4. Style all layouts consistently using `AppTheme.lightTheme`.

## 4. Software Requirements
- Flutter SDK `3.50.2` (Dart `^3.14.2`)
- Android Studio / Visual Studio Code
- Android Emulator or Physical Android Device (optional for runtime testing)
- Packages:
  - `material_ui: ^1.12.0`
  - `cupertino_icons: ^1.0.8`

## 5. Program / Implementation Details
- `lib/screens/`:
  - `dashboard_screen.dart` – Home dashboard with stats cards, quick actions, and idea feed.
  - `explore_screen.dart` – Search and category filter chips layout.
  - `idea_details_screen.dart` & `create_idea_screen.dart` – Detailed view and idea creation form.
  - `my_projects_screen.dart`, `project_details_screen.dart`, `create_project_screen.dart` – Project layouts and interactions.
  - `collaborators_screen.dart`, `join_requests_screen.dart`, `messages_screen.dart`, `notifications_screen.dart` – Collaboration views with list layouts and tap events.
- `lib/widgets/`:
  - `idea_card.dart`, `project_card.dart`, `stat_card.dart`, `join_request_modal.dart` – Reusable responsive card and modal components.
- `lib/models/`:
  - `idea_model.dart`, `project_model.dart`, `join_request_model.dart`, `social_models.dart`, `user_model.dart`.
- `lib/theme/app_theme.dart` – Shared Material 3 visual theme.

## 6. Output
- Responsive multi-screen mobile UI built with Flutter layout managers.
- Interactive event handling for taps, filtering, search, forms, likes, bookmarks, and modals.
- Genuine screenshots will be added to `Screenshots/` once captured on an Android device or emulator.

## 7. Result
The Layout Managers and Event Listeners experiment was successfully organized using IdeaSphere's reusable widgets, screens, and Material 3 theme.
