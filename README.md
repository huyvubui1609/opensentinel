# OpenSentinel
> **Source-available edge surveillance and local command station platform**
> Real-time local surveillance, edge motion analytics, and telemetry station supporting Android, Windows Desktop, and Web.

**[English](README.md) | [Tiếng Việt](README.vi.md)**

<p align="left">
  <a href="https://github.com/huyvubui1609/opensentinel/actions/workflows/ci.yml"><img src="https://github.com/huyvubui1609/opensentinel/actions/workflows/ci.yml/badge.svg" height="20" style="height: 20px; vertical-align: middle;" alt="CI Pipeline" /></a>
  <a href="https://github.com/huyvubui1609/opensentinel/releases"><img src="https://img.shields.io/badge/Release-v0.1.0--alpha1-blue.svg" height="20" style="height: 20px; vertical-align: middle;" alt="Release" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-PolyForm-orange.svg" height="20" style="height: 20px; vertical-align: middle;" alt="License" /></a>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.41+-02569B.svg" height="20" style="height: 20px; vertical-align: middle;" alt="Flutter" /></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.11+-0175C2.svg" height="20" style="height: 20px; vertical-align: middle;" alt="Dart" /></a>
  <a href="https://drift.simonbinder.eu"><img src="https://img.shields.io/badge/Storage-Drift-blue.svg" height="20" style="height: 20px; vertical-align: middle;" alt="Drift" /></a>
  <a href="https://webrtc.org"><img src="https://img.shields.io/badge/Streaming-WebRTC-red.svg" height="20" style="height: 20px; vertical-align: middle;" alt="WebRTC" /></a>
  <img src="https://img.shields.io/badge/Tests-77%20Passed-brightgreen.svg" height="20" style="height: 20px; vertical-align: middle;" alt="Tests" />
</p>

---

## Overview

**OpenSentinel** is a local-first edge video surveillance and tactical command station designed for low-latency monitoring over local area networks. The project solves two engineering challenges:

1. **Repurposing Legacy Hardware:** Transforms older Android smartphones into autonomous edge camera nodes with WebRTC video/audio streaming, hardware telemetry, motion detection isolates, and 0-nit stealth black screen mode.
2. **Zero-Cloud Data Sovereignty:** Functions exclusively over LAN or isolated Wi-Fi hotspots without external cloud relays or third-party signaling (`iceServers: []`). P2P media streams are encrypted end-to-end via **DTLS/SRTP**.

> 📦 **Release Builds:** Download prebuilt binaries from the [v0.1.0-alpha1 Release](https://github.com/huyvubui1609/opensentinel/releases/tag/v0.1.0-alpha1):
> - **Android Edge Node:** [`opensentinel-android-edge-node.apk`](https://github.com/huyvubui1609/opensentinel/releases/download/v0.1.0-alpha1/opensentinel-android-edge-node.apk)
> - **Windows Command Center:** [`opensentinel-windows-installer.msix`](https://github.com/huyvubui1609/opensentinel/releases/download/v0.1.0-alpha1/opensentinel-windows-installer.msix) (or [standalone zip](https://github.com/huyvubui1609/opensentinel/releases/download/v0.1.0-alpha1/opensentinel-windows-command-center.zip))
> - **Web Field Monitor:** [`opensentinel-web-monitor.zip`](https://github.com/huyvubui1609/opensentinel/releases/download/v0.1.0-alpha1/opensentinel-web-monitor.zip)

<p align="center">
  <img src="docs/assets/opensentinel_demo_preview.svg" alt="OpenSentinel Tactical HUD & Edge Node Demo" width="100%" />
</p>

---

## System Architecture

```mermaid
flowchart LR
    subgraph EdgeDevice ["Edge Node (Android Mobile)"]
        Cam["Camera & Mic Engine"]
        Shelf["Embedded Shelf Signaling Server (:8888)"]
        MDNS_Ad["mDNS Service Advertiser (_opensentinel._tcp)"]
        BLE_Ad["BLE Peripheral Advertiser (Proximity Pairing)"]
        Motion["Edge Motion Analytics Isolate (Grayscale Differencing)"]
        Stealth["Stealth Mode (AMOLED 0-nit Black Screen)"]
        RTC_Edge["WebRTC PeerConnection (Streamer / DTLS-SRTP)"]
    end

    subgraph CommandStation ["Command Center (Windows Desktop)"]
        MDNS_Scan["mDNS Discovery Scanner (nsd)"]
        BLE_Client["BLE Central Scanner (WinBle / Proximity Estimator)"]
        RTC_Desk["WebRTC PeerConnection (Multi-view Receiver)"]
        DriftDB["Drift Local Database (SQLite: TrustedNodes, Evidence, Audits)"]
        Recorder["MediaRecorder Engine (MP4 Video & PNG Snapshot)"]
        HUD_UI["Tactical Dark HUD (1x1, 2x2, Focus Grid, OSD Overlay)"]
    end

    subgraph WebObserver ["Field Monitor (Web Browser)"]
        RTC_Web["WebRTC Client (HTML5 Video Element)"]
        UI_Web["Web HUD"]
    end

    MDNS_Ad -. "LAN Discovery (:8888)" .-> MDNS_Scan
    BLE_Ad -. "Proximity Pairing RSSI >= -65dBm" .-> BLE_Client
    Cam --> Motion
    Cam --> RTC_Edge
    Shelf <--> RTC_Desk
    Shelf <--> RTC_Web
    RTC_Edge == "Video/Audio Stream (RTP < 200ms)" ==> RTC_Desk
    RTC_Edge == "Video Stream (RTP)" ==> RTC_Web
    RTC_Desk -- "Control Actuators (DataChannel)" --> RTC_Edge
    RTC_Edge -- "Telemetry & Motion Events (DataChannel)" --> RTC_Desk
    RTC_Desk --> Recorder --> DriftDB
    RTC_Desk --> HUD_UI
    RTC_Web --> UI_Web
```

---

## Key Features

### 1. WebRTC Video & Audio Streaming
- Direct **WebRTC P2P** streaming encrypted via DTLS/SRTP without cloud relays.
- **Embedded Shelf HTTP/WebSocket Signaling Server** operating locally on Android (TCP port `8888`), allowing desktop and web clients to negotiate SDP offers/answers directly.
- **Sub-5s Auto-Reconnect Engine** with exponential backoff for graceful network degradation recovery.

### 2. Zero-Configuration Local Discovery & Pairing
- **mDNS / DNS-SD Service Discovery:** Auto-discovers edge camera nodes via `_opensentinel._tcp` and fallback UDP broadcast beacon (port `8889`).
- **Proximity BLE GATT Pairing:** Scans BLE service advertisement with Kalman-filtered RSSI threshold ($\ge -65\text{dBm} \approx < 2\text{m}$) to enforce physical proximity pairing and prevent unauthorized LAN connections.

### 3. Edge-Side Motion Analytics & Energy Optimization
- **Dart Isolate Motion Detection:** Background grayscale frame differencing running in a dedicated isolate. Fires real-time motion trigger alerts over DataChannel without UI thread jank.
- **Stealth AMOLED Black Screen Mode:** Turns off display rendering on Android to prevent thermal buildup and conserve battery during continuous 24/7 streaming.

### 4. Local Evidence Vault & Media Recording
- **Drift ORM (SQLite Native FFI):** Compile-time type-safe storage with reactive streams (`watch()`) for real-time audit log and trusted node updates.
- **Continuous MP4 & PNG Snapshot Recording:** Local video capture with SHA-256 evidence hashing and atomic file deletion.
- **Evidence Gallery:** Interactive grid reviewing captured video clips, snapshots, and forensic metadata.

### 5. Tactical Command Console (Windows Desktop)
- High-contrast Dark Tactical HUD (`#0B0F19`) targeting 60 FPS rendering.
- **Multi-View Grid Engine:** Smoothly toggles between Focus $1\times 1$, Grid $2\times 2$, and Multi-Feed layouts.
- **On-Screen Display (OSD):** Real-time telemetry overlays with color-coded performance thresholds:
  - **FPS:** Green ($\ge 28$), Amber ($15–27$), Red ($< 15$).
  - **Round-Trip Latency (RTT):** Green ($< 200\text{ms}$), Amber ($200–500\text{ms}$), Red ($> 500\text{ms}$).
- **Hardware Actuator Remote Control:** Remote torch toggling, front/back camera switch, digital zoom, and siren alarm triggers.

---

## Technology Stack

- **Language & Framework:** Flutter 3.41+ / Dart 3.11+
- **Architecture Pattern:** Clean Architecture with BLoC Pattern (`flutter_bloc`)
- **Modern Dart:** Sealed classes, pattern matching, and exhaustive switch expressions for robust state modeling.
- **Database & Storage:** [Drift ORM](https://drift.simonbinder.eu/) + `drift_flutter` + SQLite Native FFI.
- **P2P Protocols:** `flutter_webrtc`, `shelf`, `shelf_web_socket`, `nsd` (mDNS), `universal_ble` / `win_ble`.
- **Dependency Injection:** `get_it` + `injectable`.
- **Concurrency:** Dart Isolates (`IsolateHelper.runCompute`) offloading heavy differencing, encoding, and disk I/O.

---

## Project Structure

```text
opensentinel/
├── android/                   # Native Android host & Camera permissions
├── windows/                   # Windows Desktop runner & C++ capabilities
├── web/                       # Web Field Monitor client
├── docs/                      # Architecture specifications, BRD, and Phase reports
├── lib/
│   ├── core/                  # Contracts, theme, DI, and isolate utilities
│   ├── features/
│   │   ├── app_role/          # Role Cubit & Multiplatform HUD views (Desktop/Edge/Web)
│   │   ├── discovery/         # mDNS (nsd) & BLE proximity scanner
│   │   ├── streaming/         # WebRTC PeerConnection, Local Shelf Server, Grid Layouts
│   │   ├── telemetry/         # DataChannel actuators, Motion Analytics Isolate, Siren
│   │   └── local_storage/     # Drift Database, MP4/PNG Evidence Recording & Gallery
│   └── main.dart              # Universal entrypoint
└── test/                      # 77 unit, widget, and architecture tests
```

---

## Getting Started

### Prerequisites
* **Flutter SDK:** $\ge 3.41.0$ (Dart $\ge 3.11$)
* **Android:** Real device running Android 8.0+ (recommended for Edge Node) or emulator
* **Windows:** Windows 10/11 x64 (Visual Studio C++ Desktop workload)
* **Web:** Modern Chromium / Safari browser

### Run by Platform Role

```powershell
# Fetch dependencies & generate Drift / DI code
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# Launch on Android (Edge Node Camera)
flutter run -d <android-device-id>

# Launch on Windows (Command Center Console)
flutter run -d windows

# Launch on Web (Field Monitor)
flutter run -d chrome
```

---

## Quality Gate & Verification

The repository enforces a 4-step quality gate prior to commit or push:

```powershell
powershell -ExecutionPolicy Bypass -File ./tool/pre_commit_check.ps1
```

1. **Repository Hygiene & Secret Leaks:** Ensures no `.env*`, `*.key`, or binary dump files are committed.
2. **Network Isolation Validation:** Asserts WebRTC configuration maintains `iceServers: []` (zero cloud leakage).
3. **Static Analysis:** Runs `flutter analyze` with zero warnings.
4. **Automated Testing:** Runs the full 77-test suite via `flutter test --no-pub`.

---

## License

Source-available under the [PolyForm Noncommercial License 1.0.0](LICENSE).
