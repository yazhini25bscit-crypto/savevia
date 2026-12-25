# Savevia (சேவியா)

> **Government Scheme Made Simple** — Bilingual (English & Tamil) Offline-First Citizen Government Services Mobile Application

---

## Application Name & Overview

- **Application Name:** Savevia (`com.savevia.savevia`)
- **Tagline:** Government Scheme Made Simple
- **Version:** `1.0.0+1`
- **Category:** Government Services / Civic Utility
- **Supported Languages:** English (`EN`) and Tamil (`தமிழ்`) with instant UI switching and persistent preference storage

Savevia helps citizens discover, evaluate, prepare for, compare, and track State (Tamil Nadu e-Sevai / Welfare) and Central Government schemes in one unified, accessible, offline-ready Flutter application.

---

## Category

- **Primary Category:** Government Services
- **Supported Service Domains:** Education, Agriculture, Healthcare, Women Welfare, Employment, Housing, Senior Citizens, Identity Documents, Land & Revenue, Welfare Pensions, and Transport.

---

## Objectives

1. **Simplify Scheme Discovery:** Centralize curated state and central government scheme details (benefits, eligibility, fees, processing timelines, and official portal URLs) into clean bilingual cards searchable by keyword, department, or category.
2. **Pre-Verify Citizen Eligibility:** Reduce rejected applications by allowing citizens to test their eligibility upfront based on age, annual family income, occupation, and state of residence.
3. **Streamline Document Preparation:** Provide per-scheme interactive document checklists with automatic local progress saving and step-by-step official portal filing guidance.
4. **Ensure Bilingual & Offline Accessibility:** Offer complete English and Tamil localization, Guest mode access, Light/Dark themes, and persistent on-device SQLite storage so citizens can review schemes without active internet connectivity.
5. **Keep Citizens Informed Safely:** Deliver configurable local reminders for daily scheme updates, saved schemes, pending checklist documents, and verified application milestones.

---

## Key Features

- **Animated Branded Splash & 3-Step Onboarding:** Introduces scheme search, bookmarking/eligibility checks, and document checklists with immediate `EN / தமிழ்` switching.
- **Authentication & Guest Mode:** Citizen Sign In, Account Registration, 2-step Forgot Password recovery, field validation, salted cryptographic password hashing, and offline Guest Citizen Access.
- **Civic Home Dashboard:** Blue-White-Green Material 3 gradient header, live search bar, notification badge, quick action tiles (Apply Now, Track ID, e-Sevai Guidance, Document Checklist), Eligibility Checker banner, category browser, saved schemes strip, civic snapshot stats, and popular schemes.
- **Multilingual Search & Category Filtering:** Filter across 11 service categories or search across names, departments, descriptions, and bilingual keywords.
- **Detailed Scheme View & Comparison:** View benefits, eligibility rules, fee/duration metadata pills, interactive document checkboxes, numbered application steps, verified dates, copyable official government portal links (`https://...`), and side-by-side comparison between any two schemes.
- **Bookmarks & Saved Schemes Manager:** Save or undo-remove schemes with search, category chips, free-scheme filter, and bulk clear confirmation.
- **Interactive Eligibility Checker & Document Checklist:** Rule-based eligibility matcher (`age`, `annualIncome`, `occupation`, `state`) and persistent document readiness tracker with reset controls.
- **Activity Tracker & Application Guidance:** Tracks bookmarked readiness, application request status (`Submitted`, `In Review`, `Approved`), offline filing progress, and user activity history logs.
- **Automatic Local Notifications:** Permission handling, master enable/disable switch, daily reminder time picker, per-category toggles (`Daily`, `Saved Updates`, `Pending Docs`, `Deadlines`), notification history center, and Android boot-safe scheduling.
- **Help, FAQ & Profile Settings:** Searchable categorized FAQ in English and Tamil with e-Sevai helpline support (`1800-425-1333`), Profile Editing, Dark Mode toggle, Privacy Policy page, and Logout confirmation.

---

## Target End Users

- **Students & Youth:** Checking scholarships (`Post Matric`, higher-education aid) and skill/employment programs.
- **Farmers & Rural Citizens:** Checking agricultural subsidies, land/patta records (`e-Adangal / Patta Chitta`), and e-Sevai certificates.
- **Women & Families:** Discovering maternity, family ration (`TNPDS`), housing (`PMAY`), and welfare assistance schemes.
- **Senior Citizens & Vulnerable Groups:** Accessing age-based welfare pensions, healthcare insurance cards, and simplified Tamil guidance.
- **First-Time Digital / e-Sevai Users:** Preparing exact required documents offline before visiting an e-Sevai center or official government portal.

---

## Technologies Used

| Layer | Technology / Package |
|---|---|
| **Framework** | Flutter `3.50.3` (Channel `stable`, Material 3 UI via `material_ui: ^1.1.0`) |
| **Language** | Dart (`^3.14.3`) |
| **Relational Database** | SQLite via `sqflite: ^2.4.8` & `path: ^1.9.1` |
| **Preferences Fallback** | `shared_preferences: ^2.5.6` |
| **Notifications & Scheduling** | `flutter_local_notifications: ^23.2.0` & `timezone: ^0.11.2` (`Asia/Kolkata`) |
| **Security / Hashing** | `crypto: ^3.0.8` (16-byte random salt + 10,000-iteration HMAC-SHA256 + constant-time compare) |
| **UI Icons & Assets** | Material Design Icons & `cupertino_icons: ^1.0.8` |
| **Android Target** | Gradle `9.x`, Kotlin JVM 17, `compileSdk = 37`, Core Library Desugaring (`desugar_jdk_libs:2.1.4`) |

---

## Database & Security Architecture

Savevia uses **`SaveviaDatabase`** ([`Source-Code/lib/data/database/savevia_database.dart`](Source-Code/lib/data/database/savevia_database.dart)) backed by an on-device **SQLite** database (`savevia_app.db`, schema v2) with a structured `SharedPreferences` fallback for Web and headless widget tests:

### SQLite Tables
1. **`users`**: Stores citizen profiles (`id`, `full_name`, `contact` unique normalized email/mobile, `password_hash`, `password_salt`, `is_guest`, `created_at`, `updated_at`).
2. **`schemes`**: Stores 13 verified bilingual government schemes, JSON-encoded English/Tamil documents, benefits, steps, keywords, official portals, and verification dates.
3. **`bookmarks`**: Per-user bookmarked scheme IDs (`PRIMARY KEY (user_contact, scheme_id)`).
4. **`checklists`**: Per-user, per-scheme checked document indices stored as JSON (`PRIMARY KEY (user_contact, scheme_id)`).
5. **`preferences`**: Key-value persistence for selected language (`en` / `ta`), dark mode theme, and stored notification metadata.
6. **`tracked_applications`**: Per-user scheme drafts and status progress (`submitted`, `inReview`, `approved`).
7. **`activity_history`**: Chronological bilingual audit log of registrations, sign-ins, profile updates, bookmarks, checklists, application updates, and sign-outs.

### Security Measures
- **Never stores plaintext passwords:** Every password uses a unique 16-byte `Random.secure()` URL-safe salt and 10,000 iterations of HMAC-SHA256 (`PasswordHasher`), verified with constant-time byte comparison (`_constantTimeEquals`).
- **Parameterized SQL queries:** All SQLite reads and writes use `?` bound arguments to prevent SQL injection.
- **User data isolation:** Bookmarks, checklists, tracked applications, and activity logs are strictly partitioned by `user_contact` (`guest` sessions remain isolated from registered citizen accounts).

---

## Technical Workflow

```text
+-------------------------------------------------------------------------+
| 1. SplashScreen (Animated Logo + Tagline)                               |
|    -> Loads SaveviaDatabase preferences (language, dark mode, schemes)  |
+-------------------------------------------------------------------------+
                                   |
                                   v
+-------------------------------------------------------------------------+
| 2. OnboardingScreen (3 Bilingual Slides + EN/தமிழ் Toggle)              |
+-------------------------------------------------------------------------+
                                   |
                                   v
+-------------------------------------------------------------------------+
| 3. Auth Shell: LoginScreen / RegistrationScreen / ForgotPassword / Guest |
|    -> Verified against SaveviaDatabase (salted HMAC-SHA256)             |
+-------------------------------------------------------------------------+
                                   |
                                   v
+-------------------------------------------------------------------------+
| 4. Main Navigation Shell (5 Tabs + Top-Level Pushed Utility Flows)      |
|   |-- Home Tab: Search, Quick Actions, Eligibility Card, Categories     |
|   |-- Services Tab: 11 Category Filters, Bilingual Search, Compare      |
|   |-- Saved Tab: Bookmarked Schemes, Search & Fee Filters               |
|   |-- Track Tab: Application Progress & Activity History Timeline       |
|   |-- Profile Tab: Edit Profile, EN/தமிழ், Dark Mode, Notifications,    |
|   |                Help & FAQ, Privacy Policy, Confirmed Logout         |
|                                                                         |
|   Pushed Flows: SchemeDetails -> Compare / Start Application            |
|                 EligibilityChecker | DocumentChecklist | Guidance       |
|                 NotificationsCenter (History & Local Reminder Schedules)|
+-------------------------------------------------------------------------+
```

---

## Project Structure

```text
Common-Template/
├── README.md                              # Complete project documentation (this file)
├── CHANGELOG.md                           # Commit & progression log
├── PROMPT.md                              # Build workflow guide
├── apk/
│   ├── README.md
│   └── savevia-1.0.0.apk                  # Verified Android release APK build
├── assets/                                # Screenshots & media assets
└── Source-Code/                           # Flutter application project root
    ├── pubspec.yaml
    ├── android/                           # Android Gradle config, Manifest & receivers
    ├── lib/
    │   ├── main.dart
    │   ├── app.dart
    │   ├── core/                          # Colors, theme, localization, security, notifications, utils
    │   ├── data/                          # SQLite database, models, curated scheme/FAQ repositories
    │   └── presentation/                  # Auth, main tabs, utility screens & reusable widgets
    └── test/                              # Unit, DB, localization, notification & widget tests
```

---

## Installation & Build Instructions

### Prerequisites
- Flutter SDK (`3.50.3` or compatible stable release)
- Dart SDK (`^3.14.3`)
- Android Studio / Android SDK (with Android API 37 platform & JDK 17 for Android builds)

### 1. Run from Source
```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run
```

To preview quickly in Chrome Web:
```powershell
cd Source-Code
flutter run -d chrome --web-port=8080
```

### 2. Build Release APK
```powershell
cd Source-Code
flutter build apk --release
```
Generated build output:
- `Source-Code/build/app/outputs/flutter-apk/app-release.apk`
- Copied release artifact: `apk/savevia-1.0.0.apk`

### 3. Install APK on an Android Device
Enable **USB Debugging** (Developer Options) or transfer the APK directly to your Android phone:
```powershell
adb install -r apk\savevia-1.0.0.apk
```
Or install from `Source-Code/`:
```powershell
cd Source-Code
flutter install --release
```

### Demo Sign-In Credentials
- **Email / Contact:** `citizen@savevia.in`
- **Password:** `Savevia123`
- Or tap **Continue as Guest** on the Sign In screen for immediate offline browsing.
