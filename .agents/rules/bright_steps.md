---
trigger: always_on
---

# Bright Steps — Project Architecture & Engineering Rules

## 1. Project Context & Domain Model
Bright Steps is a Flutter application backed by an ASP.NET Core (`.NET`) REST API that helps children and parents find doctors, complete assessments, and practice communication skills through games.

### User Roles & Core Capabilities
- **Parent**:
  - Register, sign in, and reset password (Forgot Password -> OTP Verification -> Reset Password).
  - Create and edit child profiles (full name, date of birth, gender, avatar).
  - Browse doctors filtered by speciality, view doctor details (location, phone number, brief, specialities, ratings/reviews), and book appointments.
  - Submit doctor ratings with an optional review message.
- **Doctor**:
  - Register, sign in, and reset password.
  - Manage profile: clinic/practice location, contact phone number for parents, brief bio, and **multiple specialities** (one doctor can have 1..N specialities).
  - View ratings and review messages from parents and children.
  - Assign/provide children assessments.
- **Child** (accessed via child profile):
  - Access the **Games** screen.
  - Access **Children Assessment** assigned by the doctor.
  - Contribute to doctor ratings (with optional message).

---

## 2. Current Codebase Baseline (What Exists Today)
Respect and reuse existing foundations before introducing new files:
- **Theme & Styling** (`lib/config/theme/`): `ThemeManager.light` (Material 3, `Cairo` font family via `FontConstants`), `StylesManager`, `FontManager`.
- **Core Resources** (`lib/core/resources/`):
  - `ColorsManager`: brand palette (`navy`, `blue`, `sky`, `cyan`, `paleBlue`, `border`, `ink`, `muted`, etc.).
  - `StringsManager`: centralized UI strings (keep new user-facing strings here; avoid hardcoded strings in widgets).
  - `AssetsManager`: centralized asset paths under `assets/images/` and `assets/icons/`.
  - `Routes` & `RouteGenerator` (`routes_manager.dart`): named routing with `MaterialPageRoute`.
- **Networking** (`lib/core/api/`):
  - `ApiManager`: `Dio` singleton initialized in `main.dart` (`ApiManager.init()`).
  - `EndPoints`: currently points to `.NET` backend (`/api/Auth/register`, `/api/Auth/login`).
- **Local Caching** (`lib/core/prefs_manager/prefs_manager.dart`):
  - `PrefsManager`: `SharedPreferences` wrapper initialized in `main.dart` (`PrefsManager.init()`). Currently stores onboarding state and parent user fields (`parentId`, `fullName`, `email`, `phone`).
- **Validations** (`lib/core/validations/`): `Validations` and `PasswordCriteriaValidations`.
- **Shared Widgets** (`lib/core/widgets/`): `CustomPrimaryButton`, `CustomTextField`, `AuthOrDivider`.
- **Existing Features** (`lib/features/`):
  - `splash`, `onboarding`, `auth` (`login_screen`, `register_screen`, `forget_password`, `widgets`), `kids_profile`, `main_layout` (`home`, `tips`, `faq`, `more`).
  - Note: Existing `auth` services (`login_service.dart`, `register_service.dart`) and `lib/models/` are early prototypes coupled directly to screens and parent-only fields (`parentId`). New features and refactors must follow Clean Architecture below.

---

## 3. Clean Architecture & Directory Conventions
Every feature under `lib/features/<feature_name>/` must be structured into three layers:

```text
lib/features/<feature_name>/
├── data/
│   ├── data_sources/        # Remote (Dio via ApiManager) & Local (PrefsManager) data sources
│   ├── models/              # DTOs / API response & request models (fromJson / toJson), extending or mapping to entities
│   └── repositories/        # Repository implementations (catch DioException / exceptions -> return Failures/Either or typed Result)
├── domain/
│   ├── entities/            # Pure Dart business objects (no Flutter or Dio imports)
│   ├── repositories/        # Abstract repository contracts
│   └── use_cases/           # Single-responsibility use cases (call() method)
└── presentation/
    ├── cubit/ (or bloc/ / provider/)  # Feature state management
    ├── <screen_name>/
    │   └── <screen_name>.dart         # One screen per directory & file (matches AGENTS.md)
    └── widgets/                       # Feature-specific reusable widgets
```

### Architecture Rules
1. **Dependency Rule**: `presentation` -> `domain` <- `data`. `domain` must remain pure Dart (no `package:flutter/...`, no `dio`, no `shared_preferences`).
2. **One Screen Per File**: Always place each screen in its own folder and file (`<screen_name>/<screen_name>.dart`). Never combine multiple screens in one file.
3. **Reuse Existing Core**:
   - Place cross-feature widgets in `lib/core/widgets/`.
   - Keep theme/styles in `lib/config/theme/` (existing location) and colors/strings/assets/routes in `lib/core/resources/`.
   - Keep shared validators in `lib/core/validations/`.
4. **Role-Aware Auth & Session**:
   - Do not hardcode `parentId`-only assumptions in new auth/session models. Support role discrimination (`Parent` vs `Doctor`), auth tokens (`Bearer`), and role-specific IDs in `PrefsManager` and auth entities.

---

## 4. State Management (`provider` & `bloc`/`cubit`)
Choose the right tool for the use case:
- **Use `flutter_bloc` (`Cubit` / `Bloc`)** for feature business logic, async API calls, multi-step flows (Auth, Forgot Password/OTP, Doctor registration & search, Appointments, Child Profiles, Assessments, Ratings), and complex form/screen states (`Initial`, `Loading`, `Success`, `Error`).
- **Use `provider` (`ChangeNotifier`)** for lightweight, shared UI/app-level state or simple reactive state (e.g., navigation/tab index, role/session state, filter selections, or lightweight UI toggles) where event/state classes would be overkill.
- **No direct API calls in `Widget` / `State` classes**: Screens must dispatch actions to a `Cubit`/`Bloc` or `Provider`, never call `ApiManager` or `Service` directly from `build()` or button handlers.

---

## 5. Responsiveness (`flutter_screenutil_plus`)
- Use `flutter_screenutil_plus` for all new and refactored UI sizing.
- Initialize `ScreenUtilInit` at the root in `BrightStepsApp` (`lib/main.dart`) wrapping `MaterialApp` with the design size.
- Use responsive extensions (`.w`, `.h`, `.r`, `.sp`) for widths, heights, padding/margins, border radii, and font sizes instead of raw hardcoded pixel values.
- Avoid fixed-height overflows on small screens: wrap scrollable forms/screens in `SingleChildScrollView` + `SafeArea`.

---

## 6. Networking (`dio`) & `.NET` Backend Integration
- All HTTP requests must go through `ApiManager` (`lib/core/api/api_manager.dart`) and endpoints defined in `EndPoints` (`lib/core/api/end_points.dart`).
- Support all required HTTP verbs (`GET`, `POST`, `PUT`, `PATCH`, `DELETE`) in `ApiManager`, passing per-request headers via `Options(headers: ...)` rather than mutating shared `dio.options.headers` globally.
- Always handle `DioException` (network timeouts, 4xx validation errors, 401 unauthorized, 5xx server errors) in the `data` layer and map them to user-friendly error messages/failures before reaching `presentation`.
- Align request/response DTOs with the `.NET` backend JSON contract (e.g., `statusCode`, `message`, bearer JWT token, and list fields such as `specialities` for doctors).

---

## 7. Caching (`shared_preferences`)
- All local key-value persistence must go through `PrefsManager` (`lib/core/prefs_manager/prefs_manager.dart`).
- Never access `SharedPreferences.getInstance()` directly inside features.
- Store onboarding completion, auth token, user role (`parent` / `doctor`), user profile summary, and active selected child ID cleanly with explicit key constants and clear/logout methods.

---

## 8. Design Reference (Figma)
- **Source of Truth**: [Bright Steps Figma Design](https://www.figma.com/design/uqMQCrHDwkoWd8XtDZDdDv/Untitled--Copy-?node-id=0-1&p=f&t=QXdIafERa7E9ZuJ0-0) (`fileKey: uqMQCrHDwkoWd8XtDZDdDv`, `node-id: 0-1`).
- Match all new screens, components, spacing, typography, and colors against the Figma frames before implementing.
- When implementing from Figma, inspect the target frame via the Figma MCP (`figma-design-to-code` skill + `get_design_context` / `get_screenshot`), align `ScreenUtilInit.designSize` with the Figma frame dimensions, and map design tokens to `ColorsManager`, `StylesManager`, and `ThemeManager` rather than hardcoding values.

---

## 9. Code Quality & Verification
- Follow `analysis_options.yaml` (`flutter_lints`). Run `flutter analyze` after code changes.
- Keep `StringsManager`, `ColorsManager`, `AssetsManager`, and `Routes` as the single sources of truth for UI constants.
- Never duplicate API parsing, validation, or widget boilerplate across features.
