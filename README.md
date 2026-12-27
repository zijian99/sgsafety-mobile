# sgsafety Mobile — Singapore Public Safety & AED Response App (Flutter)

A modern cross-platform **Flutter 3 (Android · iOS · Web)** rewrite of the original NTU CZ2006 Android app ([`zijian99/cz2006-group-project-sgsafety-mobile`](https://github.com/zijian99/cz2006-group-project-sgsafety-mobile)) — built with **FVM**, **GetX**, **Material 3**, and **OpenStreetMap (`flutter_map`)**.

- **Former Project (2022 Android Kotlin)**: [`zijian99/cz2006-group-project-sgsafety-mobile`](https://github.com/zijian99/cz2006-group-project-sgsafety-mobile)
- **Web Companion & Responder Workbench**: [`zijian99/sgsafety-next`](https://github.com/zijian99/sgsafety-next)

---

## Mobile Screenshots

| Sign In & Onboarding | Enriched 400m SOS Home | 2-Leg AED → Casualty Relay |
| :---: | :---: | :---: |
| ![Sign In](docs/screenshots/00-login.png) | ![SOS Home](docs/screenshots/01-sos-home.png) | ![Two-Leg Relay](docs/screenshots/06-two-leg-relay.png) |

| Live Singapore AED Map | 110 BPM CPR Guide & Hotlines | Grouped Settings & CPR Cert |
| :---: | :---: | :---: |
| ![AED Map](docs/screenshots/03-aed-map.png) | ![CPR Guide](docs/screenshots/04-cpr-guide.png) | ![Settings](docs/screenshots/05-profile-cpr-cert.png) |

---

## Key Capabilities

- **Animated Splash & Volunteer Auth Flow (`SplashPage` → `AuthPage`)**
  - Mirrors the original Android `CheckLoginStatusActivity`, `LoginActivity`, and `ForgetPasswordActivity` with a branded animated `sgsafety` intro, **Sign In / Create Account** toggle (full name, email, `+65` SG mobile, password + confirm), **Forgot Password** modal sheet, **Auto-fill Demo**, **Quick Enter**, and persisted session (`Sign Out` in Settings).
- **Enriched 400m SOS Home & Two-Leg AED Relay (`SOS` Tab)**
  - Even without the volunteer drill bar, the home screen stays purposeful with a **live 400m radar status strip**, **1.5s hold-to-alert SOS Drill** (with copyable **SCDF 995 location script**, never invoking `tel:` or `sms:`), **Nearest 24h AED** one-tap action card (`Walk to AED` & total AED count), **110 BPM CPR** & **CPR Cert** quick tiles, and **Singapore Safety Advisories**.
  - **System Notification & Two-Leg Rescue Flow**: `flutter_local_notifications` fires real high-priority Android/iOS system notifications (with an automatic slide-down banner fallback on Web). Tapping the notification opens **Confirm Help (Yes/No)** → **Choose Role** → **Leg 1 (Pick up Nearest AED)** → tap **AED Retrieved** → **Leg 2 (Deliver AED to Casualty)** with 3-point OpenStreetMap route visualization → **Thank You**.
- **Live Singapore AED Radar Map (`AED Map` Tab)**
  - Fetches live SCDF AED registry records from `data.gov.sg` (`Postal_Code`, `Building_Name`, `Location_Description`) and blends them with an audited 24-landmark Singapore fallback dataset + 2-digit postal sector coordinate resolver.
  - Supports **GPS Locate Me** (`geolocator`), 6-digit Singapore postal lookup (OneMap + local sector fallback), `24h Only` & `Operational` filters, 400m radius overlay, distance ranking, and `https://` Google Maps walking directions.
- **Interactive CPR Guide & 110 BPM Metronome (`CPR` Tab)**
  - Smoothly animated 5-step SRFAC-aligned D-R-S-C-AED walkthrough with progress bar, built-in **110 BPM visual chest-compression metronome**, and safe Singapore `995` / `999` / `1777` hotline cards.
- **Grouped Settings, Certification & About/Legal (`Settings` Tab)**
  - Mirrors and upgrades the original Android `ManageProfile` & `About` suite: **CPR/BCLS Certificate** (with future-date expiry validation), **Edit Email**, **Contact Number** (SG 8-digit + Demo OTP), **Change Password**, **400m Alert Radius & 3s Delayed Test Push**, **Emergency Contact (ICE)**, **A11y Display Controls**, **About / Terms / Privacy Policy**, and **Reset Demo Data**.

---

## Development Setup (FVM Managed)

This repository uses **FVM** (`.fvmrc` pinned to `stable`) so Flutter versions stay isolated from global toolchains.

```bash
# 1. Install pinned Flutter version via FVM
fvm install

# 2. Fetch packages
fvm flutter pub get
# (On Windows without Developer Mode symlinks, use: fvm spawn stable pub get)

# 3. Run static analysis & tests
fvm flutter analyze
fvm flutter test

# 4. Run on Android / iOS / Web
fvm flutter run
# Or build release web bundle:
fvm flutter build web --release
```

---

## Tech Stack

- **Framework**: Flutter 3.50+ (Dart 3.14+, Material 3 `material_ui`) managed via **FVM**
- **State Management**: `get` (GetX reactive controllers with `finally`-guarded loading lifecycle)
- **Maps & Location**: `flutter_map` + `latlong2` (OpenStreetMap, zero API key required)
- **Open Data & Networking**: `http` (`data.gov.sg` SCDF AED API + OneMap postal geocoder with offline fallback)
- **Persistence & Links**: `shared_preferences`, `url_launcher` (`https://` whitelist only)

---

> **Emergency Disclaimer**: `sgsafety` is a civic-tech educational & preparedness application and does not replace official Singapore emergency services. In any real life-threatening emergency, manually dial **995 (SCDF)** or **999 (SPF)** on your phone.
