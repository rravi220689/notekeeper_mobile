# 🚀 NoteKeeper Mobile

A modern, glassmorphic cross-platform **NoteKeeper Mobile App** built with **Flutter**. Synchronized in design, features, authentication, and REST API functionality with **NoteKeeper Web**.

---

## 📋 Features

- 🎨 **Modern Glassmorphic UI**: Glass cards, radial ambient gradients, smooth micro-interactions, and instant **Dark/Light Mode** switching.
- 🔐 **Real REST API Authentication**: Secure JWT access & refresh tokens via Django REST API (`/api/auth/login/`, `/api/auth/register/`, `/api/auth/refresh/`).
- ⚡ **Bi-Directional Auto-Sync**: Seamless offline-first operation with local SQLite database + automatic background synchronization with the backend server.
- 📂 **Categories & Tags**: Organize notes into General, Design, Features, Work, Personal, or custom categories.
- 🔍 **Instant Search & Filters**: Search across note titles, contents, and tags; filter by Workspace, Pinned, Archived, or Trash Bin.
- ✉️ **Share via Email**: Send notes directly via email through the backend API.
- 📎 **Attachments Support**: File upload, preview, and download integration.
- 🛠️ **Admin & Diagnostics Suite**: System diagnostics (`/api/status/ping/`), API Base URL configuration, and User Management dashboard.

---

## 🛠️ Step-by-Step Commands Guide

### 1. Initial Setup & Environment Configuration

If running in a terminal where `flutter` or `emulator` is not recognized, run this line in PowerShell to refresh your environment variables:

```powershell
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","User") + ";" + [System.Environment]::GetEnvironmentVariable("Path","Machine")
```

---

### 2. Running the App (Development)

#### Option A: Run on Chrome Web Simulator (Recommended ⭐)
```powershell
flutter run -d chrome
```
*Tip: Once Chrome opens, press `F12` -> `Ctrl + Shift + M` to switch to Pixel 5 / iPhone mobile screen view.*

#### Option B: Run as Windows Native Desktop App
```powershell
flutter run -d windows
```

#### Option C: Run on Android Emulator
1. List available virtual devices:
   ```powershell
   emulator -list-avds
   ```
2. Start the emulator:
   ```powershell
   emulator -avd Pixel_4_API30
   ```
3. Run the app on the active emulator:
   ```powershell
   flutter run -d emulator-5554
   ```

#### Option D: Run with Full Path (If PATH is not refreshed)
- **Chrome Web**:
  ```powershell
  C:\flutter\bin\flutter.bat run -d chrome
  ```
- **Windows Desktop**:
  ```powershell
  C:\flutter\bin\flutter.bat run -d windows
  ```

---

### 3. Code Analysis & Testing

#### Run Code Analysis (Linting & Errors)
```powershell
flutter analyze
```

#### Run Automated Unit & Widget Tests
```powershell
flutter test
```

---

### 4. Building Production Release Bundles

#### Build Web Release
```powershell
flutter build web --release
```
*Output directory:* `build/web/`

#### Build Windows Desktop Executable (.exe)
```powershell
flutter build windows --release
```
*Output directory:* `build/windows/x64/runner/Release/`

#### Build Android APK (For Direct Installation)
```powershell
flutter build apk --release
```
*Output file:* `build/app/outputs/flutter-apk/app-release.apk`

#### Build Android App Bundle (For Google Play Store)
```powershell
flutter build appbundle --release
```
*Output file:* `build/app/outputs/bundle/release/app-release.aab`

---

## 🌐 Server & API Connectivity

The app automatically checks and connects to backend servers in order of priority:
1. `http://rravi.ddns.net:4000` (Production DDNS)
2. `http://rravi.ddns.net:4001` (Secondary Web Port)
3. `http://10.0.2.2:8001` (Android Emulator Localhost)
4. `http://localhost:8001` / `http://127.0.0.1:8001` (Local Dev)

You can also change the API Server Base URL anytime inside the app under **Settings** or **Diagnostics**.

---

## 🔑 Default Credentials

- **Admin Account**: `admin@notekeeper.local` / `Admin@12345`
- **Offline Demo**: Click **Quick Demo Access (Offline)** on the login screen.
