---
trigger: always_on
---

# Bright Steps — Project Architecture & Engineering Rules

## 1. Project Context & Domain Model
Bright Steps is a Flutter application backed by an ASP.NET Core (`.NET`) REST API that helps children and parents find doctors, complete assessments, and practice communication skills through games.

### User Roles & Core Capabilities
- **Parent**:
  - Register, sign in (with Remember Me + JWT auto-login to `SelectChildScreen`), sign out, and reset password (Forgot Password -> 6-digit OTP Verification -> Reset Password).
  - Create, view, edit, switch between, and delete child profiles (full name, date of birth, gender, integer `avatarId` `1..6`). Deleting the last child routes back to `KidsProfileScreen`.
  - Browse doctors filtered by speciality and governorate, view doctor details (location with Google Maps launch, direct phone call, bio, specialities, ratings/reviews), and book appointments.
  - Submit doctor ratings with an optional review message.
- **Doctor**:
  - Register, sign in, and reset password (`/api/Auth/doctor/register`, `/api/Auth/doctor/login`).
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
- **Theme & Styling** (`lib/config/theme/`): `ThemeManager.light` (Material 3, `Cairo` font family via `FontConstants`, scaled with `flutter_screenutil_plus`), `StylesManager`, `FontManager`.
- **Core Resources** (`lib/core/resources/`):
  - `ColorsManager`: exact Figma brand palette (`navy` `#183671`, `blue` `#3478F6`, `sky` `#49A2BD`, `cyan` `#06A0C0`, `paleBlue` `#DEEDFA`, plus `figma*` surface/card tokens `#C2DFF6`, `#DCF1F6`, `#FEF8EA`, `#EDF3FE`, `#BDDDE7`, `#69B2EC`).
  - `StringsManager`: centralized UI strings (keep new user-facing strings here; avoid hardcoded strings in widgets).
  - `AssetsManager`: centralized asset paths under `assets/images/` and `assets/icons/`, plus `avatarId` (`1..6` / `avatar_1..avatar_6`) mapping helpers.
  - `Routes` & `RouteGenerator` (`routes_manager.dart`): named routing with `MaterialPageRoute` and typed argument forwarding.
- **Networking & Error Handling** (`lib/core/api/`, `lib/core/errors/`):
  - `ApiManager`: `Dio` singleton initialized in `main.dart` (`ApiManager.init()`), supporting `GET`, `POST`, `PUT`, `DELETE` with per-request `Options(headers: ...)` and automatic `Authorization: Bearer <token>` injection from `PrefsManager.getToken()`.
  - `EndPoints`: currently points to `.NET` backend (`https://73rn50v5-5241.uks1.devtunnels.ms`) with Auth and Children endpoints.
  - `AppException` (`lib/core/errors/app_exceptions.dart`): centralized typed exceptions and `AppException.fromError(e)` mapping `DioException` and `.NET` error payloads (`message`, `error`, ProblemDetails `title`/`errors`) to clean user-facing messages.
- **Local Caching** (`lib/core/prefs_manager/prefs_manager.dart`):
  - `PrefsManager`: `SharedPreferences` wrapper initialized in `main.dart` (`PrefsManager.init()`). Stores onboarding state, `REMEMBER_ME`, JWT `token` (with in-memory fallback when Remember Me is unchecked and JWT `exp` validation via `isTokenValid()`), parent user fields, active selected child summary, and per-child avatar cache (`CHILD_AVATAR_<childId>`).
- **Validations** (`lib/core/validations/`): `Validations` and `PasswordCriteriaValidations`.
- **Shared Widgets** (`lib/core/widgets/`): `CustomPrimaryButton`, `CustomTextField`, `AuthOrDivider`.
- **Existing Features** (`lib/features/`):
  - `splash` (with Remember Me auto-login), `onboarding`, `auth` (`login_screen`, `register_screen`, `forget_password`, `widgets`), `kids_profile` (`kids_profile_screen`, `children_list_screen`, `select_child_screen`, `widgets`), `doctors` (`doctors_screen`, `doctor_details_screen`, `doctor_reviews_screen` + `widgets/write_review_sheet.dart`, `available_appointments_screen`, `appointment_booked_screen` — UI + mock data with `url_launcher` for Maps/Phone), `main_layout` (`home`, `tips`, `faq`, `more` with Switch Child Profile & Sign Out).
  - Note: Existing `auth` and `kids_profile` services are pre-Clean-Architecture services. When migrating to Clean Architecture or building new backend-backed features, follow Section 3 below.

---

## 3. Clean Architecture & Directory Conventions
When applying Clean Architecture to a feature under `lib/features/<feature_name>/`, structure it into three layers:

```text
lib/features/<feature_name>/
├── data/
│   ├── data_sources/        # Remote (Dio via ApiManager) & Local (PrefsManager) data sources
│   ├── models/              # DTOs / API response & request models (fromJson / toJson), extending or mapping to entities
│   └── repositories/        # Repository implementations (catch errors via AppException -> return Failures/Result)
├── domain/
│   ├── entities/            # Pure Dart business objects (no Flutter or Dio imports)
│   ├── repositories/        # Abstract repository contracts
│   └── use_cases/           # Single-responsibility use cases (call() method)
└── presentation/
    ├── cubit/ (or bloc/ / provider/)  # Feature state management
    ├── <screen_name>/
    │   ├── <screen_name>.dart         # One screen per directory & file (matches AGENTS.md)
    │   └── widgets/                   # Screen-specific extracted widgets/sheets
    └── widgets/                       # Feature-specific reusable widgets
```

### Architecture Rules
1. **Dependency Rule**: `presentation` -> `domain` <- `data`. `domain` must remain pure Dart (no `package:flutter/...`, no `dio`, no `shared_preferences`).
2. **One Screen & One Main Widget Per File**: Always place each screen in its own folder and file (`<screen_name>/<screen_name>.dart`). If a screen needs helper widgets, sheets, or dialogs as separate `Widget` classes, place them in a `widgets/` subdirectory—never combine multiple widget classes in a screen file.
3. **Reuse Existing Core**:
   - Place cross-feature widgets in `lib/core/widgets/`.
   - Keep theme/styles in `lib/config/theme/` and colors/strings/assets/routes in `lib/core/resources/`.
   - Keep shared validators in `lib/core/validations/` and error mapping in `lib/core/errors/app_exceptions.dart`.
4. **Role-Aware Auth & Session**:
   - Support role discrimination (`Parent` vs `Doctor`), JWT Bearer auth tokens, and role-specific IDs in `PrefsManager` and auth models.

---

## 4. State Management (`provider` & `bloc`/`cubit`)
Choose the right tool for the use case when adopting state management:
- **Use `flutter_bloc` (`Cubit` / `Bloc`)** for feature business logic, async API calls, multi-step flows (Auth, Forgot Password/OTP, Doctor registration & search, Appointments, Child Profiles, Assessments, Ratings), and complex form/screen states (`Initial`, `Loading`, `Success`, `Error`).
- **Use `provider` (`ChangeNotifier`)** for lightweight, shared UI/app-level state or simple reactive state (e.g., navigation/tab index, role/session state, filter selections, or lightweight UI toggles) where event/state classes would be overkill.
- **No direct API calls in `Widget` / `State` classes** once a feature is migrated to Clean Architecture.

---

## 5. Responsiveness (`flutter_screenutil_plus`)
- Use `flutter_screenutil_plus` across the entire app.
- Always call `await ScreenUtilPlus.ensureScreenSize();` in `main()` before `runApp(...)` and wrap `MaterialApp` in `ScreenUtilPlusInit` with `designSize: const Size(452, 958)`, `minTextAdapt: true`, and `splitScreenMode: true`.
- Guard widgets with strict positive-dimension assertions (e.g., `CupertinoActivityIndicator` `radius > 0.0`) against `0.0` on cold-start frames.
- Use responsive extensions (`.w`, `.h`, `.r`, `.sp`) for widths, heights, padding/margins, border radii, and font sizes instead of raw hardcoded pixel values.
- Avoid fixed-height overflows on small screens: wrap scrollable forms/screens in `SingleChildScrollView` + `SafeArea`, and use `Flexible`/`ConstrainedBox` for large illustrations.

---

## 6. Networking (`dio`) & `.NET` Backend Integration
- All HTTP requests must go through `ApiManager` (`lib/core/api/api_manager.dart`) and endpoints defined in `EndPoints` (`lib/core/api/end_points.dart`).
- Pass per-request headers via `Options(headers: ...)` (with automatic Bearer token attachment from `PrefsManager.getToken()`); never mutate shared `dio.options.headers` globally.
- Always map `DioException` and unexpected errors through `AppException.fromError(e)` before reaching `presentation`.
- Align request/response DTOs with the `.NET` backend JSON contract (e.g., `avatarId` as `int`, `birthDate` as `YYYY-MM-DD`, `childId` included in `PUT /api/Children/{id}`, HTTP status fallback when `statusCode` is omitted from JSON).

---

## 7. Caching (`shared_preferences`)
- All local key-value persistence must go through `PrefsManager` (`lib/core/prefs_manager/prefs_manager.dart`).
- Never access `SharedPreferences.getInstance()` directly inside features.
- Store onboarding completion, Remember Me flag, JWT token, user role/profile summary, active selected child, and per-child avatar cache cleanly with explicit key constants and `clearUserData()` / `clearChildData()` methods.

---

## 8. Design Reference (Figma)
- **Source of Truth**: [Bright Steps Figma Design](https://www.figma.com/design/qtfVwTyA4yKNqrxqReaTIS/Untitled--Copy-?node-id=0-1&p=f&t=Kp2WzIeA9VsOZU2C-0) (`fileKey: qtfVwTyA4yKNqrxqReaTIS`, `node-id: 0-1`, frame size `452 × 958`).
- Match all new screens, components, spacing, typography (`15.sp`–`40.sp` on `452 × 958`), radii, and colors against the Figma frames before implementing.
- When implementing from Figma, inspect the target frame via the Figma MCP (`figma-design-to-code` skill + `get_design_context` / `get_screenshot`), download static assets into `assets/images/` with descriptive snake_case names, and map design tokens to `ColorsManager`, `StylesManager`, and `ThemeManager`.

---

## 9. Code Quality & Verification
- Follow `analysis_options.yaml` (`flutter_lints`). Run `flutter analyze` and `flutter test` after code changes.
- Keep Dart source files free of unnecessary code comments unless explicitly requested.
- Keep `StringsManager`, `ColorsManager`, `AssetsManager`, and `Routes` as the single sources of truth for UI constants.
- Never duplicate API parsing, error handling, validation, or widget boilerplate across features.
