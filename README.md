# sgsafety Mobile — Singapore Public Safety & AED Response App (Flutter)

A modern cross-platform **Flutter 3 (Android · iOS · Web)** rewrite of the NTU CZ2006 Singapore Public Safety mobile app — built with **FVM**, **GetX**, **Material 3**, and **OpenStreetMap (`flutter_map`)**.

Companion to the web landing page and responder workbench at [`zijian99/sgsafety-next`](https://github.com/zijian99/sgsafety-next).

---

## Mobile Screenshots

| 400m SOS Assist Home | Incoming 400m Volunteer Alert | Live Singapore AED Map |
| :---: | :---: | :---: |
| ![SOS Home](docs/screenshots/01-sos-home.png) | ![Nearby Alert](docs/screenshots/02-nearby-alert.png) | ![AED Map](docs/screenshots/03-aed-map.png) |

| 110 BPM CPR Guide & Hotlines | Volunteer Profile & CPR Cert |
| :---: | :---: |
| ![CPR Guide](docs/screenshots/04-cpr-guide.png) | ![Profile](docs/screenshots/05-profile-cpr-cert.png) |

---

## Key Capabilities

- **400m Cardiac Arrest SOS Drill & Dual-Path Volunteer Dispatch (`SOS` Tab)**
  - Hold-to-confirm **1.5s SOS Drill** broadcasts a simulated 400m community alert and prepares a one-tap copyable **SCDF 995 location script** (with safety guard — never invokes `tel:` or `sms:` to prevent accidental real emergency calls).
  - **Volunteer Mode Preview** reproduces the signature two-path rescue workflow: accept an incoming 400m alert, choose **Fetch Nearest 24h AED** or **Go Directly to Start CPR**, follow live OpenStreetMap walking guidance, and complete the mission.
- **Live Singapore AED Radar Map (`AED Map` Tab)**
  - Fetches live SCDF AED registry records from `data.gov.sg` (`Postal_Code`, `Building_Name`, `Location_Description`) and blends them with an audited 24-landmark Singapore fallback dataset + 2-digit postal sector coordinate resolver.
  - Supports 6-digit Singapore postal lookup (OneMap + local sector fallback), `24h Only` & `Operational` filters, 400m radius overlay, distance ranking, and `https://` Google Maps walking directions.
- **Interactive CPR Guide & 110 BPM Metronome (`CPR` Tab)**
  - 5-step SRFAC-aligned D-R-S-C-AED walkthrough with progress bar, built-in **110 BPM visual chest-compression metronome**, and safe Singapore `995` / `999` / `1777` hotline cards.
- **Volunteer Profile, CPR Certification & A11y (`Profile` Tab)**
  - Manage BCLS/CPR certificate details persisted locally via `SharedPreferences`, adjust text scale (`Normal` / `Large` / `XL`), toggle high-contrast borders, and reset demo data anytime.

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
