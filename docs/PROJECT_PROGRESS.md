# Campus LMS — Project Progress

This document is the authoritative record of completed development steps, verified test outcomes, architecture decisions, and current repository status.

---

## Repository Baseline
- **Foundation Commit**: `988c022` (`chore: establish Campus LMS project foundation`)
- **Environment**:
  - Git: 2.54.0
  - Java: OpenJDK 21.0.12.1 LTS
  - Flutter: 3.47.6 / Dart 3.13.5
  - Android SDK: 36.0.0 (Platform android-36 / android-37.0)
  - PostgreSQL: 18.6

---

## Development Progress Log

### Phase 0: Project Setup & Readiness Verification
- **Status**: Completed & Approved
- **Summary**: Inspected governance documents (`AGENTS.md`, `docs/PRD_ENGINEERING_READY.md`, `docs/DECISION_LEDGER.md`, `.agents/`). Confirmed zero secrets, clean working tree, and confirmed login identifiers (Student ID, Teacher ID, Admin email).

### Phase 1, Step 1.1: Initialize Minimal Project Skeletons
- **Status**: Completed & Approved
- **Summary**:
  - Created minimal Spring Boot 3.3.5 backend skeleton with Maven Wrapper (`backend/`).
  - Created minimal Flutter Android frontend skeleton (`frontend/`).
  - Added baseline context load test and Flutter smoke test. No database, auth, or UI logic.
- **Verification**:
  - Backend context test: PASSED (`CampusLmsApplicationTests.contextLoads()`).
  - Frontend smoke test: PASSED (`widget_test.dart`).

### Phase 1, Step 1.2: Independent Build Verification & Health Checks
- **Status**: Completed (Pending Human Review)
- **Summary**:
  - Added minimal `HealthController` exposing `GET /api/health` returning `{"status":"UP"}`.
  - Added `HealthControllerTest` verifying HTTP 200 and JSON payload.
  - Verified live backend startup and verified `curl http://localhost:8080/api/health` returns HTTP 200 `{"status":"UP"}`. Stopped backend process cleanly.
  - Verified `flutter test` passes.
  - Verified `flutter build apk --debug` builds successfully with Android SDK 36.
- **Files Created / Modified**:
  - `backend/src/main/java/com/campuslms/common/controller/HealthController.java`: Minimal health check controller.
  - `backend/src/test/java/com/campuslms/common/controller/HealthControllerTest.java`: WebMvc test for health check.
  - `docs/PROJECT_PROGRESS.md`: Project progress tracker.
  - `frontend/android/app/build.gradle.kts`: Preserved standard Flutter template configuration (`ndkVersion = flutter.ndkVersion`).
- **Commands Executed & Verified Results**:
  1. `cmd.exe /c "cd backend && mvnw.cmd clean test"`
     - Result: `BUILD SUCCESS` (Tests run: 2, Failures: 0, Errors: 0, Skipped: 0 in 14.7s).
  2. `curl.exe -i -s "http://localhost:8080/api/health"` (while backend running)
     - Result: `HTTP/1.1 200 OK`, `Content-Type: application/json`, body: `{"status":"UP"}`.
  3. `flutter test` (in `frontend/`)
     - Result: `00:00 +1: All tests passed!`.
  4. `flutter build apk --debug` (in `frontend/`)
     - Result: `√ Built build\app\outputs\flutter-apk\app-debug.apk` (Exit code: 0).
     - Generated Artifact: `frontend/build/app/outputs/flutter-apk/app-debug.apk` (150,488,292 bytes).
- **Diagnostics & Resolved Issues during Step 1.2**:
  - During initial Android build, Android Gradle Plugin required NDK 28.2.13676358 and Android Platform 36. The Android SDK package installer resolved and installed both components into `C:\Users\sabih\AppData\Local\Android\Sdk\ndk\28.2.13676358` and `platforms\android-36`.
  - An intermediate file-lock issue on `frontend/build` (caused by external Windows process scanning) was resolved by cleaning the build directory. Subsequent debug APK build completed with exit code 0.
- **Git Status Summary**:
  ```text
  On branch master
  Untracked files:
    backend/
    docs/PROJECT_PROGRESS.md
    frontend/
  ```
  No committed, reset, or discarded changes. Build artifacts (`backend/target/` and `frontend/build/`) are strictly excluded by their respective `.gitignore` files.

### UI Phase 1, Step 1.1: Login Screen Implementation & Visual Fidelity
- **Status**: Completed (Pending Human Review)
- **Summary**:
  - Implemented standalone `LoginScreen` matching the approved Figma reference screenshot (`media_1791627980622.png`).
  - Extracted authentic MET logo emblem (`frontend/assets/images/met_logo.png`, 42×42 px with transparent corner masking) directly from reference screenshot.
  - Implemented exact palette: canvas `#F4F6F8`, surface `#FFFFFF` (20px border radius, 1px `#E2E8F0` border), brand crimson `#A61B25`, slate text `#1E293B`, and error banner `#FEF2F2`.
  - Implemented independent, controllable credentials alert banner (`"Incorrect ID or password. Please try again."`) with interactive dismiss (`✕`).
  - Implemented field-level required validation (*"College ID is required"*, *"Password is required"*) without triggering the credentials alert banner.
  - Implemented interactive password obscure toggle and "Keep me signed in" checkbox.
  - Wire `LoginScreen` to `frontend/lib/main.dart`.
- **Files Created / Modified**:
  - `frontend/assets/images/met_logo.png`: Cropped and alpha-masked MET logo asset.
  - `frontend/pubspec.yaml`: Declared `assets/images/met_logo.png`.
  - `frontend/lib/src/features/auth/login_screen.dart`: Self-contained Login Screen UI widget and local state.
  - `frontend/lib/main.dart`: Configured `LoginScreen` as home screen.
  - `frontend/test/widget_test.dart`: 5 comprehensive widget tests verifying rendering, inputs, toggles, banner dismiss, and empty-field validation.
- **Commands Executed & Verified Results**:
  1. `flutter test` (in `frontend/`)
     - Result: `00:02 +5: All tests passed!` (Exit code: 0).
  2. `flutter analyze` (in `frontend/`)
     - Result: `No issues found!` (Exit code: 0).
  3. `cmd.exe /c "cd backend && mvnw.cmd test"`
     - Result: `BUILD SUCCESS` (Tests run: 2, Failures: 0, Errors: 0, Skipped: 0 in 9.5s).

### Diagnostics & Maintenance: Windows Reparse Point Repair & Android Build Verification
- **Status**: Completed & Verified
- **Summary**:
  - Diagnosed Windows filesystem reparse point issue (`0x9000201A` ProjFS / Cloud Files filter attribute `525344` / Mode `-a---l`) causing Gradle `:app:generateDebugResources` to fail with `Cannot snapshot ... not a regular file`.
  - Safely backed up 12 affected Android scaffold and resource files byte-for-byte to `frontend/repair-backups/reparse_repair_20261010_172534/` and verified SHA-256 checksums before replacement.
  - Recreated all 12 files in-place with exact original bytes, stripping the reparse point flag (attribute restored to `524320` / Mode `-a----`) and verified SHA-256 match.
  - Relocated stray backup file (`launch_background.xml.backup`) out of `android/app/src/main/res/drawable/` to `repair-backups/` after verifying SHA-256, resolving AAPT2 resource merger requirement.
  - Preserved `lib/`, `test/`, `assets/`, `pubspec.yaml`, backend code, and all project configurations without modifications.
- **Files Repaired**:
  - `frontend/android/app/src/main/res/mipmap-hdpi/ic_launcher.png`
  - `frontend/android/app/src/main/res/mipmap-mdpi/ic_launcher.png`
  - `frontend/android/app/src/main/res/mipmap-xhdpi/ic_launcher.png`
  - `frontend/android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png`
  - `frontend/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png`
  - `frontend/android/app/src/main/res/values/styles.xml`
  - `frontend/android/app/src/main/res/values-night/styles.xml`
  - `frontend/android/app/src/main/AndroidManifest.xml`
  - `frontend/android/app/src/debug/AndroidManifest.xml`
  - `frontend/android/app/src/profile/AndroidManifest.xml`
  - `frontend/android/app/src/main/kotlin/com/campuslms/frontend/MainActivity.kt`
  - `frontend/android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java`
- **Commands Executed & Verified Results**:
  1. `flutter pub get` (in `frontend/`)
     - Result: `Exit code: 0` (`Got dependencies!`).
  2. `flutter analyze` (in `frontend/`)
     - Result: `Exit code: 0` (`No issues found! (ran in 12.5s)`).
  3. `flutter test` (in `frontend/`)
     - Result: `Exit code: 0` (`00:02 +5: All tests passed!`).
  4. `flutter build apk --debug` (in `frontend/`)
     - Result: `Exit code: 0` (`√ Built build\app\outputs\flutter-apk\app-debug.apk` in 49.9s).
     - Generated Artifact: `frontend/build/app/outputs/flutter-apk/app-debug.apk` (150,504,610 bytes).

### UI Phase 1, Step 1.1: Login Screen Visual Refinement
- **Status**: Completed & Verified (Awaiting Human Review)
- **Summary**:
  - Refined `LoginScreen` ([login_screen.dart](file:///C:/Users/sabih/Desktop/CampusLMS/frontend/lib/src/features/auth/login_screen.dart)) against authoritative visual reference `docs/ui-references/login-screen.png`.
  - Set top app bar header background to solid white (`#FFFFFF`) with existing subtle bottom divider line.
  - Increased main form card border radius from 20 px to 24 px.
  - Increased input-field and invalid-credentials-banner border radii from 10 px to 12 px.
  - Updated input field border color from `#CBD5E1` to soft slate `#E2E8F0`.
  - Increased wordmark-to-card vertical spacing from 20 px to 26 px.
  - Increased heading-to-subtitle vertical spacing from 4 px to 6 px.
  - Preserved all widget keys, interactions, password visibility toggle, empty-field validations, banner dismiss logic, and widget tests.
- **Files Modified**:
  - `frontend/lib/src/features/auth/login_screen.dart`: Visual styling refinements.
- **Commands Executed & Verified Results**:
  1. `flutter analyze` (in `frontend/`)
     - Result: `Exit code: 0` (`No issues found! (ran in 15.6s)`).
  2. `flutter test` (in `frontend/`)
     - Result: `Exit code: 0` (`00:02 +5: All tests passed!`).
  3. `flutter build apk --debug` (in `frontend/`)
     - Result: `Exit code: 0` (`√ Built build\app\outputs\flutter-apk\app-debug.apk` in 27.4s).
     - Generated Artifact: `frontend/build/app/outputs/flutter-apk/app-debug.apk` (190,604,141 bytes).

### UI Phase 1, Step 1.2A: Forgot Password Screen Implementation
- **Status**: Completed & Verified (Awaiting Human Review)
- **Summary**:
  - Implemented standalone `ForgotPasswordScreen` ([forgot_password_screen.dart](file:///C:/Users/sabih/Desktop/CampusLMS/frontend/lib/src/features/auth/forgot_password_screen.dart)) matching the approved reference (`docs/ui-references/forgot-password.png`).
  - Preserved approved `LoginScreen` and its 5 existing widget tests intact.
  - Implemented solid white top app bar header (`#FFFFFF`) with "Back to sign in" navigation action and red square MET emblem (`assets/images/met_logo.png`).
  - Implemented main form card container (white background, 24px border radius, 1px `#E2E8F0` border, soft elevation shadow).
  - Implemented circular email icon badge (`#EBF0F7`, 48×48 px circle, `Icons.email_outlined` in slate navy `#1E293B`).
  - Implemented "Forgot password?" headline (24px bold) and subtitle ("Enter your college email to receive a verification code.").
  - Implemented "College email" input field (12px border radius, `#E2E8F0` border, email icon prefix, institutional email placeholder) and helper text ("Must use your registered institutional email.").
  - Implemented field-level required and format validation ("College email is required", "Please enter a valid email address") without premature triggers, clearing error on typing.
  - Implemented primary "Send code →" action button (brand crimson `#A61B25`, 52px height, 12px border radius).
  - Implemented bottom footer link outside the card ("Remember password? Sign in").
  - Connected navigation route from `LoginScreen`'s "Forgot password?" link to `ForgotPasswordScreen` in `frontend/lib/main.dart`.
  - Added 3 comprehensive widget tests covering rendering, empty/invalid validation, error clearing, submission callbacks, and back navigation.
- **Files Created / Modified**:
  - `frontend/lib/src/features/auth/forgot_password_screen.dart`: New self-contained Forgot Password screen.
  - `frontend/lib/main.dart`: Wired `onForgotPassword` route from LoginScreen to ForgotPasswordScreen.
  - `frontend/test/widget_test.dart`: Added ForgotPasswordScreen test suite (total 8 tests passing).
- **Commands Executed & Verified Results**:
  1. `flutter analyze` (in `frontend/`)
     - Result: `Exit code: 0` (`No issues found! (ran in 12.7s)`).
  2. `flutter test` (in `frontend/`)
     - Result: `Exit code: 0` (`00:03 +8: All tests passed!`).
  3. `flutter build apk --debug` (in `frontend/`)
     - Result: `Exit code: 0` (`√ Built build\app\outputs\flutter-apk\app-debug.apk` in 27.6s).
     - Generated Artifact: `frontend/build/app/outputs/flutter-apk/app-debug.apk` (190,604,141 bytes).

### UI Phase 1, Step 1.2B: OTP Verification Screen Implementation
- **Status**: Completed & Verified (Awaiting Human Review)
- **Summary**:
  - Implemented standalone `OtpVerificationScreen` ([otp_verification_screen.dart](file:///C:/Users/sabih/Desktop/CampusLMS/frontend/lib/src/features/auth/otp_verification_screen.dart)) matching the approved reference (`docs/ui-references/otp-verification.png`).
  - Preserved approved `LoginScreen`, `ForgotPasswordScreen`, and all 8 prior widget tests intact.
  - Implemented solid white top app bar header (`#FFFFFF`) with back arrow, red square MET emblem (`assets/images/met_logo.png`), "OTP Verification" title, and user profile avatar icon badge (`#EDF2F7`).
  - Implemented `< STEP 2 OF 4` progress action row navigating back.
  - Implemented main verification card container (white background, 24px border radius, 1px `#E2E8F0` border, soft elevation shadow).
  - Implemented composite verification badge: circular email icon badge (`#EBF0F7`, 56×56 px) with dark slate navy lock badge overlay (`#1E293B`, 20×20 px, white lock icon).
  - Implemented headline "Verify email" (24px bold) and subtitle ("Enter the 6–digit code sent to" with dynamically masked email `m••••••@college.edu`).
  - Implemented six numeric OTP input cells (44×54 px, 12px border radius, `#E2E8F0` inactive border, `#2563EB` active focus border, `#DC2626` error border).
  - Implemented auto-focus traversal, backspace cell navigation, multi-digit paste support, and clear inline validation feedback ("Please enter the complete 6-digit verification code").
  - Implemented lifecycle-safe resend countdown timer starting at `00:00` (resend action enabled only when countdown is zero and callback is provided, with proper cancellation on disposal).
  - Implemented primary "Verify & Continue →" action button (brand crimson `#A61B25`, 52px height, 12px border radius).
  - Connected forward navigation from `ForgotPasswordScreen` to `OtpVerificationScreen` in `frontend/lib/main.dart`.
  - Added 6 focused widget tests covering rendering, incomplete code validation, 6-digit entry, paste support, resend timer interaction, and back navigation (total 14 tests passing).
- **Files Created / Modified**:
  - `frontend/lib/src/features/auth/otp_verification_screen.dart`: New self-contained OTP verification screen.
  - `frontend/lib/main.dart`: Wired `onSendCode` from ForgotPasswordScreen to OtpVerificationScreen.
  - `frontend/test/widget_test.dart`: Added OtpVerificationScreen test suite (total 14 tests passing).
- **Commands Executed & Verified Results**:
  1. `flutter analyze` (in `frontend/`)
     - Result: `Exit code: 0` (`No issues found! (ran in 12.1s)`).
  2. `flutter test` (in `frontend/`)
     - Result: `Exit code: 0` (`00:04 +14: All tests passed!`).
  3. `flutter build apk --debug` (in `frontend/`)
     - Result: `Exit code: 0` (`√ Built build\app\outputs\flutter-apk\app-debug.apk` in 26.0s).
     - Generated Artifact: `frontend/build/app/outputs/flutter-apk/app-debug.apk` (190,604,141 bytes).

### UI Phase 1, Step 1.2C: Reset Password Screen Implementation
- **Status**: Completed & Verified (Awaiting Human Review)
- **Summary**:
  - Implemented standalone `ResetPasswordScreen` ([reset_password_screen.dart](file:///C:/Users/sabih/Desktop/CampusLMS/frontend/lib/src/features/auth/reset_password_screen.dart)) matching the approved reference (`docs/ui-references/reset-password.png`).
  - Preserved approved `LoginScreen`, `ForgotPasswordScreen`, `OtpVerificationScreen`, and all 14 prior widget tests intact.
  - Implemented solid white top app bar header (`#FFFFFF`) with back arrow, red square MET emblem (`assets/images/met_logo.png`), "Reset Password" title, and user profile avatar icon badge (`#EDF2F7`).
  - Implemented canvas-level circular lock reset icon badge (`#EBF0F7`, 56×56 px, `Icons.lock_reset` in dark slate navy `#1E293B`).
  - Implemented canvas-level headline "Create new password" (24px bold) and subtitle ("Choose a strong password to secure your\nacademic account.").
  - Implemented main form card container (white background, 24px border radius, 1px `#E2E8F0` border, soft elevation shadow).
  - Implemented "NEW PASSWORD" header row with dynamic strength indicator (Weak in `#EF4444`, Fair in `#F59E0B`, Strong in `#059669`).
  - Implemented New Password text field (12px border radius, `#E2E8F0` border, key icon prefix, hint text "Enter new password", and independent visibility toggle button).
  - Implemented 3-segment reactive strength bar (filled segments colored corresponding to strength level).
  - Implemented "PASSWORD REQUIREMENTS" checklist chips (`8+ characters`, `1 number`, `1 symbol`) with interactive state badges (`check_circle_outline` in `#059669` / `#DCFCE7` when met, `circle_outlined` in `#94A3B8` / `#F1F5F9` when unmet).
  - Implemented "CONFIRM PASSWORD" field (12px border radius, lock icon prefix, hint text "Confirm new password", and independent visibility toggle button).
  - Implemented real-time password matching feedback banner (`✓ Passwords match` in `#059669` or `✕ Passwords do not match` in `#DC2626`).
  - Implemented field-level required and validation feedback ("New password is required", "Password does not meet all requirements", "Please confirm your password", "Passwords do not match").
  - Implemented primary "Reset password" action button (brand crimson `#A61B25`, 52px height, 12px border radius).
  - Connected forward navigation in `frontend/lib/main.dart` from `OtpVerificationScreen` to `ResetPasswordScreen` (explicitly noted as UI preview only; does not claim backend verified authentication).
  - Added 6 focused widget tests covering rendering, independent obscure toggles, dynamic strength and checklist updates, password matching feedback, validation on submit, submission callback, and back navigation (total 20 tests passing).
- **Files Created / Modified**:
  - `frontend/lib/src/features/auth/reset_password_screen.dart`: New self-contained Reset Password screen.
  - `frontend/lib/main.dart`: Wired `onVerifyCode` from OtpVerificationScreen to ResetPasswordScreen.
  - `frontend/test/widget_test.dart`: Added ResetPasswordScreen test suite (total 20 tests passing).
- **Commands Executed & Verified Results**:
  1. `flutter analyze` (in `frontend/`)
     - Result: `Exit code: 0` (`No issues found! (ran in 12.1s)`).
  2. `flutter test` (in `frontend/`)
     - Result: `Exit code: 0` (`00:06 +20: All tests passed!`).
  3. `flutter build apk --debug` (in `frontend/`)
     - Result: `Exit code: 0` (`√ Built build\app\outputs\flutter-apk\app-debug.apk` in 27.7s).
     - Generated Artifact: `frontend/build/app/outputs/flutter-apk/app-debug.apk` (190,608,237 bytes).

### UI Phase 1, Step 1.2B Follow-up Fix: OTP Resend Countdown & Timer Lifecycle
- **Status**: Completed & Verified
- **Summary**:
  - Updated `OtpVerificationScreen` default `initialCountdownSeconds` from `0` to `60` so the screen begins with a 60-second countdown (`01:00`).
  - Enforced that "Resend code" remains disabled while the countdown is active (`canResend = false`).
  - Enabled "Resend code" when countdown reaches `00:00` only if an `onResendCode` callback is provided.
  - Configured resend button tap to invoke `onResendCode` and restart the countdown to 60s, while safely cancelling any active timer before starting anew.
  - Ensured safe timer disposal in `dispose()` to prevent memory leaks or dangling timers.
  - Updated `frontend/lib/main.dart` with an explicit UI-preview `onResendCode` callback (clearly commented as preview-only, without claiming an OTP was sent or connecting to the backend).
  - Updated `widget_test.dart` to verify default `01:00` rendering, deterministic countdown tick progression, disabled/enabled states, countdown restart, and null-callback behavior (total 21 tests passing).
- **Files Created / Modified**:
  - `frontend/lib/src/features/auth/otp_verification_screen.dart`: Updated default countdown, restart logic, and timer management.
  - `frontend/lib/main.dart`: Wired `onResendCode` preview callback.
  - `frontend/test/widget_test.dart`: Updated OtpVerificationScreen tests (total 21 tests passing).
- **Commands Executed & Verified Results**:
  1. `flutter analyze` (in `frontend/`)
     - Result: `Exit code: 0` (`No issues found! (ran in 14.2s)`).
  2. `flutter test` (in `frontend/`)
     - Result: `Exit code: 0` (`00:06 +21: All tests passed!`).
  3. `flutter build apk --debug` (in `frontend/`)
     - Result: `Exit code: 0` (`√ Built build\app\outputs\flutter-apk\app-debug.apk` in 29.2s).
     - Generated Artifact: `frontend/build/app/outputs/flutter-apk/app-debug.apk` (190,608,237 bytes).

### UI Phase 1, Step 1.2D: Password Reset Success Screen Implementation
- **Status**: Completed & Verified (Awaiting Human Review)
- **Summary**:
  - Implemented standalone `PasswordResetSuccessScreen` ([password_reset_success_screen.dart](file:///C:/Users/sabih/Desktop/CampusLMS/frontend/lib/src/features/auth/password_reset_success_screen.dart)) matching the approved reference (`docs/ui-references/password-reset-success.png`).
  - Preserved approved `LoginScreen`, `ForgotPasswordScreen`, `OtpVerificationScreen`, `ResetPasswordScreen`, and all 21 prior widget tests intact.
  - Implemented solid white top app bar header (`#FFFFFF`) with back arrow, red square MET emblem (`assets/images/met_logo.png`), "Password Reset Success" title, and user profile avatar icon badge (`#EDF2F7`).
  - Implemented clean, direct canvas layout (`#F4F6F8`) matching reference.
  - Implemented double circle success check badge (outer circle 80×80 px in `#EBF0F7` with subtle `#DDE5F0` border; inner circle 38×38 px in `#1E293B` with white checkmark `Icons.check`).
  - Implemented headline "Password reset" (24px bold `#1E293B`) and subtitle "Your password has been updated." (`#64748B`).
  - Implemented primary "Back to sign in →" button (brand crimson `#A61B25`, 52px height, 12px border radius).
  - Connected preview flow navigation in `frontend/lib/main.dart` from `ResetPasswordScreen` to `PasswordResetSuccessScreen` (explicitly noted as UI preview only; does not claim backend password modification).
  - Configured both header back and "Back to sign in" button to pop back to `LoginScreen` (`Navigator.of(context).popUntil((route) => route.isFirst)`) without creating duplicate routes.
  - Added 3 focused widget tests covering rendering, action button navigation callback, and header back button navigation callback (total 24 tests passing).
- **Files Created / Modified**:
  - `frontend/lib/src/features/auth/password_reset_success_screen.dart`: New self-contained Password Reset Success screen.
  - `frontend/lib/main.dart`: Wired `onResetPassword` from ResetPasswordScreen to PasswordResetSuccessScreen.
  - `frontend/test/widget_test.dart`: Added PasswordResetSuccessScreen test suite (total 24 tests passing).
- **Commands Executed & Verified Results**:
  1. `flutter analyze` (in `frontend/`)
     - Result: `Exit code: 0` (`No issues found! (ran in 14.8s)`).
  2. `flutter test` (in `frontend/`)
     - Result: `Exit code: 0` (`00:07 +24: All tests passed!`).
  3. `flutter build apk --debug` (in `frontend/`)
     - Result: `Exit code: 0` (`√ Built build\app\outputs\flutter-apk\app-debug.apk` in 27.5s).
     - Generated Artifact: `frontend/build/app/outputs/flutter-apk/app-debug.apk` (190,608,237 bytes).

### Phase 2, Step 2.2: Database Configuration Foundation
- **Status**: Completed & Verified
- **Summary**:
  - Added `spring-boot-starter-data-jpa`, `postgresql` (runtime scope), `flyway-core`, and `flyway-database-postgresql` to `backend/pom.xml` using version management from `spring-boot-starter-parent` 3.3.5.
  - Configured `backend/src/main/resources/application.yml` with environment-variable-backed datasource URL, username, and password (`SPRING_DATASOURCE_URL`, `SPRING_DATASOURCE_USERNAME`, `SPRING_DATASOURCE_PASSWORD`).
  - Set Hibernate schema handling to `validate`, disabled Open Session in View (`open-in-view: false`), and disabled SQL logging.
  - Configured Flyway properties (`locations: classpath:db/migration`, `baseline-on-migrate: false`) with execution explicitly disabled (`enabled: false`) so no tables or schemas are created in this step.
  - Created `backend/src/test/resources/application.yml` excluding live datasource autoconfiguration so ordinary tests remain independent of local PostgreSQL credentials.
  - Created root-level `.gitignore` protecting `.env`, `.env.*`, `*.local`, and local secret files at the repository root without altering existing ignore rules.
- **Files Created / Modified**:
  - `backend/pom.xml`: Added database dependencies.
  - `backend/src/main/resources/application.yml`: Configured parameterized datasource, JPA, and disabled Flyway.
  - `backend/src/test/resources/application.yml`: Test configuration isolating tests from live database connection requirements.
  - `.gitignore`: Root-level ignore file for secrets and local environment files.
- **Commands Executed & Verified Results**:
  1. `cmd.exe /c "cd backend && mvnw.cmd clean test"`
     - Result: `BUILD SUCCESS` (Tests run: 2, Failures: 0, Errors: 0, Skipped: 0 in 24.5s).

### Phase 2, Step 2.3: PostgreSQL Connectivity Verification
- **Status**: Completed & Verified
- **Summary**:
  - Inspected backend configuration for PostgreSQL connectivity to `campuslms_dev`.
  - Identified required environment variables: `SPRING_DATASOURCE_URL` (default: `jdbc:postgresql://localhost:5432/campuslms_dev`), `SPRING_DATASOURCE_USERNAME` (default: `postgres`), and `SPRING_DATASOURCE_PASSWORD`.
  - Verified local PostgreSQL service running and accepting connections on port 5432.
  - Verified that Spring Boot running application successfully initialized HikariCP connection pool against `campuslms_dev`.
  - Successfully executed strictly read-only query `SELECT current_database(), version();` using the active datasource configuration without exposing credentials.
  - Verified live database name: `campuslms_dev`.
  - Verified live PostgreSQL version: `PostgreSQL 18.6 on x86_64-windows, compiled by msvc-19.44.35229, 64-bit`.
  - Maintained Flyway disabled (`enabled: false`, `baseline-on-migrate: false`); no tables, schemas, roles, or data were created or altered.
  - Removed all temporary diagnostic code cleanly; verified clean working tree.
  - Automated backend test suite executed and verified passing (`BUILD SUCCESS`, 2/2 tests passing).
- **Commands Executed & Verified Results**:
  1. `pg_isready`: `:5432 - accepting connections` (Exit code: 0).
  2. Spring Boot application health check (`GET http://localhost:8080/api/health`): `{"status":"UP"}`.
  3. Safe read-only diagnostic query `SELECT current_database(), version();`:
     - Database Name: `campuslms_dev`
     - Version: `PostgreSQL 18.6 on x86_64-windows, compiled by msvc-19.44.35229, 64-bit`
  4. `.\mvnw.cmd test` (in `backend/`): `BUILD SUCCESS` (Tests run: 2, Failures: 0, Errors: 0, Skipped: 0 in 15.8s).

### Phase 2, Step 2.4B: Approved Decision Reconciliation
- **Status**: Completed & Verified
- **Summary**:
  - Reconciled open branding and architectural questions across project governance documentation.
  - Formally recorded confirmed decisions in `docs/DECISION_LEDGER.md`, `docs/PRD_ENGINEERING_READY.md`, and `.agents/memories/campus-lms-context.md`.
  - Confirmed official institute branding: **MET Institute of Management** (preserving existing approved emblem and UI assets).
  - Confirmed internal relational primary keys: `BIGINT GENERATED ALWAYS AS IDENTITY`.
  - Confirmed student division: nullable (`VARCHAR(10) NULL`, future-ready).
  - Confirmed assignment files: private local filesystem storage (`backend/uploads/assignments/`) accessed exclusively via authenticated/authorized endpoints for MVP.
  - Confirmed attendance marking: initial marking within 24 hours of scheduled lecture; correction window within 7 days with teacher identity and timestamp audit trail.
  - Confirmed login identifiers: dual identifier support (Students log in via Student ID, Teachers via Employee ID, Administrators via college email) through a single shared login interface with backend account/role resolution and global identifier uniqueness.
  - Confirmed academic terms: separate academic-term entity connecting a semester within an academic year to maintain historical enrollment and attendance associations.
  - Removed resolved items from open-decision lists; maintained clean separation of remaining open decisions.
  - Verified no changes to backend/frontend code, dependencies, SQL, database state, or Git tracking.

---

### Phase 2, Step 2.5 Stage A: Disposable Test Database Safeguards & Migration Setup
- **Status**: Completed & Verified (Stage A verification succeeded in terminal; Stage B pending)
- **Summary**:
  - Inspected current Git status and verified clean state across all tracked and untracked assets; preserved all user work.
  - Authored defensive PowerShell management script `backend/scripts/manage-test-db.ps1` configured with strict multi-layer assertions:
    - Connects strictly through the `postgres` maintenance database (`-d postgres`).
    - Verifies the connected database is `postgres` before executing commands.
    - Asserts target database is strictly `campuslms_test`.
    - Verifies development database `campuslms_dev` is present and strictly protected (never dropped, altered, or targeted).
    - Terminates active connections exclusively on `campuslms_test`.
    - Checks exit codes with `$ErrorActionPreference = "Stop"`.
    - Bridges `$env:SPRING_DATASOURCE_PASSWORD` safely to `$env:PGPASSWORD` without hardcoding or echoing secrets.
    - Uses non-interactive `-w` flag preventing CLI hangs when credentials are missing.
  - Authored `backend/src/test/resources/application-test.yml` explicitly binding the `test` profile to `campuslms_test`, enabling Flyway only for the test profile (`enabled: true`), while Flyway remains disabled in the development profile (`application.yml`).
  - Executed defensive test script verification (`manage-test-db.ps1 -Action verify`) with credentials in PowerShell:
    - `[ASSERTION 1 PASSED]` Verified connected database is `postgres`.
    - `[ASSERTION 2 PASSED]` Protected development database `campuslms_dev` confirmed present and safe.
    - `[STATUS]` Test database `campuslms_test` does not exist yet (clean baseline ready for Stage B).
  - Executed backend test suite (`.\mvnw.cmd test`): `BUILD SUCCESS` (Tests run: 2, Failures: 0, Errors: 0, Skipped: 0 in 15.5s).
  - Maintained zero changes to V1 migrations, JPA entities, domain services, or Git tracking.
- **Files Created / Modified**:
  - `backend/scripts/manage-test-db.ps1`: Defensive PowerShell test database management script.
  - `backend/src/test/resources/application-test.yml`: Spring Boot test profile configuration bound to `campuslms_test`.
  - `docs/PROJECT_PROGRESS.md`: Recorded Stage A completion and confirmed terminal verification results.
- **Commands Executed & Verified Results**:
  1. `git status`: Verified working tree status and preserved all untracked and modified files cleanly.
  2. `pg_isready`: `:5432 - accepting connections` (Exit code: 0).
  3. `powershell -ExecutionPolicy Bypass -File .\backend\scripts\manage-test-db.ps1 -Action verify`:
     - Result: `[ASSERTION 1 PASSED]` Connected database is `postgres`.
     - Result: `[ASSERTION 2 PASSED]` Protected database `campuslms_dev` confirmed present and safe.
     - Result: `[STATUS]` Test database `campuslms_test` does not exist yet (clean baseline).
  4. `.\mvnw.cmd test` (in `backend/`):
     - Result: `BUILD SUCCESS` (Tests run: 2, Failures: 0, Errors: 0, Skipped: 0 in 15.5s).

---

### Phase 2, Step 2.5 Stage B: V1 Baseline Schema Migration & Migration Verification Tests
- **Status**: Completed & Verified
- **Summary**:
  - Rechecked Git status and preserved all untracked and modified files without resetting, discarding, or committing.
  - Successfully initialized disposable test database `campuslms_test` using `manage-test-db.ps1 -Action recreate` via authenticated terminal session with verified safety assertions (connected to `postgres`, `campuslms_dev` protected).
  - Authored authoritative baseline migration `backend/src/main/resources/db/migration/V1__baseline_schema.sql`:
    - Defined all 24 application tables with `BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY`.
    - Enabled `btree_gist` extension for schedule exclusion constraints.
    - Defined GiST exclusion constraints on `timetable_entries` preventing room and teacher double-booking (`ex_timetable_room_no_overlap`, `ex_timetable_teacher_no_overlap`).
    - Enforced 20 MB max file size check constraints on submissions and history (`CHECK (file_size_bytes > 0 AND file_size_bytes <= 20971520)`).
    - Implemented database triggers: `trg_sync_user_email_to_login_identifiers` (with multi-row self-repair and rollback), `trg_validate_enrollment_integrity` (term and program consistency check), `trg_validate_lecture_session_teacher` (teacher assignment check), and `trg_enforce_attendance_correction_window` (7-day correction limit in `Asia/Kolkata`).
  - Authored `backend/src/test/java/com/campuslms/migration/FlywayMigrationVerificationTest.java` with strict `@BeforeEach` safety assertion confirming connected catalog is `campuslms_test`.
  - Executed migration verification test suite:
    - Target Database: `campuslms_test` (PostgreSQL 18.6).
    - Flyway applied version 1 (`1 - baseline schema`) successfully in 1.281s.
    - All 6 tests (MIGR-01 through MIGR-06) passed cleanly with 0 failures, 0 errors, 0 skipped in 11.01s (`BUILD SUCCESS`).
  - Confirmed development database `campuslms_dev` was never targeted, connected, or modified. Flyway remains disabled in `application.yml`.
  - Maintained zero changes to JPA entities, domain services, or Git tracking.
- **Files Created / Modified**:
  - `backend/src/main/resources/db/migration/V1__baseline_schema.sql`: Authoritative 24-table Flyway migration script.
  - `backend/src/test/java/com/campuslms/migration/FlywayMigrationVerificationTest.java`: Migration verification test suite (MIGR-01 to MIGR-06).
  - `docs/PROJECT_PROGRESS.md`: Recorded Stage B completion and verified results.
- **Commands Executed & Verified Results**:
  1. `git status`: Verified working tree status and preserved all user work.
  2. `manage-test-db.ps1 -Action recreate`:
     - Result: `[ASSERTION 1 PASSED]` Connected database is `postgres`.
     - Result: `[ASSERTION 2 PASSED]` Protected database `campuslms_dev` confirmed present and safe.
     - Result: `[SUCCESS]` Fresh isolated test database `campuslms_test` created.
  3. `.\mvnw.cmd test "-Dtest=FlywayMigrationVerificationTest" "-Dspring.profiles.active=test"` (in `backend/`):
     - Result: `BUILD SUCCESS` (Tests run: 6, Failures: 0, Errors: 0, Skipped: 0 in 11.01s).
     - Verified: Applied `V1__baseline_schema.sql` to `campuslms_test`.

---

### Phase 2, Step 2.5 Stage C: JPA Entities and Hibernate Schema Validation
- **Status**: Completed & Verified
- **Summary**:
  - Rechecked Git status and confirmed all modified, added, and untracked files preserved.
  - Authored JPA domain entity classes corresponding to all 24 baseline tables in `backend/src/main/java/com/campuslms/entity/`:
    - `Role`, `User`, `LoginIdentifier`, `PasswordResetOtp`
    - `Department`, `Program`, `AcademicYear`, `Semester`, `AcademicTerm`
    - `StudentProfile`, `TeacherProfile`
    - `Course`, `CourseOffering`, `CourseTeacher`, `Enrollment`
    - `TimetableEntry` (with generated stored columns `startMinute` and `endMinute` marked `insertable=false, updatable=false`)
    - `LectureSession`
    - `AttendanceRecord` (with `@Version Long version` for optimistic concurrency control)
    - `AttendanceAuditLog`
    - `Assignment`
    - `AssignmentSubmission` (with `@Version Long version` for optimistic concurrency control)
    - `AssignmentSubmissionHistory`
    - `Announcement`
    - `CampusEvent`
  - Mapped relational primary keys as `Long id` with `@GeneratedValue(strategy = GenerationType.IDENTITY)`.
  - Mapped foreign keys using `@ManyToOne(fetch = FetchType.LAZY) @JoinColumn`.
  - Authored `backend/src/test/java/com/campuslms/schema/HibernateSchemaValidationTest.java` configuring `spring.jpa.hibernate.ddl-auto: validate` against `campuslms_test`.
  - Compiled backend classes: `.\mvnw.cmd test-compile` passed (`BUILD SUCCESS`, 26 main classes + 4 test classes in 7.82s).
  - Executed Hibernate schema validation test suite in authenticated terminal:
    - Command: `.\mvnw.cmd test "-Dtest=HibernateSchemaValidationTest" "-Dspring.profiles.active=test"`
    - Target Database: `campuslms_test` (PostgreSQL 18.6).
    - Result: `BUILD SUCCESS` (Tests run: 1, Failures: 0, Errors: 0, Skipped: 0 in 10.19s).
    - Metamodel Verified: All 24 entities successfully validated by Hibernate against PostgreSQL test schema with 0 mapping errors and 0 validation mismatches.
  - Confirmed development database `campuslms_dev` was never modified or connected. Migration `V1__baseline_schema.sql` was not modified.
  - Maintained zero changes to domain services, repositories, controllers, or Git tracking.
- **Files Created / Modified**:
  - `backend/src/main/java/com/campuslms/entity/*.java`: 24 JPA entity classes.
  - `backend/src/test/java/com/campuslms/schema/HibernateSchemaValidationTest.java`: Hibernate schema validation test class.
  - `docs/PROJECT_PROGRESS.md`: Recorded Stage C completion and verified results.
- **Commands Executed & Verified Results**:
  1. `git status -u`: Detailed working tree inspection; preserved all files.
  2. `.\mvnw.cmd test-compile`: `BUILD SUCCESS` (Compiled 26 source files + 4 test files in 7.82s).
  3. `.\mvnw.cmd test "-Dtest=HibernateSchemaValidationTest" "-Dspring.profiles.active=test"` (in `backend/`):
     - Result: `BUILD SUCCESS` (Tests run: 1, Failures: 0, Errors: 0, Skipped: 0 in 10.19s).
     - Verified: Hibernate `ddl-auto: validate` validated 24/24 entities against `campuslms_test`.

---

### Phase 2, Step 2.6: Frontend Batch 1 — Student Dashboard & Shared Navigation
- **Status**: Completed & Verified
- **Summary**:
  - Implemented centralized design system tokens:
    - `frontend/lib/src/core/theme/app_colors.dart`: Standardized Crimson brand tokens (`#A61B25`, `#7A1C1C`), status tokens (Green `#16A34A`, Amber `#D97706`, Red `#DC2626`), and slate card styling.
    - `frontend/lib/src/core/theme/app_typography.dart`: Defined typography hierarchy matching visual design specs.
  - Implemented reusable shared UI components in `frontend/lib/src/shared/widgets/`:
    - `AppCard`: Standardized card with 16px radius, border, and optional left accent line.
    - `PillBadge`: Status and roll chips supporting customized background/border/dot colors.
    - `CircularProgressRing`: Custom painter rendering the 85% attendance gauge.
    - `SectionHeader`: Header row with title, optional inline badge, and action links (`Details →`, `View All`).
  - Implemented Student Dashboard Domain & Mock Data:
    - `frontend/lib/src/features/dashboard/models/student_dashboard_data.dart`: Clean domain models separated from presentation widgets (`StudentProfileData`, `LectureScheduleItem`, `AttendanceOverviewData`, `AssignmentSummaryData`, `NoticeData`, `RecentActivityItem`). Includes explicit sample mock data for laptop demonstration.
  - Implemented Student Dashboard Screen (`frontend/lib/src/features/dashboard/student_dashboard_screen.dart`):
    - Faithfully matches `docs/ui-references/student-dashboard.png`.
    - Features: Greeting header with `Roll #24` pill, 4 Quick Action cards (`Courses`, `Attendance`, `Tasks`, `Materials`), Today's Schedule (Ongoing `NOW` with timer and accent, Upcoming `NEXT` with lab pill, Completed with checkmark), Attendance overview (85% ring, Good Standing, safe sessions, Subject Watchlist alert box highlighting `Entrepreneurship • 65%` in warning state per Rule §5), Assignments card with `Due Tomorrow` badge and Submit action, Institutional notice banner in dark slate, and Recent Activity list.
  - Implemented Persistent Student Navigation Shell (`frontend/lib/src/features/navigation/student_navigation_shell.dart`):
    - Top App Bar with MET logo emblem, Campus LMS wordmark, Search button, Notifications button with unread dot, and Student Avatar with maroon ring.
    - Bottom Navigation Bar with `Home`, `Courses`, `Events`, `Profile` tabs using `IndexedStack`.
    - In Batch 1, only the `Home` tab is active, while other tabs display non-destructive sprint status placeholder views.
  - Non-Breaking Auth & Entrypoint Wiring:
    - Added optional `onSignIn` callback to `LoginScreen` (`frontend/lib/src/features/auth/login_screen.dart`).
    - Wired `onSignIn` in `frontend/lib/main.dart` to navigate into `StudentNavigationShell`, preserving all 5 auth screens and their 24 widget tests with 0 regressions.
- **Files Created / Modified**:
  - `frontend/lib/src/core/theme/app_colors.dart` (created)
  - `frontend/lib/src/core/theme/app_typography.dart` (created)
  - `frontend/lib/src/shared/widgets/app_card.dart` (created)
  - `frontend/lib/src/shared/widgets/pill_badge.dart` (created)
  - `frontend/lib/src/shared/widgets/circular_progress_ring.dart` (created)
  - `frontend/lib/src/shared/widgets/section_header.dart` (created)
  - `frontend/lib/src/features/dashboard/models/student_dashboard_data.dart` (created)
  - `frontend/lib/src/features/dashboard/student_dashboard_screen.dart` (created)
  - `frontend/lib/src/features/navigation/student_navigation_shell.dart` (created)
  - `frontend/lib/src/features/auth/login_screen.dart` (modified - added optional `onSignIn`)
  - `frontend/lib/main.dart` (modified - wired `onSignIn` to shell)
  - `frontend/test/features/dashboard/student_dashboard_test.dart` (created)
  - `docs/PROJECT_PROGRESS.md` (updated)
- **Commands Executed & Verified Results**:
  1. `flutter analyze`: `No issues found! (ran in 11.1s)` (Exit code: 0).
  2. `flutter test`: `00:07 +32: All tests passed!` (Exit code: 0, 32 passed, 0 failed across auth & dashboard test suites).
  3. `flutter build apk --debug`: `√ Built build\app\outputs\flutter-apk\app-debug.apk in 53.1s` (Exit code: 0).

---

### Phase 2, Step 2.6.1: Student Dashboard Scroll Behavior Polish
- **Status**: Completed & Verified
- **Summary**:
  - Investigated excessive stretch overscroll effect observed on Android emulator.
  - Root cause: Flutter's Material 3 Android 12+ default `StretchingOverscrollIndicator` applied to `SingleChildScrollView`.
  - Fix: Configured `SingleChildScrollView` with `physics: const ClampingScrollPhysics()` and wrapped with `ScrollConfiguration(behavior: ScrollConfiguration.of(context).copyWith(overscroll: false))` in `frontend/lib/src/features/dashboard/student_dashboard_screen.dart`.
  - Maintained 100% of existing UI, layout, spacing, cards, typography, and fixed bottom navigation bar.
  - Added focused test in `frontend/test/features/dashboard/student_dashboard_test.dart` asserting `ClampingScrollPhysics` and `ScrollConfiguration` wrappers.
- **Files Modified**:
  - `frontend/lib/src/features/dashboard/student_dashboard_screen.dart`
  - `frontend/test/features/dashboard/student_dashboard_test.dart`
  - `docs/PROJECT_PROGRESS.md`
- **Commands Executed & Verified Results**:
  1. `flutter analyze`: `No issues found! (ran in 11.1s)` (Exit code: 0).
  2. `flutter test`: `00:07 +33: All tests passed!` (Exit code: 0, 33 passed, 0 failed across auth & dashboard test suites).

---

### Phase 2, Step 2.7: Frontend Batch 2 — My Courses & Course Overview
- **Status**: Completed & Verified
- **Summary**:
  - Implemented centralized `AppScrollBehavior` in `frontend/lib/src/core/theme/app_scroll_behavior.dart`:
    - Inherits `MaterialScrollBehavior`, configures `ClampingScrollPhysics()`, and suppresses `StretchingOverscrollIndicator` app-wide.
    - Wired into `MaterialApp(scrollBehavior: const AppScrollBehavior())` in `frontend/lib/main.dart`.
  - Implemented student course domain models in `frontend/lib/src/features/courses/models/course_models.dart`:
    - `CourseEnrollment`: course code, title, term name, primary teacher, credits, conducted lectures, planned lectures, demonstration data flag.
    - `CourseUnit`: unit number, title, description, planned lectures.
    - `CourseDetail`: enrollment, syllabus overview, units list, demonstration data flag.
  - Implemented `CoursesRepository` interface & `MockCoursesRepository` in `frontend/lib/src/features/courses/repositories/courses_repository.dart`:
    - Clearly marked all unverified course, faculty, credit, lecture, and syllabus details as demonstration fixtures.
    - Injected student ID support: returns distinct courses for `student-saniya` (BCA Semester V) vs. `student-aarav` (B.Tech CSE Semester III), empty list for `student-empty`, and simulated failure for `student-error`.
  - Implemented `MyCoursesScreen` in `frontend/lib/src/features/courses/my_courses_screen.dart`:
    - Handles loading, error (with retry button), empty (with refresh button), and success states.
    - Preserves scroll position using `PageStorageKey('student_my_courses_list')`.
    - Tapping course cards navigates into `CourseOverviewScreen`.
  - Implemented `CourseOverviewScreen` in `frontend/lib/src/features/courses/course_overview_screen.dart`:
    - Hero card with course code, term pill, title, instructor chip, and demo fixture badge.
    - Academic metrics row (Credits, Units, Conducted Lectures).
    - Course overview syllabus card.
    - Units list rendering Unit Number, title, description, and planned lecture counts.
    - Deferred resources row for Study Materials & Assignments clearly labeled as Batch 3 scope.
    - Back button navigates back to `MyCoursesScreen`.
  - Integrated into `StudentNavigationShell`:
    - Replaced placeholder at Tab 1 (`Courses`) with `MyCoursesScreen`.
    - Wired Dashboard `Courses` quick action to switch navigation shell tab to `Courses`.
    - Injectable `currentStudentId` and `coursesRepository` supported on shell and `main.dart`.
  - Preserved fixed bottom navigation, existing dashboard, all 5 authentication screens, and their tests.
- **Files Created / Modified**:
  - `frontend/lib/src/core/theme/app_scroll_behavior.dart` (created)
  - `frontend/lib/src/features/courses/models/course_models.dart` (created)
  - `frontend/lib/src/features/courses/repositories/courses_repository.dart` (created)
  - `frontend/lib/src/features/courses/my_courses_screen.dart` (created)
  - `frontend/lib/src/features/courses/course_overview_screen.dart` (created)
  - `frontend/lib/src/features/navigation/student_navigation_shell.dart` (modified)
  - `frontend/lib/main.dart` (modified)
  - `frontend/test/core/theme/app_scroll_behavior_test.dart` (created)
  - `frontend/test/features/courses/my_courses_screen_test.dart` (created)
  - `frontend/test/features/courses/course_overview_screen_test.dart` (created)
  - `frontend/test/features/dashboard/student_dashboard_test.dart` (modified)
  - `docs/PROJECT_PROGRESS.md` (updated)
- **Commands Executed & Verified Results**:
  1. `flutter analyze`: `No issues found! (ran in 9.3s)` (Exit code: 0).
  2. `flutter test`: `00:08 +46: All tests passed!` (Exit code: 0, 46 passed, 0 failed across all 5 test suites).
  3. `flutter build apk --debug`: `√ Built build\app\outputs\flutter-apk\app-debug.apk in 33.5s` (Exit code: 0).

---

### Phase 2, Step 2.8: Frontend Batch 3 — Unit View, Study Materials List & Material Detail
- **Status**: Completed & Verified
- **Summary**:
  - Implemented study material models in `frontend/lib/src/features/materials/models/study_material_models.dart`:
    - Strict compliance with permitted formats: PDF, PPT, PPTX, and DOCX (DOC strictly excluded per project rule).
    - Web links categorized as a distinct resource type (`MaterialResourceType.link`).
    - Full metadata support: `id`, `courseOfferingId`, `unitNumber`, `title`, `fileName`, `description`, `resourceType`, `fileSize`, `uploadDate`, `uploaderName`, `resourceUrl`, and `isDemonstrationData`.
  - Implemented repository contract & mock fixtures in `frontend/lib/src/features/materials/repositories/study_materials_repository.dart`:
    - `StudyMaterialsRepository` interface: `getMaterialsForCourse`, `getMaterialsForUnit`, and `getMaterialDetails`.
    - `MockStudyMaterialsRepository` providing course offering and unit-specific fixtures (`offering-mj302` for UI/UX Design and `offering-cs304p` for Mobile Application Development).
    - All mock data explicitly labeled as demonstration fixtures; unverified dates, file sizes, and descriptions marked accordingly.
  - Implemented `UnitViewScreen` in `frontend/lib/src/features/courses/unit_view_screen.dart`:
    - Unit hero banner with unit number, planned lectures, course title, instructor name, and demo fixture badge.
    - Syllabus Breakdown card displaying full unit description.
    - Attached Unit Materials section showing filtered materials for the selected unit with resource-specific icons and colors.
    - "Browse All Materials for Unit X" action button navigating to `StudyMaterialsListScreen` with pre-selected unit filter.
    - Material card tap navigates to `MaterialDetailScreen`.
  - Implemented `StudyMaterialsListScreen` in `frontend/lib/src/features/materials/study_materials_list_screen.dart`:
    - Filterable material list with horizontal unit filter chip carousel (`All Units`, `Unit 1`, `Unit 2`, etc.).
    - Robust state handling: loading spinner, empty state (with contextual messaging), and error state with retry button.
    - Material cards show unit badge, title, file size, uploader, format badge, and left accent border.
    - Material card tap navigates to `MaterialDetailScreen`.
  - Implemented `MaterialDetailScreen` in `frontend/lib/src/features/materials/material_detail_screen.dart`:
    - Material hero card with resource title, format badge, unit number, and demo fixture badge.
    - Comprehensive metadata grid: File Format, File Size, Uploaded Date, Uploader Name.
    - Faculty Notes & Instructions card.
    - Download / Link action button triggering a simulated dialog with non-destructive disclaimer (no real file downloads, cloud storage, or backend calls claimed).
  - Integrated course navigation in `frontend/lib/src/features/courses/course_overview_screen.dart`:
    - Tapping unit cards navigates to `UnitViewScreen` with unit, offering ID, and instructor context.
    - Tapping the "Study Materials" resource chip navigates to `StudyMaterialsListScreen`.
    - Preserved back navigation across all screen hierarchies.
    - Inherits global `AppScrollBehavior` app-wide, maintaining non-stretching overscroll behavior.
  - Test suites created and verified:
    - `frontend/test/features/courses/unit_view_screen_test.dart`: 5 tests passing (hero, lecture count, faculty, syllabus, attached materials, navigation to detail, browse all, and back button).
    - `frontend/test/features/materials/study_materials_list_screen_test.dart`: 7 tests passing (header, initial list, unit filter chips, preselected filter, empty state, error retry, navigation to detail, and back button).
    - `frontend/test/features/materials/material_detail_screen_test.dart`: 4 tests passing (metadata grid, simulated download dialog with demo disclaimer, link handling, and back button).
    - `frontend/test/features/courses/course_overview_screen_test.dart`: Added tests for unit card and study materials navigation (total 6 tests passing).
    - All previous tests across Auth, Dashboard, Scroll Behavior, and Courses preserved intact (64 tests total).
- **Files Created / Modified**:
  - `frontend/lib/src/features/materials/models/study_material_models.dart` (created)
  - `frontend/lib/src/features/materials/repositories/study_materials_repository.dart` (created)
  - `frontend/lib/src/features/materials/study_materials_list_screen.dart` (created)
  - `frontend/lib/src/features/materials/material_detail_screen.dart` (created)
  - `frontend/lib/src/features/courses/unit_view_screen.dart` (created)
  - `frontend/lib/src/features/courses/course_overview_screen.dart` (modified)
  - `frontend/test/features/courses/unit_view_screen_test.dart` (created)
  - `frontend/test/features/materials/study_materials_list_screen_test.dart` (created)
  - `frontend/test/features/materials/material_detail_screen_test.dart` (created)
  - `frontend/test/features/courses/course_overview_screen_test.dart` (modified)
  - `docs/PROJECT_PROGRESS.md` (updated)
- **Commands Executed & Verified Results**:
  1. `flutter analyze`: `No issues found! (ran in 9.3s)` (Exit code: 0).
  2. `flutter test`: `00:10 +64: All tests passed!` (Exit code: 0, 64 passed, 0 failed across 7 test suites).
  3. `flutter build apk --debug`: `√ Built build\app\outputs\flutter-apk\app-debug.apk in 27.3s` (Exit code: 0).

---

### Phase 2, Step 2.8 Follow-up Fix: Home Dashboard Study Materials & Activity Navigation
- **Status**: Completed & Verified
- **Summary**:
  - Investigated dashboard Study Materials interactions:
    - `quick_action_materials` quick action pill was unhandled in `StudentNavigationShell`.
    - Recent Activity items in `StudentDashboardScreen` lacked tap handling and material metadata.
  - Implemented Safeguard 1 (General Materials Quick Action):
    - Queries the current student's enrolled courses from `CoursesRepository`.
    - If 1 course is enrolled: directly opens `StudyMaterialsListScreen` scoped to that course.
    - If multiple courses are enrolled: displays a modal bottom sheet allowing the student to select which course to view materials for (`Select Course for Materials`).
    - If 0 courses are enrolled: displays a safe fallback message (`No enrolled courses found for this student.`) without opening arbitrary hardcoded courses.
  - Implemented Safeguard 2 (Recent Activity Material Deep-link):
    - Added `materialId`, `courseOfferingId`, `courseCode`, and `courseTitle` to `RecentActivityItem`.
    - Linked `Unit 4 - Micro-interactions.pdf` activity to existing mock material `mat-uiux-u4-1`.
    - Tapping material activity resolves the material through `StudyMaterialsRepository.getMaterialDetails`.
    - Navigates to `MaterialDetailScreen` upon resolution, or displays a safe user message if unresolved without crashing.
    - Non-material activity items (such as `Java Lab Practical 2`) remain safe and non-interactive.
  - Preserved dashboard styling, fixed bottom navigation bar, and clamping overscroll behavior.
  - Added 6 focused tests in `frontend/test/features/dashboard/student_dashboard_test.dart` covering multi-course selection, single-course navigation, empty-course fallback, recent material navigation, non-material safety, and missing-material fallback.
- **Files Modified**:
  - `frontend/lib/src/features/dashboard/models/student_dashboard_data.dart`
  - `frontend/lib/src/features/dashboard/student_dashboard_screen.dart`
  - `frontend/lib/src/features/navigation/student_navigation_shell.dart`
  - `frontend/test/features/dashboard/student_dashboard_test.dart`
  - `docs/PROJECT_PROGRESS.md`
- **Commands Executed & Verified Results**:
  1. `flutter analyze`: `No issues found! (ran in 8.4s)` (Exit code: 0).
  2. `flutter test`: `00:09 +70: All tests passed!` (Exit code: 0, 70 passed, 0 failed across all test suites).

---

### Phase 2, Step 2.9: Frontend Batch 4 (Checkpoint 1) — Assignment Domain Models & Mock Repository
- **Status**: Completed & Verified
- **Summary**:
  - Implemented domain models for student assignments and submissions in `frontend/lib/src/features/assignments/models/assignment_models.dart`:
    - Strict enforcement of permitted formats: `PDF`, `DOCX`, `PPT`, `PPTX` (legacy `.doc` excluded matching study materials decision).
    - 20 MB size constraint validation (`20,971,520` bytes) mirroring database constraint `CHECK (file_size_bytes > 0 AND file_size_bytes <= 20971520)`.
    - Submission eligibility rule reconciled per `DECISION_LEDGER.md` (#27) and `AGENTS.md` (§6): submissions and replacements are permitted at any time prior to the assignment deadline; locked once the deadline passes. (Clarified that the 7-day correction window in project rules applies to Teacher Attendance corrections, not student assignment submissions).
    - Models implemented: `AllowedSubmissionFormat`, `AssignmentStatus` (`pending`, `submitted`, `overdue`, `graded`), `AssignmentSubmissionItem` (with version tracking and replacement flags), `AssignmentItem` (with rubric attachments, deadline, points, feedback, and demonstration tags), and `DemoPickableFile` (pre-canned test fixtures for valid and invalid files).
  - Implemented repository contract & in-memory mock repository in `frontend/lib/src/features/assignments/repositories/assignments_repository.dart`:
    - `AssignmentsRepository` interface: `getAssignmentsForCourse`, `getAssignmentsForUnit`, `getAssignmentDetails`, `submitAssignment`, and `replaceSubmission`.
    - `MockAssignmentsRepository` providing realistic, clearly labeled demonstration fixtures across multiple states for `offering-mj302` (UI/UX Design) and `offering-cs304p` (Mobile Application Development):
      - Pending/Upcoming: *Interactive Mobile Wireframes* (matches Dashboard preview card).
      - Submitted & Open for replacement: *Design Tokens & Color Contrast Audit*.
      - Graded: *User Empathy & Persona Map* (Score: 19.0 / 20.0, feedback included).
      - Overdue / Locked: *Heuristic Evaluation Report* (unsubmitted, past deadline).
      - Submitted & Locked: *Flutter Navigation Shell & Layouts* (submitted, past deadline).
      - Empty course offering (`offering-empty`) returning `[]`.
    - Validates format, size (<= 20 MB), and deadline boundaries in-memory upon `submitAssignment` and `replaceSubmission`.
    - In-memory mock data only; zero claims of remote persistence, cloud storage, or backend endpoints.
  - Preserved all existing 70 tests with zero regressions; authored 19 focused model and repository unit tests in `frontend/test/features/assignments/assignments_repository_test.dart` covering:
    - Permitted and rejected format extensions.
    - Strict 20 MB boundary enforcement.
    - Status resolution across pending, submitted, overdue, and graded states.
    - In-memory submissions, version increments upon replacement, and deadline lock enforcement.
    - Empty course handling and simulated error states.
- **Files Created / Modified**:
  - `frontend/lib/src/features/assignments/models/assignment_models.dart` (created)
  - `frontend/lib/src/features/assignments/repositories/assignments_repository.dart` (created)
  - `frontend/test/features/assignments/assignments_repository_test.dart` (created)
  - `docs/PROJECT_PROGRESS.md` (updated)
- **Commands Executed & Verified Results**:
  1. `flutter analyze`: `No issues found! (ran in 7.1s)` (Exit code: 0).
  2. `flutter test test/features/assignments/assignments_repository_test.dart`: `00:00 +19: All tests passed!` (Exit code: 0).
  3. `flutter test`: `00:11 +89: All tests passed!` (Exit code: 0, 89 passed, 0 failed across all test suites).
  4. `flutter build apk --debug`: `√ Built build\app\outputs\flutter-apk\app-debug.apk in 31.4s` (Exit code: 0).

---

### Phase 2, Step 2.9 (Batch 4 Checkpoint 2): Course Assignments List Screen & Course Overview Wiring
- **Status**: Completed & Verified
- **Summary**:
  - Implemented `CourseAssignmentsListScreen` in `frontend/lib/src/features/assignments/course_assignments_list_screen.dart`:
    - Top App Bar with back button (`Key('assignments_back_button')`), title "Assignments", and course code subtitle.
    - Status Filter Carousel with 4 active chips: `All`, `Pending`, `Submitted`, and `Closed`, displaying dynamic counts for each state.
    - Assignment cards rendered using `AppCard` with state-specific left accent borders (Crimson for Pending, Green for Submitted, Blue for Graded, Gray for Closed).
    - Card metadata displays unit number tag, title, 2-line description, formatted deadline (`_formatDeadline`), relative deadline countdown badge (`_relativeDeadline`), max score points pill, and submitted file name with version badge (`v1`, `v2`, etc.).
    - Robust async states: centered `CircularProgressIndicator` with `Key('assignments_loading_indicator')`, error view with retry button (`Key('assignments_retry_button')`), course empty view (`Key('assignments_empty_view')`), and filter empty view (`Key('assignments_empty_filter_view')`).
    - Non-destructive tap handling via optional `onAssignmentTap` callback or fallback feedback snackbar indicating details are slated for Checkpoint 3 (no premature Detail screen constructed).
  - Wired `CourseOverviewScreen` in `frontend/lib/src/features/courses/course_overview_screen.dart`:
    - Updated `course_resources_assignments_chip` badge from `'Future Scope'` to `'Available'`.
    - Wired `onTap` to push `CourseAssignmentsListScreen` with courseOfferingId, courseCode, courseTitle, and injected `assignmentsRepository`.
  - Authored comprehensive widget test suite in `frontend/test/features/assignments/course_assignments_list_screen_test.dart` (9 tests passing):
    - Header and filter carousel rendering.
    - Assignment cards, deadline, points, and status badges.
    - Dynamic filtering across Pending, Submitted, Closed, and All categories.
    - Async loading state.
    - Controlled repository failure with retry button recovery.
    - Course empty view and filter empty view.
    - Header back button navigation pop.
    - Card tap interaction handling.
  - Updated `frontend/test/features/courses/course_overview_screen_test.dart`:
    - Added test verifying tapping the assignments resource chip navigates to `CourseAssignmentsListScreen` (7 tests passing).
  - Preserved all existing 89 tests with zero regressions (total 99 tests passing).
- **Files Created / Modified**:
  - `frontend/lib/src/features/assignments/course_assignments_list_screen.dart` (created)
  - `frontend/lib/src/features/courses/course_overview_screen.dart` (modified)
  - `frontend/test/features/assignments/course_assignments_list_screen_test.dart` (created)
  - `frontend/test/features/courses/course_overview_screen_test.dart` (modified)
  - `docs/PROJECT_PROGRESS.md` (updated)
- **Commands Executed & Verified Results**:
  1. `flutter analyze`: `No issues found! (ran in 7.0s)` (Exit code: 0).
  2. `flutter test test/features/assignments/course_assignments_list_screen_test.dart`: `00:03 +9: All tests passed!` (Exit code: 0).
  3. `flutter test test/features/courses/course_overview_screen_test.dart`: `00:02 +7: All tests passed!` (Exit code: 0).
  4. `flutter test`: `00:11 +99: All tests passed!` (Exit code: 0, 99 passed, 0 failed across all test suites).
  5. `flutter build apk --debug`: `√ Built build\app\outputs\flutter-apk\app-debug.apk in 16.6s` (Exit code: 0).

---

### Phase 2, Step 2.10 (Batch 4 Checkpoint 3.1): Assignment Detail Screen & Navigation Wiring
- **Status**: Completed & Verified
- **Summary**:
  - Implemented `AssignmentDetailScreen` in `frontend/lib/src/features/assignments/assignment_detail_screen.dart` strictly following the approved Figma visual reference (`docs/ui-references/assignment-detail.png`):
    - Header AppBar with back button (`Key('assignment_detail_back_button')`), red square MET emblem, and "Assignment Detail" screen title.
    - Breadcrumb navigation row: `← Assignments` link and institutional badge `MET INSTITUTE OF MANAGEMENT · LMS`.
    - Course & Unit hierarchy banner (`UI/UX Design · Unit 2`).
    - Full assignment title using `AppTypography.pageTitle`.
    - Status badge row featuring dynamic badge (`Pending`, `Submitted`, `Graded`, `Closed / Overdue`), max points pill (`20 pts`), and due date countdown (`Due in X days` or `Deadline Passed`).
    - `TASK OVERVIEW` card with full task narrative, plus nested `Core Deliverables` card with checked bullet points for specific project requirements.
    - `SUBMISSION REQUIREMENTS` card featuring side-by-side spec tiles:
      - `Accepted Formats`: `PDF · DOCX · PPT (PPTX included)`
      - `Max File Limit`: `20 MB` (enforcing the authoritative project decision over mockup text)
    - State-specific third card section:
      - **Pending State**: Dotted-border upload dropzone card with upload icon, instructions, and file constraints (`Key('assignment_upload_dropzone')`).
      - **Submitted / Graded State**: Submitted artifact card (`Key('assignment_submitted_artifact_card')`) showing submission status badge, file icon, submitted file name, file size in MB, submission timestamp, version pill (`v1`), and view file action button.
      - **Graded State**: Nested faculty grading review card with score pill (`19 / 20 pts`), evaluated timestamp, and instructor feedback comment.
      - **Closed / Overdue State**: Red locked alert container with lock icon and clear notice that the submission deadline has passed and the portal is closed.
    - Fixed bottom action bar:
      - **Pending State**: Full-width 52px primary Crimson CTA button: `Submit Assignment →` (`Key('assignment_submit_button')`). Mock-only feedback notice, ready for Checkpoint 3.2.
      - **Submitted & Open State**: Full-width secondary outlined CTA: `Replace Submission` (`Key('assignment_submit_button')`).
      - **Closed / Overdue State**: Disabled full-width button: `Submission Closed · Deadline Passed`.
  - Wired `CourseAssignmentsListScreen` (`frontend/lib/src/features/assignments/course_assignments_list_screen.dart`):
    - Updated `_handleAssignmentTap` to push `AssignmentDetailScreen` passing the tapped assignment and repository when `onAssignmentTap` is null.
  - Authored comprehensive widget test suite in `frontend/test/features/assignments/assignment_detail_screen_test.dart` (8 tests passing):
    - Top bar, breadcrumb, course header, and status badges matching Figma.
    - `TASK OVERVIEW` card with `Core Deliverables` checklist.
    - `SUBMISSION REQUIREMENTS` card with 20 MB limit and allowed formats.
    - Upload dropzone and Submit Assignment CTA in Pending state.
    - Submitted artifact card and Replace Submission CTA in Submitted state.
    - Locked notice and disabled CTA in Overdue state.
    - Score and faculty feedback in Graded state.
    - Header back button and breadcrumb link pop navigation.
  - Updated `frontend/test/features/assignments/course_assignments_list_screen_test.dart`:
    - Added test verifying default card tap navigates directly to `AssignmentDetailScreen` (10 tests passing).
  - Preserved all existing 99 tests with zero regressions (total 108 tests passing).
- **Files Created / Modified**:
  - `frontend/lib/src/features/assignments/assignment_detail_screen.dart` (created)
  - `frontend/lib/src/features/assignments/course_assignments_list_screen.dart` (modified)
  - `frontend/test/features/assignments/assignment_detail_screen_test.dart` (created)
  - `frontend/test/features/assignments/course_assignments_list_screen_test.dart` (modified)
  - `docs/PROJECT_PROGRESS.md` (updated)
- **Commands Executed & Verified Results**:
  1. `flutter analyze`: `No issues found! (ran in 7.4s)` (Exit code: 0).
  2. `flutter test test/features/assignments/assignment_detail_screen_test.dart`: `00:02 +8: All tests passed!` (Exit code: 0).
  3. `flutter test test/features/assignments/course_assignments_list_screen_test.dart`: `00:03 +10: All tests passed!` (Exit code: 0).
  4. `flutter test`: `00:13 +108: All tests passed!` (Exit code: 0, 108 passed, 0 failed across all test suites).
  5. `flutter build apk --debug`: `√ Built build\app\outputs\flutter-apk\app-debug.apk in 51.8s` (Exit code: 0).

---

### Phase 2, Step 2.11 (Batch 4 Checkpoint 3.2): Submit Assignment Screen & Upload Flow
- **Status**: Completed & Verified (Awaiting Human Review)
- **Summary**:
  - Implemented `AssignmentSubmitScreen` in `frontend/lib/src/features/assignments/assignment_submit_screen.dart` matching the approved Figma reference `docs/ui-references/assignment-submit.png`:
    - Top AppBar: Back navigation button (`Key('assignment_submit_back_button')`), red square MET emblem with white 'M' letter, subtitle `"MET INSTITUTE OF MANAGEMENT"`, and screen title `"Submit Assignment"`.
    - Assignment details header: Course tag pill (e.g. `🎓 MJ-302 · Unit 3`), assignment title (`AppTypography.pageTitle`), and due date countdown indicator with red clock icon.
    - Upload Document dropzone: Tappable blue-tinted container (`Key('assignment_upload_dropzone')`) with centered cloud-upload icon in squircle, headline `"Choose a file to upload"`, helper text `"Tap to browse your device or cloud storage"`, and allowed formats pill enforcing authoritative project rules: `"Allowed: PDF, PPT, PPTX, DOCX (Max 20 MB)"`.
    - Mock File Chooser Modal: Integrated bottom sheet displaying selectable realistic fixtures from `DemoPickableFile.sampleFiles`.
      - Selecting a valid PDF, DOCX, PPT, or PPTX file accepts the file and renders the Selected Submission section.
      - Selecting an oversized file (>20 MB) triggers inline validation error banner (`Key('submit_validation_error_banner')`) and rejects the file without enabling Continue.
      - Selecting an unsupported format (`.zip`, legacy `.doc`) triggers format error banner and rejects the file.
    - Selected Submission Section: Appears only when a valid file is selected, showing header `"Selected Submission"` with `"• Ready to submit"` status pill, file card (`Key('selected_submission_card')`) with file format icon, filename, formatted size (MB), format label, `⇄ Change` button (`Key('change_selected_file_button')`), and `Delete` trash button (`Key('delete_selected_file_button')`).
    - Bottom Actions: Full-width 52px primary Crimson button `Continue →` (`Key('submit_continue_button')`), disabled until a valid file is selected; and secondary `Cancel` button returning to Assignment Detail without saving.
  - Wired `AssignmentDetailScreen` (`frontend/lib/src/features/assignments/assignment_detail_screen.dart`):
    - Replaced the Checkpoint 3.1 placeholder snackbar in `_handleSubmitAction` and dropzone tap with navigation to `AssignmentSubmitScreen`, passing the active assignment and repository while preserving custom callback overrides.
  - Authored comprehensive widget test suite in `frontend/test/features/assignments/assignment_submit_screen_test.dart` (13 tests passing):
    - Header, branding, course tag, title, and deadline matching Figma.
    - Upload dropzone with 20 MB limit and approved formats text.
    - Selecting a valid PDF displays selected file card and enables Continue.
    - Selecting DOCX, PPTX, and PPT formats accepted and verified.
    - Change button opens chooser and permits replacing selected file.
    - Oversized file (>20 MB) rejected with error banner and Continue stays disabled.
    - Unsupported `.zip` and legacy `.doc` files rejected.
    - Delete button clears selected file and disables Continue.
    - Cancel and back buttons pop navigation back.
    - Continue invokes onContinue callback without modifying repository submission prematurely.
    - Closed/overdue assignment cannot proceed with submission.
  - Updated `frontend/test/features/assignments/assignment_detail_screen_test.dart`:
    - Added test verifying tapping Submit Assignment button without custom callback pushes `AssignmentSubmitScreen` (9 tests passing).
  - Preserved all existing test suites with zero regressions (total 122 tests passing).
- **Files Created / Modified**:
  - `frontend/lib/src/features/assignments/assignment_submit_screen.dart` (created)
  - `frontend/lib/src/features/assignments/models/assignment_models.dart` (modified)
  - `frontend/lib/src/features/assignments/assignment_detail_screen.dart` (modified)
  - `frontend/test/features/assignments/assignment_submit_screen_test.dart` (created)
  - `frontend/test/features/assignments/assignment_detail_screen_test.dart` (modified)
  - `docs/PROJECT_PROGRESS.md` (updated)
- **Commands Executed & Verified Results**:
  1. `flutter test test/features/assignments/assignment_submit_screen_test.dart`: `00:04 +13: All tests passed!` (Exit code: 0).
  2. `flutter test test/features/assignments/assignment_detail_screen_test.dart`: `00:02 +9: All tests passed!` (Exit code: 0).
  3. `flutter test test/features/assignments/course_assignments_list_screen_test.dart`: `00:03 +10: All tests passed!` (Exit code: 0).
  4. `flutter analyze`: `No issues found! (ran in 6.6s)` (Exit code: 0).
  5. `flutter test`: `00:15 +122: All tests passed!` (Exit code: 0, 122 passed, 0 failed across all test suites).
  6. `flutter build apk --debug`: `√ Built build\app\outputs\flutter-apk\app-debug.apk in 31.3s` (Exit code: 0).

---

---

### Phase 2, Step 2.12 (Batch 4 Checkpoint 3.3): Submission Confirmation Screen & Final Mock Submission
- **Status**: Completed & Verified (Awaiting Human Review / Visual Inspection)
- **Summary**:
  - Implemented `SubmissionConfirmationScreen` in `frontend/lib/src/features/assignments/submission_confirmation_screen.dart` strictly matching the approved Figma reference `docs/ui-references/assignment-confirmation.png`:
    - Top AppBar: Circular back button (`Key('confirmation_back_button')`), red MET emblem with white 'M' letter, title `"Submission Confirmation"`, and dark circular profile avatar icon.
    - Assignment Context Header: Course & unit tag pill (`🎓 {assignment.courseTitle} · Unit {assignment.unitNumber}`) and full assignment title (`AppTypography.pageTitle`).
    - `SELECTED FILE` Section: Section header with `"Verified ready"` badge, specs bar with `"Allowed: PDF, PPT, PPTX, DOCX (Max 20 MB)"` (strictly enforcing 20 MB project rule) and green `"Valid Format"` badge, and file card (`Key('confirmation_selected_file_card')`) displaying format-specific icon & color, filename, formatted size, format label, and verified rosette icon.
    - `DOCUMENT PREVIEW` Section: Illustration card (`Key('confirmation_document_preview_card')`) with cool blue-gray background, clean document sheet silhouette with red header accent, and `"Tap to inspect document metadata"` affordance.
    - Expanded Document Preview: Tapping the document preview card opens a modal dialog (`_showDocumentPreviewDialog()`) displaying the full mock document mockup, file details, and artifact integrity checklist without external package dependencies.
    - Prompt: `"Ready to submit?"` and `"Your file will be recorded as your official assignment submission."`.
    - Fixed Bottom Actions: Primary 52px Crimson button `Submit Assignment` (`Key('confirmation_submit_button')`) with send icon, loading spinner indicator, and double-tap prevention; and secondary button `Change file` (`Key('confirmation_change_file_button')`) that pops back to `AssignmentSubmitScreen` preserving the selected file state.
  - Wired submission and replacement workflow:
    - Initial submission: If `assignment.submission == null`, invokes `repository.submitAssignment()` with student ID `'student-saniya'`, creating a version 1 submission.
    - Replacement submission: If `assignment.submission != null`, invokes `repository.replaceSubmission()`, incrementing the version to 2 and marking `isReplaced: true`.
    - Submissions are only triggered upon explicit user confirmation on this screen (never on open or preview tap).
    - Double-tap and loading protection: Uses `_isSubmitting` flag to disable buttons and show `CircularProgressIndicator`.
    - Deadline enforcement: Validates `assignment.canSubmitOrReplace()` before proceeding; closed/overdue assignments cannot be submitted.
    - Format and size enforcement: Validates `AllowedSubmissionFormat.isSizeAllowed()` and `AllowedSubmissionFormat.isExtensionAllowed()`; oversized (>20 MB) or unsupported formats are rejected with an inline error banner.
    - Error handling: Catches repository exceptions, displays an inline red error banner (`Key('confirmation_error_banner')`), and enables retry.
  - Wired navigation from `AssignmentSubmitScreen`:
    - Tapping `Continue →` with a valid selected file pushes `SubmissionConfirmationScreen`.
    - If `SubmissionConfirmationScreen` succeeds, its result is returned back through the navigation stack.
  - Wired `AssignmentDetailScreen` state refresh:
    - Awaits return from submission flow.
    - Re-fetches the authoritative updated assignment via `repository.getAssignmentDetails(assignmentId: _assignment.id)`.
    - Updates local state safely via `setState()`, switching the view to the Submitted state (`"Replace Submission"`, `"Submitted Artifact"` card, version badge).
    - Displays a confirmation SnackBar (`"Assignment submitted successfully!"` or `"Submission replaced successfully (v2)"`).
  - Authored comprehensive test suite in `frontend/test/features/assignments/submission_confirmation_screen_test.dart` (12 tests passing):
    - Top bar, branding, title, profile action, and assignment header matching Figma.
    - `SELECTED FILE` section with verified badge, 20 MB requirement, and valid format badge.
    - `DOCUMENT PREVIEW` illustration and modal inspection dialog.
    - No submission recorded merely by opening confirmation or viewing the preview.
    - Change file button pops navigation back while preserving state.
    - Initial submission invokes `submitAssignment` and creates version 1.
    - Replacement submission invokes `replaceSubmission` and increments version to 2.
    - Loading state disables actions and prevents duplicate submissions.
    - Repository failure displays error banner and allows retry.
    - Closed/overdue assignment cannot be submitted.
    - Oversized file (>20 MB) rejected.
    - Unsupported format file rejected.
  - Updated `frontend/test/features/assignments/assignment_detail_screen_test.dart`:
    - Added full end-to-end integration test (Detail → Submit → Confirm → Complete → Refresh) (10 tests passing).
  - Preserved all existing test suites with zero regressions (total 135 tests passing).
- **Files Created / Modified**:
  - `frontend/lib/src/features/assignments/submission_confirmation_screen.dart` (created)
  - `frontend/lib/src/features/assignments/assignment_submit_screen.dart` (modified)
  - `frontend/lib/src/features/assignments/assignment_detail_screen.dart` (modified)
  - `frontend/test/features/assignments/submission_confirmation_screen_test.dart` (created)
  - `frontend/test/features/assignments/assignment_detail_screen_test.dart` (modified)
  - `docs/PROJECT_PROGRESS.md` (updated)
- **Commands Executed & Verified Results**:
  1. `flutter test test/features/assignments/submission_confirmation_screen_test.dart`: `00:03 +12: All tests passed!` (Exit code: 0).
  2. `flutter test test/features/assignments/assignment_submit_screen_test.dart`: `00:04 +13: All tests passed!` (Exit code: 0).
  3. `flutter test test/features/assignments/assignment_detail_screen_test.dart`: `00:03 +10: All tests passed!` (Exit code: 0).
  4. `flutter test test/features/assignments`: `00:06 +63: All tests passed!` (Exit code: 0).
  5. `flutter analyze`: `No issues found! (ran in 6.5s)` (Exit code: 0).
  6. `flutter test`: `00:16 +135: All tests passed!` (Exit code: 0, 135 passed, 0 failed across all suites).
  7. `flutter build apk --debug`: `√ Built build\app\outputs\flutter-apk\app-debug.apk in 28.5s` (Exit code: 0).

### Phase 2, Step 2.4: Student Dashboard Navigation Wiring
- **Status**: Completed (Pending Human Review)
- **Summary**:
  - Wired the three approved Student Dashboard navigation connections to real workflows without creating duplicate screens or bypassing repository data:
    1. **Tasks Quick Action → Course Assignments List:**
       - Invokes `CoursesRepository.getEnrolledCourses()`.
       - If zero courses: Displays friendly SnackBar (`'No enrolled courses found for this student.'`).
       - If single course: Pushes `CourseAssignmentsListScreen` directly.
       - If multiple courses: Displays modal bottom sheet (`"Select Course for Assignments"`) with course cards. Tapping a course pushes `CourseAssignmentsListScreen` for that course offering.
       - Repository errors are caught and surfaced via a graceful SnackBar (`'Unable to load courses for assignments.'`).
    2. **Upcoming Assignment → Submit Now:**
       - Added domain identifiers (`assignmentId`, `courseOfferingId`, `courseCode`, `courseTitle`) to `AssignmentSummaryData` pointing to `'asgn-uiux-1'` (`Interactive Mobile Wireframes`).
       - Resolves `asgn-uiux-1` through `AssignmentsRepository.getAssignmentDetails()`.
       - Pushes `AssignmentDetailScreen`, ensuring instructions, deliverables, rubric attachments, and deadline checks are presented before submission.
       - Preserves full lifecycle safeguards: pending assignments show `"Submit Assignment"`, submitted assignments show current file and `"Replace Submission"` (preventing duplicate submissions), and overdue assignments lock submission.
       - Handles unresolvable assignments or repository exceptions gracefully with user feedback.
    3. **Recent Academic Updates → Assignment Details:**
       - Added optional `assignmentId` to `RecentActivityItem`.
       - Added graded mock fixture `asgn-java-2` (`Java Lab Practical 2`, `offering-cs304p`, score: 20/20, Grade: A+, feedback) to `MockAssignmentsRepository`.
       - Enabled tap detection in `StudentDashboardScreen` for both materials and assignments (`onTap: (item.materialId != null || item.assignmentId != null)`).
       - Tapping `Java Lab Practical 2` opens `AssignmentDetailScreen` displaying graded score (20/20 pts) and faculty feedback.
       - Preserved existing material-item navigation (`Unit 4 - Micro-interactions.pdf` continues opening `MaterialDetailScreen`).
       - Non-actionable items without identifiers remain safely inert without crashing.
  - Added 11 focused widget tests in `frontend/test/features/dashboard/student_dashboard_test.dart` (total 26 tests in suite passing).
  - Preserved all existing test suites with zero regressions (total 145 tests passing).
- **Files Created / Modified**:
  - `frontend/lib/src/features/dashboard/models/student_dashboard_data.dart` (modified)
  - `frontend/lib/src/features/assignments/repositories/assignments_repository.dart` (modified)
  - `frontend/lib/src/features/dashboard/student_dashboard_screen.dart` (modified)
  - `frontend/lib/src/features/navigation/student_navigation_shell.dart` (modified)
  - `frontend/test/features/dashboard/student_dashboard_test.dart` (modified)
  - `docs/PROJECT_PROGRESS.md` (modified)
- **Commands Executed & Verified Results**:
  1. `flutter test test/features/dashboard/student_dashboard_test.dart`: `00:07 +26: All tests passed!` (Exit code: 0).
  2. `flutter test`: `00:21 +145: All tests passed!` (Exit code: 0, 145 passed, 0 failed across all 11 test suites).
  3. `flutter analyze`: `No issues found! (ran in 7.4s)` (Exit code: 0).
  4. `flutter build apk --debug`: `√ Built build\app\outputs\flutter-apk\app-debug.apk in 64.0s` (Exit code: 0).

### Phase 2, Step 2.5: Student Timetable Checkpoint 1 — Domain Models, Mock Repository & Tests
- **Status**: Completed (Pending Human Review)
- **Summary**:
  - Implemented strictly data-layer domain models and repository interface for the Student Timetable feature without modifying UI, navigation shell, dashboard, or backend files.
  - Domain models ensure genuine immutability:
    - `TimetableDay`: Calendar-agnostic enum supporting all seven days (Monday–Sunday) with labels, short labels, and `fromDateTime` resolution.
    - `LectureType`: Categorizes sessions as `theory` or `lab`.
    - `TimetableLecture`: Immutable lecture entity with chronological sorting getters (`startMinutesFromMidnight`, `endMinutesFromMidnight`), duration calculations (`durationMinutes`), 12-hour formatted time range string (`formattedTimeRange`), and demonstration data flag (`isDemonstrationData: true`).
    - `DailyTimetable`: Unmodifiable collection wrapping lectures defensively sorted chronologically via `List.unmodifiable(List.of(lectures)..sort())`.
    - `WeeklyTimetable`: Unmodifiable collection mapping all seven days via `Map.unmodifiable(Map.of(dailySchedules))`.
    - `TimetableException`: Domain exception for operational failure handling.
  - Implemented repository contract (`TimetableRepository`) and mock implementation (`MockTimetableRepository`):
    - **Student Isolation**: Fixtures strictly scoped to `student-saniya` (BCA Semester V). Unknown student IDs return empty schedules (`isEmpty == true`, `totalLectures == 0`), preventing cross-student data leakage.
    - **Demonstration Data Notice**: All fixtures are fictional demonstration data and do NOT represent the official MET Institute of Management timetable (Decision #60 remains open).
    - **Temporary Mock Calendar**: Monday–Saturday is a mock fixture assumption only; models and repository support all seven calendar days natively (Sunday returns 0 lectures without error).
    - **Deterministic Anchor**: `referenceDate` parameter enables reproducible today-schedule resolution without dependence on the system clock.
    - **Configurable Simulation**: Supports `simulatedDelay` and `shouldSimulateError`.
  - Added 12 focused unit tests in `frontend/test/features/timetable/timetable_repository_test.dart` verifying immutability, student scoping, chronological ordering, 7-day coverage, time formatting, deterministic date anchoring, and error handling.
- **Files Created**:
  - `frontend/lib/src/features/timetable/models/timetable_models.dart` (new)
  - `frontend/lib/src/features/timetable/repositories/timetable_repository.dart` (new)
  - `frontend/test/features/timetable/timetable_repository_test.dart` (new)
- **Commands Executed & Verified Results**:
  1. `flutter test test/features/timetable/timetable_repository_test.dart`: `00:00 +12: All tests passed!` (Exit code: 0).
  2. `flutter test`: `00:29 +157: All tests passed!` (Exit code: 0, 157 passed, 0 failed across all 12 test suites; +12 over previous 145 baseline).
  3. `flutter analyze`: `No issues found! (ran in 7.4s)` (Exit code: 0).
  4. `flutter build apk --debug`: `√ Built build\app\outputs\flutter-apk\app-debug.apk in 22.8s` (Exit code: 0).

### Phase 2, Step 2.6: Student Timetable Checkpoint 2.1 — Standalone Screen & Reusable Widgets
- **Status**: Completed (Pending Human Review)
- **Summary**:
  - Implemented the standalone Student Timetable UI using the approved purpose-built layout adhering to core CampusLMS design tokens (`AppColors`, `AppTypography`, `AppCard`, `PillBadge`).
  - Implemented two modular, reusable presentation widgets:
    - `TimetableLectureCard`: Displays lecture category accent bar (Theory/Lab), time range, duration pill, course codes, title, faculty, and room location.
    - `WeeklyDaySelector`: Horizontal 7-day strip covering all seven calendar days (`Mon` through `Sun`) with lecture count indicators and active state styling.
  - Implemented `StudentTimetableScreen` orchestrating complete screen state behavior:
    - Prominent inline demonstration-data disclaimer banner (*"Demonstration Schedule • Sample data for testing. Not official MET Institute timetable."*).
    - Header area with screen title and academic term context (`BCA Semester V • MET Institute of Management`).
    - Instant in-memory day switching from cached `WeeklyTimetable` without redundant repository calls.
    - Full-page error state with "Try Again" action on initial load failure when no prior data has loaded.
    - Resilient refresh failure: When a pull-to-refresh fails, previously loaded schedule data is preserved on screen, day switching remains operational from cache, and an inline warning banner (*"Unable to refresh schedule. Showing cached data."*) with a retry button appears.
    - Empty state view for weekend or lecture-free days.
  - Added 7 comprehensive widget tests in `frontend/test/features/timetable/student_timetable_screen_test.dart` verifying all visual, interaction, empty, failure, and resilient refresh states.
- **Files Created**:
  - `frontend/lib/src/features/timetable/widgets/timetable_lecture_card.dart` (new)
  - `frontend/lib/src/features/timetable/widgets/weekly_day_selector.dart` (new)
  - `frontend/lib/src/features/timetable/student_timetable_screen.dart` (new)
  - `frontend/test/features/timetable/student_timetable_screen_test.dart` (new)
- **Commands Executed & Verified Results**:
  1. `flutter test test/features/timetable/student_timetable_screen_test.dart`: `00:03 +7: All tests passed!` (Exit code: 0).
  2. `flutter test test/features/timetable/timetable_repository_test.dart`: `00:00 +12: All tests passed!` (Exit code: 0).
  3. `flutter test`: `00:16 +164: All tests passed!` (Exit code: 0, 164 passed, 0 failed across all 13 test suites; +7 over previous 157 baseline).
  4. `flutter analyze`: `No issues found! (ran in 6.2s)` (Exit code: 0).
  5. `flutter build apk --debug`: `√ Built build\app\outputs\flutter-apk\app-debug.apk in 5.0s` (Exit code: 0).

### Phase 2, Step 2D: Connect Flutter Login to Backend
- **Status**: Completed & Verified
- **Summary**:
  - Replaced mock authentication in `LoginScreen` with real API communication against the Spring Boot backend (`POST /api/auth/login`).
  - Added official, maintained `http: ^1.2.2` package to `frontend/pubspec.yaml`.
  - Implemented `ApiConfig` in `frontend/lib/src/core/config/api_config.dart`:
    - Android emulator loopback alias: `http://10.0.2.2:8080/api`.
    - Local desktop / Web / unit tests: `http://localhost:8080/api`.
    - Configurable override via compile-time/runtime environment parameter `--dart-define=API_BASE_URL=...`.
  - Implemented reusable `ApiClient` in `frontend/lib/src/core/network/api_client.dart` with status-code error mapping, network exception interception, and strict privacy guarantees (zero token or password logging).
  - Implemented `TokenStorage` in `frontend/lib/src/core/security/token_storage.dart` securely storing the returned JWT without console or file leakage.
  - Implemented domain models in `frontend/lib/src/features/auth/models/auth_models.dart` (`LoginResponseModel`, `CurrentUserModel`, and `UserRole` enum) with defensive parsing for missing or malformed JSON payloads.
  - Implemented `AuthApiService` in `frontend/lib/src/features/auth/services/auth_api_service.dart` orchestrating authentication requests and session management.
  - Updated `LoginScreen` in `frontend/lib/src/features/auth/login_screen.dart`:
    - Added loading state with inline white `CircularProgressIndicator` on the Sign in button.
    - Disabled button during submission to strictly prevent duplicate network calls.
    - Displays invalid credentials alert banner (`"Incorrect ID or password. Please try again."`) on HTTP 401.
    - Displays general error alert banner on server (500) and network failures.
    - Preserved 100% of Figma visual tokens, branding wordmark, MET logo, input validation, and forgot password flow.
  - Updated `frontend/lib/main.dart`:
    - Connected `AuthApiService` into the app.
    - Implemented strict server-authoritative role routing:
      - `STUDENT`: Launches `StudentNavigationShell(currentStudentId: ...)` with user's verified identifier.
      - `TEACHER` & `ADMIN`: Blocks student dashboard access and displays an explicit, friendly in-development notice dialog (`Faculty / Admin Portal Notice`) directing users to the web portal.
  - Authored comprehensive test suite in `frontend/test/features/auth/auth_login_backend_test.dart` (18 tests passing):
    - Unit tests for `TokenStorage`, `UserRole`, `LoginResponseModel`, and malformed responses.
    - Unit tests for `AuthApiService` covering successful login, token persistence, 401, 403, 500, network failure, and `getCurrentUser`.
    - Widget and integration tests for `LoginScreen` loading spinner, duplicate tap prevention, invalid credentials banner, server error banner, network failure banner, student dashboard navigation, and teacher/admin unsupported role notices.
  - Ran static analysis and test verification:
    - `flutter analyze`: 0 issues found.
    - `flutter test`: 216/216 tests passing across all 14 test suites (18 new tests; 0 regressions).
- **Files Created / Modified**:
  - `frontend/pubspec.yaml` (modified - added `http: ^1.2.2`)
  - `frontend/lib/src/core/config/api_config.dart` (created)
  - `frontend/lib/src/core/network/api_exceptions.dart` (created)
  - `frontend/lib/src/core/network/api_client.dart` (created)
  - `frontend/lib/src/core/security/token_storage.dart` (created)
  - `frontend/lib/src/features/auth/models/auth_models.dart` (created)
  - `frontend/lib/src/features/auth/services/auth_api_service.dart` (created)
  - `frontend/lib/src/features/auth/login_screen.dart` (modified - async loading, error handling)
  - `frontend/lib/main.dart` (modified - auth wiring and role routing)
  - `frontend/test/features/auth/auth_login_backend_test.dart` (created)
  - `docs/PROJECT_PROGRESS.md` (updated)
- **Commands Executed & Verified Results**:
  1. `flutter analyze`: `No issues found! (ran in 6.5s)` (Exit code: 0).
  2. `flutter test test/features/auth/auth_login_backend_test.dart`: `00:04 +18: All tests passed!` (Exit code: 0).
  3. `flutter test`: `00:19 +216: All tests passed!` (Exit code: 0, 216 passed, 0 failed across all suites).

### Phase 6B, Step 3: Authoritative Student Provisioning
- **Status**: Completed & Verified
- **Summary**:
  - Replaced hardcoded program, academic year, and semester text fields in `AdminCreateStudentScreen` with dropdowns populated from authoritative backend academic structure APIs (`getPrograms()`, `getAcademicYears()`, `getAcademicTerms()`).
  - Implemented dynamic cascade updates: selecting a program or academic year automatically recomputes and selects the valid, active semester terms; selecting an academic year defaults to the current active year (`isCurrent == true`).
  - Added clear loading (`admin_academic_loading_indicator`), empty catalog, error state banners with working retry button (`admin_academic_retry_button`), and missing active terms notices.
  - Updated `CreateStudentRequest` DTO and model with optional `academicTermId` supporting both direct term ID binding and backwards-compatible `(programCode, academicYear, semesterNumber)` resolution.
  - Updated backend `AdminStudentService.createStudent` to strictly validate `Program`, `AcademicYear`, `Semester`, and `AcademicTerm` against persisted PostgreSQL records. Removed arbitrary fallback logic that automatically created new academic years or terms.
  - Enforced business constraints: semesters cannot exceed `program.totalSemesters` (400 Bad Request); terms must match the selected program and semester (400 Bad Request); inactive terms are rejected (400 Bad Request); missing programs, years, or terms return 404 Not Found.
  - Updated `AdminDashboardScreen` to pass authoritative `AdminAcademicStructureRepository` into `AdminCreateStudentScreen`.
  - Added 8 integration tests in `AdminStudentControllerIntegrationTest` covering valid term ID provisioning, non-existent program/year/semester/term (404), inactive term rejection (400), semester exceeding program limit (400), and mismatched program term (400). Total 27 integration tests passing.
  - Added comprehensive widget tests in `admin_create_student_screen_test.dart` verifying dropdown rendering, dynamic cascade updates, loading indicator, error banners with retry, empty state, form validation, and successful submission with authoritative `academicTermId`.
- **Files Created / Modified**:
  - `backend/src/main/java/com/campuslms/dto/admin/CreateStudentRequest.java` (modified - added optional `academicTermId`)
  - `backend/src/main/java/com/campuslms/service/AdminStudentService.java` (modified - authoritative validation, removed fallback creation)
  - `backend/src/test/java/com/campuslms/admin/AdminStudentControllerIntegrationTest.java` (modified - 8 new integration tests; 27 total passing)
  - `frontend/lib/src/features/admin/models/admin_student_models.dart` (modified - added `academicTermId` to model & toJson)
  - `frontend/lib/src/features/admin/screens/admin_create_student_screen.dart` (modified - authoritative dropdowns, cascade updates, loading/error states)
  - `frontend/lib/src/features/admin/screens/admin_dashboard_screen.dart` (modified - wired `academicStructureRepository`)
  - `frontend/test/features/admin/admin_create_student_screen_test.dart` (modified - added cascade, error retry, loading, and submission tests)
  - `docs/PROJECT_PROGRESS.md` (updated)
- **Commands Executed & Verified Results**:
  1. `.\mvnw.cmd test -Dtest=AdminStudentControllerIntegrationTest`: `Tests run: 27, Failures: 0, Errors: 0, Skipped: 0` (Exit code: 0).
  2. `flutter analyze`: `No issues found! (ran in 6.6s)` (Exit code: 0).
  3. `flutter test test/features/admin/admin_create_student_screen_test.dart`: `00:07 +10: All tests passed!` (Exit code: 0).
  4. `flutter test test/features/admin/admin_dashboard_screen_test.dart`: `00:07 +20: All tests passed!` (Exit code: 0).
  5. `flutter test`: `00:30 +369: All tests passed!` (Exit code: 0, 369 passed across all suites).
  6. `.\mvnw.cmd test -Dtest=*ControllerIntegrationTest`: `Tests run: 99, Failures: 0, Errors: 0, Skipped: 0` (Exit code: 0).

### Safe Permanent Student Deletion
- **Status**: Completed & Verified
- **Summary**:
  - Implemented safe permanent deletion of student accounts (`DELETE /api/admin/students/{id}`) restricted exclusively to the `ADMIN` role.
  - Non-negotiable deletion-safety rules implemented in `AdminStudentService.deleteStudent`:
    1. Checked course enrollments (`EnrollmentRepository.existsByStudentProfileId`). If active or past enrollments exist, deletion is rejected with 409 Conflict.
    2. Checked lecture attendance records (`AttendanceRecordRepository.existsByStudentProfileId`). If attendance records exist, deletion is rejected with 409 Conflict.
    3. Checked assignment submissions (`AssignmentSubmissionRepository.existsByStudentProfileId`). If submissions exist, deletion is rejected with 409 Conflict.
    4. Checked assignment submission history (`AssignmentSubmissionHistoryRepository.existsByStudentProfileId`). If history exists, deletion is rejected with 409 Conflict.
    5. Handled foreign-key database constraints (`DataIntegrityViolationException`) returning safe HTTP 409 Conflict without revealing private schema internals.
    6. When demonstrably safe (unreferenced student), deleted `StudentProfile`, associated `login_identifiers`, and the `User` account.
    7. Preserved existing deactivation/reactivation workflow for students with academic history. No cascading deletion of academic history or attendance is allowed.
  - Backend integration tests: Added 9 integration tests in `AdminStudentControllerIntegrationTest` covering eligible student deletion (204), rejection on enrollments (409), rejection on attendance (409), rejection on submissions (409), rejection on submission history (409), non-existent student (404), unauthenticated (401), non-admin teacher role (403), and DB constraint conflict (409).
  - Flutter frontend:
    - Extended `AdminStudentRepository` and `HttpAdminStudentRepository` with `deleteStudent(int studentProfileId)`.
    - Added clearly labeled "Delete Student Account" item to student directory popup menu in `AdminDashboardScreen`.
    - Implemented `_showDeleteStudentConfirmationDialog` explicitly identifying the student name & student ID, warning that deletion cannot be undone, and noting that accounts with academic records must be deactivated.
    - Implemented `_deleteStudent` handling success with SnackBar and dashboard refresh, and mapped `ConflictException` and `ApiException` to error banners and snackbars.
    - Added unit and widget tests in `admin_student_repository_test.dart` and `admin_dashboard_screen_test.dart`.
- **Files Created / Modified**:
  - `backend/src/main/java/com/campuslms/repository/AssignmentSubmissionRepository.java` (created)
  - `backend/src/main/java/com/campuslms/repository/AssignmentSubmissionHistoryRepository.java` (created)
  - `backend/src/main/java/com/campuslms/repository/EnrollmentRepository.java` (modified - added `existsByStudentProfileId`)
  - `backend/src/main/java/com/campuslms/repository/AttendanceRecordRepository.java` (modified - added `existsByStudentProfileId`)
  - `backend/src/main/java/com/campuslms/repository/LoginIdentifierRepository.java` (modified - added `deleteByUserId`)
  - `backend/src/main/java/com/campuslms/service/AdminStudentService.java` (modified - implemented safety checks and `deleteStudent`)
  - `backend/src/main/java/com/campuslms/controller/AdminStudentController.java` (modified - added `DELETE /{id}` and 409 conflict exception mappings)
  - `backend/src/test/java/com/campuslms/admin/AdminStudentControllerIntegrationTest.java` (modified - added 9 deletion integration tests)
  - `backend/src/test/java/com/campuslms/admin/AdminAcademicStructureControllerIntegrationTest.java` (modified - added MockBeans)
  - `backend/src/test/java/com/campuslms/admin/AdminTeacherControllerIntegrationTest.java` (modified - added MockBean)
  - `backend/src/test/java/com/campuslms/attendance/AttendanceControllerIntegrationTest.java` (modified - added MockBean)
  - `frontend/lib/src/features/admin/repositories/admin_student_repository.dart` (modified - added `deleteStudent`)
  - `frontend/lib/src/features/admin/screens/admin_dashboard_screen.dart` (modified - delete menu action, confirmation dialog, conflict handling)
  - `frontend/test/features/admin/admin_student_repository_test.dart` (modified - added delete unit tests)
  - `frontend/test/features/admin/admin_dashboard_screen_test.dart` (modified - added mock & 3 widget tests for delete flow)
  - `frontend/test/features/admin/admin_create_student_screen_test.dart` (modified - added mock method)
  - `docs/PROJECT_PROGRESS.md` (updated)
- **Commands Executed & Verified Results**:
  1. `.\mvnw.cmd test -Dtest=AdminStudentControllerIntegrationTest`: `Tests run: 36, Failures: 0, Errors: 0, Skipped: 0` (Exit code: 0).
  2. `flutter test test/features/admin/admin_student_repository_test.dart`: `00:00 +12: All tests passed!` (Exit code: 0).
  3. `flutter test test/features/admin/admin_dashboard_screen_test.dart`: `00:08 +23: All tests passed!` (Exit code: 0).
  4. `flutter analyze`: `No issues found! (ran in 5.5s)` (Exit code: 0).
  5. `flutter test`: `00:30 +374: All tests passed!` (Exit code: 0, 374 passed across all suites).
  6. `.\mvnw.cmd test -Dtest=*ControllerIntegrationTest`: `Tests run: 108, Failures: 0, Errors: 0, Skipped: 0` (Exit code: 0).

---

### Teacher-to-Subject Assignment Management
- **Status**: Completed & Verified
- **Summary**:
  - Implemented Admin-only Teacher-to-Subject Assignment management linking faculty members to specific course offerings (`course_teachers`).
  - Backend capabilities implemented in `AdminAcademicStructureService` & `AdminAcademicStructureController`:
    - `GET /api/admin/academic-structure/offerings/{offeringId}/teachers`: List assigned faculty members with primary status, department, and teacher profile details.
    - `POST /api/admin/academic-structure/offerings/{offeringId}/teachers`: Assign an active teacher to a course offering (with duplicate prevention, inactive teacher validation, primary flag handling).
    - `PUT /api/admin/academic-structure/offerings/{offeringId}/teachers/{teacherProfileId}/replace`: Safely replace an assigned teacher with another active teacher, strictly blocked with HTTP 409 Conflict if historical lecture sessions, attendance records, or timetable entries exist for the outgoing teacher under that offering.
    - `PATCH /api/admin/academic-structure/offerings/{offeringId}/teachers/{teacherProfileId}`: Update primary teacher status (unsets existing primary teacher when making new primary).
    - `DELETE /api/admin/academic-structure/offerings/{offeringId}/teachers/{teacherProfileId}`: Safely remove a faculty assignment, strictly blocked with HTTP 409 Conflict if historical lecture sessions, attendance records, or timetable entries exist.
    - `GET /api/admin/academic-structure/teachers/{teacherProfileId}/offerings`: List all course offerings assigned to a specific faculty member.
    - Zero database migrations added; leveraged existing `course_teachers` schema and database constraints.
  - Backend integration tests:
    - Added 25 comprehensive integration tests in `AdminTeacherAssignmentIntegrationTest` covering role authorization, invalid references, duplicate assignments, inactive teachers, primary status management, safe removal, safe replacement, and 409 conflict enforcement when historical lectures or attendance records exist.
  - Flutter frontend:
    - Updated `AdminAcademicStructureScreen` course offering cards to render assigned faculty chips, primary vs. co-teacher badges (`PRIMARY` in crimson, `CO-TEACHER` in muted slate), empty states, and `+ Assign Faculty` button.
    - Implemented faculty action popup menu with `Set as Primary`, `Replace Faculty`, and `Remove Assignment`.
    - Added `_showAssignTeacherDialog` with live searchable active teacher dropdown, primary switch, error banner, and loading states.
    - Added `_showReplaceTeacherDialog` selecting replacement faculty with validation.
    - Added `_confirmRemoveTeacherAssignment` confirmation dialog with clear warnings on historical safety.
    - Updated `AdminDashboardScreen` faculty cards with `Assigned Subjects` popup menu item opening a modal bottom sheet listing courses assigned to that faculty member (`_showTeacherOfferingsModal`).
    - Added comprehensive unit and widget tests across models, repository, screen, and dashboard.
- **Files Created / Modified**:
  - `backend/src/main/java/com/campuslms/dto/admin/CourseTeacherResponse.java` (created)
  - `backend/src/main/java/com/campuslms/dto/admin/AssignTeacherRequest.java` (created)
  - `backend/src/main/java/com/campuslms/dto/admin/ReplaceTeacherRequest.java` (created)
  - `backend/src/main/java/com/campuslms/dto/admin/UpdateCourseTeacherRequest.java` (created)
  - `backend/src/main/java/com/campuslms/dto/admin/CourseOfferingResponse.java` (modified - added `assignedTeachers`)
  - `backend/src/main/java/com/campuslms/repository/CourseTeacherRepository.java` (modified - added finder queries)
  - `backend/src/main/java/com/campuslms/repository/TimetableEntryRepository.java` (created)
  - `backend/src/main/java/com/campuslms/repository/LectureSessionRepository.java` (created)
  - `backend/src/main/java/com/campuslms/service/AdminAcademicStructureService.java` (modified - implemented teacher assignment methods and historical conflict guards)
  - `backend/src/main/java/com/campuslms/controller/AdminAcademicStructureController.java` (modified - added assignment endpoints)
  - `backend/src/test/java/com/campuslms/admin/AdminTeacherAssignmentIntegrationTest.java` (created - 25 integration tests)
  - `frontend/lib/src/features/admin/models/admin_academic_structure_models.dart` (modified - added models & request DTOs)
  - `frontend/lib/src/features/admin/repositories/admin_academic_structure_repository.dart` (modified - added repository methods)
  - `frontend/lib/src/features/admin/screens/admin_academic_structure_screen.dart` (modified - assigned faculty cards, dialogs, menus, state handling)
  - `frontend/lib/src/features/admin/screens/admin_dashboard_screen.dart` (modified - added Assigned Subjects sheet, repository wiring)
  - `frontend/test/features/admin/admin_academic_structure_models_test.dart` (modified - added model serialization tests)
  - `frontend/test/features/admin/admin_academic_structure_repository_test.dart` (modified - added HTTP repository tests)
  - `frontend/test/features/admin/admin_academic_structure_screen_test.dart` (modified - added 7 widget tests for faculty assignment flows)
  - `frontend/test/features/admin/admin_dashboard_screen_test.dart` (modified - added mock & widget test for Assigned Subjects sheet)
  - `docs/DECISION_LEDGER.md` (updated)
  - `docs/PROJECT_PROGRESS.md` (updated)
- **Commands Executed & Verified Results**:
  1. `.\mvnw.cmd test "-Dtest=AdminTeacherAssignmentIntegrationTest"`: `Tests run: 25, Failures: 0, Errors: 0, Skipped: 0` (Exit code: 0).
  2. `flutter analyze`: `No issues found! (ran in 6.0s)` (Exit code: 0).
  3. `flutter test test/features/admin/admin_academic_structure_screen_test.dart`: `00:12 +30: All tests passed!` (Exit code: 0).
  4. `flutter test test/features/admin/admin_dashboard_screen_test.dart`: `00:08 +24: All tests passed!` (Exit code: 0).
  5. `flutter test`: `00:31 +393: All tests passed!` (Exit code: 0, 393 passed across all suites).
  6. `.\mvnw.cmd test "-Dtest=AdminTeacherAssignmentIntegrationTest,AdminAcademicStructureControllerIntegrationTest,AdminStudentControllerIntegrationTest,AdminTeacherControllerIntegrationTest,AttendanceControllerIntegrationTest"`: `Tests run: 115, Failures: 0, Errors: 0, Skipped: 0` (Exit code: 0).

---

### Student Enrollment Management
- **Status**: Completed & Verified
- **Summary**:
  - Implemented Admin-only Student Enrollment Management linking eligible students to course offerings (`enrollments`).
  - Backend capabilities implemented in `AdminAcademicStructureService` & `AdminAcademicStructureController`:
    - `GET /api/admin/academic-structure/offerings/{offeringId}/enrollments`: List enrolled students for a course offering with student ID, full name, credits, enrollment status, and enrollment date.
    - `POST /api/admin/academic-structure/offerings/{offeringId}/enrollments`: Enroll an eligible student into a course offering.
      - Validates student existence and active status.
      - Validates course offering existence and active academic term.
      - Enforces program match between student and course.
      - Enforces academic term match between student's current term and offering's term (mirroring DB trigger `fn_validate_enrollment_integrity`).
      - Prevents duplicate enrollments with HTTP 409 Conflict; reactivates dropped enrollments to active status.
    - `DELETE /api/admin/academic-structure/offerings/{offeringId}/enrollments/{studentProfileId}`: Safely remove an enrollment, strictly blocked with HTTP 409 Conflict if historical academic records exist (attendance records, assignment submissions, or assignment submission histories).
    - `GET /api/admin/academic-structure/students/{studentProfileId}/enrollments`: List all enrollments for a specific student.
    - `GET /api/admin/academic-structure/enrollments`: General queryable enrollment listing (optional `offeringId` / `studentProfileId` filters).
    - `POST /api/admin/academic-structure/enrollments`: Root enrollment endpoint accepting request payload.
    - `DELETE /api/admin/academic-structure/enrollments/{enrollmentId}`: Direct enrollment deletion by primary ID with identical historical record protection.
    - Updated `CourseOfferingResponse` with `enrolledCount` field reflecting active enrollments.
    - Zero database migrations added; leveraged existing `enrollments` schema and database constraints.
  - Backend integration tests:
    - Added 25 comprehensive integration tests in `AdminStudentEnrollmentIntegrationTest` covering role authorization, invalid references, inactive students, inactive terms, program mismatches, term mismatches, duplicate enrollments, dropped enrollment reactivation, safe removal with zero records, and 409 conflict enforcement when attendance records, submissions, or submission histories exist.
  - Flutter frontend:
    - Updated `AdminAcademicStructureScreen` course offering cards to render `# ENROLLED` count badge, Student Enrollments roster section, `+ Enroll Student` button, and `View Roster` bottom sheet action.
    - Implemented `_EnrollStudentFormDialog` with live searchable active student dropdown, program compatibility hint, error banner, and loading states.
    - Implemented `_ManageEnrollmentsBottomSheet` listing enrolled students with status badges, student ID, and safe removal flow with confirmation dialog.
    - Updated `AdminDashboardScreen` student cards with `Enrolled Courses` popup menu item opening a modal bottom sheet listing courses enrolled by that student (`_showStudentEnrollmentsModal`).
    - Added comprehensive unit and widget tests across models, repository, screen, and dashboard (114 passing tests in admin suite).
- **Files Created / Modified**:
  - `backend/src/main/java/com/campuslms/dto/admin/EnrollmentResponse.java` (created)
  - `backend/src/main/java/com/campuslms/dto/admin/EnrollStudentRequest.java` (created)
  - `backend/src/main/java/com/campuslms/dto/admin/CourseOfferingResponse.java` (modified - added `enrolledCount`)
  - `backend/src/main/java/com/campuslms/repository/EnrollmentRepository.java` (modified - added finder and count queries)
  - `backend/src/main/java/com/campuslms/repository/AttendanceRecordRepository.java` (modified - added `existsByCourseOfferingIdAndStudentProfileId`)
  - `backend/src/main/java/com/campuslms/repository/AssignmentSubmissionRepository.java` (modified - added `existsByCourseOfferingIdAndStudentProfileId`)
  - `backend/src/main/java/com/campuslms/repository/AssignmentSubmissionHistoryRepository.java` (modified - added `existsByCourseOfferingIdAndStudentProfileId`)
  - `backend/src/main/java/com/campuslms/service/AdminAcademicStructureService.java` (modified - implemented enrollment methods, validations, and historical safety checks)
  - `backend/src/main/java/com/campuslms/controller/AdminAcademicStructureController.java` (modified - added enrollment endpoints)
  - `backend/src/test/java/com/campuslms/admin/AdminStudentEnrollmentIntegrationTest.java` (created - 25 integration tests)
  - `frontend/lib/src/features/admin/models/admin_academic_structure_models.dart` (modified - added `AdminEnrollmentModel`, `EnrollStudentRequest`, `enrolledCount`)
  - `frontend/lib/src/features/admin/repositories/admin_academic_structure_repository.dart` (modified - added enrollment repository methods)
  - `frontend/lib/src/features/admin/screens/admin_academic_structure_screen.dart` (modified - added enrolled count badge, enroll student dialog, roster bottom sheet)
  - `frontend/lib/src/features/admin/screens/admin_dashboard_screen.dart` (modified - added Enrolled Courses modal for students)
  - `frontend/test/features/admin/admin_academic_structure_models_test.dart` (modified - added model serialization tests)
  - `frontend/test/features/admin/admin_academic_structure_repository_test.dart` (modified - added HTTP repository tests)
  - `frontend/test/features/admin/admin_academic_structure_screen_test.dart` (modified - added 4 widget tests for enrollment management)
  - `frontend/test/features/admin/admin_dashboard_screen_test.dart` (modified - added mock & widget tests for Enrolled Courses sheet)
  - `docs/DECISION_LEDGER.md` (updated)
  - `docs/PROJECT_PROGRESS.md` (updated)
- **Commands Executed & Verified Results**:
  1. `.\mvnw.cmd test "-Dtest=AdminStudentEnrollmentIntegrationTest"`: `Tests run: 25, Failures: 0, Errors: 0, Skipped: 0` (Exit code: 0).
  2. `.\mvnw.cmd test "-Dtest=AdminTeacherAssignmentIntegrationTest,AdminAcademicStructureControllerIntegrationTest,AdminStudentControllerIntegrationTest,AdminTeacherControllerIntegrationTest,AttendanceControllerIntegrationTest"`: `Tests run: 115, Failures: 0, Errors: 0, Skipped: 0` (Exit code: 0).
  3. `flutter analyze`: `No issues found! (ran in 5.4s)` (Exit code: 0).
  4. `flutter test test/features/admin/admin_academic_structure_models_test.dart test/features/admin/admin_academic_structure_repository_test.dart test/features/admin/admin_academic_structure_screen_test.dart test/features/admin/admin_dashboard_screen_test.dart`: `00:13 +114: All tests passed!` (Exit code: 0).

---

## Next Approved Step
- Student Enrollment Management is fully complete and verified. Stop and await user approval before starting another phase.


