# Daily Crew — Mobile Client (Flutter)

Private daily photo-challenge mobile application for small friend groups (**Crews**), developed for **Mobile Application Development (CO3043)** at Ho Chi Minh City University of Technology (HCMUT).

---

## 1. Project Overview

**Daily Crew** centers on a private daily photo ritual:
- **One Crew Prompt per UTC Day:** Each crew has at most one active photo challenge per UTC date.
- **Give-to-Get Privacy:** Other members' photos for today remain hidden until the current member submits their own photo.
- **Confirmed Submission & Replacement:** Client-side image normalization (EXIF orientation, longest edge `<= 1280 px`, JPEG `<= 300 KB`) with explicit confirmation before replacing today's photo.
- **4-Tab Navigation Shell:** `Home`, `Timeline` (calendar history), `Crew` (create/join/invite), and `Profile`.

> For full requirements, architecture, ERD, and traceability, see [SPECIFICATION_DOCUMENT.md](./SPECIFICATION_DOCUMENT.md) and [SYSTEM_DOCUMENTATION.md](./SYSTEM_DOCUMENTATION.md).

---

## 2. Tech Stack

| Technology | Purpose |
| :--- | :--- |
| **Flutter & Dart (`^3.12.2`)** | Cross-platform mobile UI (primary target: Android API 29+) |
| **Riverpod (`flutter_riverpod`)** | State management & dependency injection |
| **GoRouter (`go_router`)** | Declarative routing & 4-tab navigation shell |
| **Dio (`dio`)** | Versioned REST API client (`/api/v1`) & multipart photo upload |
| **Flutter Secure Storage** | Encrypted local storage for access/refresh tokens |
| **Image Picker / Camera / Image** | Contextual photo capture/selection & JPEG compression |
| **Permission Handler** | Runtime camera permission requested only when Camera is chosen |

---

## 3. Project Structure (`lib/` & `test/`)

```text
lib/
├── main.dart                     # App entry point & ProviderScope
├── app/                          # App shell, GoRouter configuration, dark-mode theme
├── core/
│   ├── config/api_config.dart    # API base URL & --dart-define=API_BASE_URL
│   └── ...                       # Network client, token storage, shared utilities
├── data/                         # Repositories, DTOs, API data sources
└── features/
    ├── auth/                     # Register, sign-in, session restoration
    ├── home/                     # Crew selector & today's challenge board
    ├── challenges/               # Daily prompt detail & owner prompt authoring
    ├── photo/                    # Camera/picker, preview, JPEG compression & upload
    ├── timeline/                 # Calendar history & read-only past challenges
    ├── profile/                  # Display name, session & sign-out
    ├── shell/                    # 4-tab bottom navigation shell (Home, Timeline, Crew, Profile)
    └── notifications/            # Future scope placeholder (disabled in MVP)

test/
├── widget_test.dart              # Widget tests for core UI flows
└── unit/
    ├── image_compressor_test.dart # JPEG normalization (<=1280px, <=300KB) unit tests
    └── models_test.dart           # Model & serialization unit tests
```

---

## 4. Prerequisites

- **Flutter SDK** (Dart `^3.12.2`)
- **Android Studio / Android SDK** (API 29+ emulator or physical Android device)
- **Running Backend API** (`Mobile_Application_Development_CO3043_BE`) on port `3000`

---

## 5. Setup & Run Instructions

### 5.1 Install Dependencies

```bash
flutter pub get
```

### 5.2 Backend API URL Configuration

Configured in `lib/core/config/api_config.dart`:
- **Android Emulator (default):** `http://10.0.2.2:3000/api/v1`
- **Web / Desktop (default):** `http://localhost:3000/api/v1`
- **Physical Android Device / Custom Server:** pass `--dart-define=API_BASE_URL`:

```bash
flutter run --dart-define=API_BASE_URL=http://<YOUR_LAN_IP>:3000/api/v1
```

### 5.3 Run the App

```bash
# Android Emulator (ensure backend is running on localhost:3000)
flutter run

# Web demo
flutter run -d chrome
```

---

## 6. Build APK (Installable Release)

```bash
# Release APK pointing to local emulator backend (or pass your hosted API_BASE_URL)
flutter build apk --release

# Release APK with custom API URL for physical devices
flutter build apk --release --dart-define=API_BASE_URL=http://<YOUR_LAN_IP>:3000/api/v1
```

Output APK location: `build/app/outputs/flutter-apk/app-release.apk`

---

## 7. Testing & Static Analysis

```bash
# Run all unit and widget tests
flutter test

# Run static analyzer
flutter analyze
```

---

## 8. Security & Architecture Notes

- Access and refresh tokens are stored exclusively in `flutter_secure_storage` (never in plain preferences or logs).
- Camera permission is requested contextually only when the user selects camera capture; gallery selection uses the system picker.
- No database credentials, signing secrets, or server filesystem paths are embedded in the mobile client.
