# OpenSentinel 🛡️
> **Open-Source Edge Surveillance & Mission Control Platform**  
> Nền tảng giám sát biên thông minh và điều hành tác nghiệp thời gian thực cục bộ, đa nền tảng (Android, Windows Desktop & Web).

<p align="left"><a href="https://github.com/huyvubui1609/opensentinel/actions/workflows/ci.yml"><img src="https://github.com/huyvubui1609/opensentinel/actions/workflows/ci.yml/badge.svg" height="20" style="height: 20px; vertical-align: middle;" alt="CI Pipeline" /></a> <a href="LICENSE"><img src="https://img.shields.io/badge/License-PolyForm-orange.svg" height="20" style="height: 20px; vertical-align: middle;" alt="License" /></a> <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.41+-02569B.svg" height="20" style="height: 20px; vertical-align: middle;" alt="Flutter" /></a> <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.11+-0175C2.svg" height="20" style="height: 20px; vertical-align: middle;" alt="Dart" /></a> <a href="https://drift.simonbinder.eu"><img src="https://img.shields.io/badge/Storage-Drift-blue.svg" height="20" style="height: 20px; vertical-align: middle;" alt="Drift" /></a> <a href="https://webrtc.org"><img src="https://img.shields.io/badge/Streaming-WebRTC-red.svg" height="20" style="height: 20px; vertical-align: middle;" alt="WebRTC" /></a> <img src="https://img.shields.io/badge/Tests-77%20Passed-brightgreen.svg" height="20" style="height: 20px; vertical-align: middle;" alt="Tests" /></p>

---

## 📖 Giới thiệu (Overview)

**OpenSentinel** là một giải pháp mã nguồn mở phi thương mại phục vụ mục đích nghiên cứu, học tập và cộng đồng. Dự án giải quyết hai bài toán công nghệ then chốt:
1. **Tận dụng thiết bị phần cứng cũ (Circularity):** Tái sinh những chiếc smartphone Android cũ thành các camera an ninh biên thông minh (**Edge Node**) với đầy đủ tính năng thu hình WebRTC HD, đo đạc viễn trắc (telemetry), phân tích chuyển động (motion detection) và chế độ tiết kiệm pin màn hình đen (Stealth Mode).
2. **Bảo mật tuyệt đối & Chủ quyền Dữ liệu (Zero-Cloud - NFR-04):** Hoạt động 100% trong mạng cục bộ (LAN / Ad-hoc Wi-Fi Hotspot), tuyệt đối không định tuyến qua máy chủ trung gian hay dịch vụ đám mây của bên thứ ba (`iceServers: []`), mã hóa P2P đầu cuối bằng **DTLS/SRTP**.

<p align="center">
  <img src="docs/assets/opensentinel_demo_preview.svg" alt="OpenSentinel Tactical HUD & Edge Node Demo" width="100%" />
</p>

---

## 🏛️ Kiến trúc hệ thống (System Architecture)

```mermaid
flowchart LR
    subgraph EdgeDevice ["📱 Edge Node (Android Mobile)"]
        Cam["Camera & Mic Engine"]
        Shelf["Embedded Shelf Signaling Server (:8888)"]
        MDNS_Ad["mDNS Service Advertiser (_opensentinel._tcp)"]
        BLE_Ad["BLE Peripheral Advertiser (Proximity Pairing)"]
        Motion["Edge Motion Analytics Isolate (Grayscale Differencing)"]
        Stealth["Stealth Mode (AMOLED 0-nit Black Screen)"]
        RTC_Edge["WebRTC PeerConnection (Streamer / DTLS-SRTP)"]
    end

    subgraph CommandStation ["💻 Command Center (Windows Desktop)"]
        MDNS_Scan["mDNS Discovery Scanner (nsd)"]
        BLE_Client["BLE Central Scanner (WinBle / Proximity Estimator)"]
        RTC_Desk["WebRTC PeerConnection (Multi-view Receiver)"]
        DriftDB["Drift Local Database (SQLite: TrustedNodes, Evidence, Audits)"]
        Recorder["MediaRecorder Engine (MP4 Video & PNG Snapshot)"]
        HUD_UI["Tactical Dark HUD (1x1, 2x2, Focus Grid, OSD Overlay)"]
    end

    subgraph WebObserver ["🌐 Field Monitor (Web Browser)"]
        RTC_Web["WebRTC Client (HTML5 Video Element)"]
        UI_Web["Zero-Install Lightweight HUD"]
    end

    MDNS_Ad -. "Phát hiện thiết bị LAN (:8888)" .-> MDNS_Scan
    BLE_Ad -. "Ghép đôi tầm gần RSSI >= -65dBm" .-> BLE_Client
    Cam --> Motion
    Cam --> RTC_Edge
    Shelf <--> RTC_Desk
    Shelf <--> RTC_Web
    RTC_Edge == "Video/Audio Stream (RTP < 200ms)" ==> RTC_Desk
    RTC_Edge == "Video Stream (RTP)" ==> RTC_Web
    RTC_Desk -- "Điều khiển Actuators (DataChannel)" --> RTC_Edge
    RTC_Edge -- "Telemetry & Cảnh báo Chuyển động (DataChannel)" --> RTC_Desk
    RTC_Desk --> Recorder --> DriftDB
    RTC_Desk --> HUD_UI
    RTC_Web --> UI_Web
```

---

## ✨ Tính năng nổi bật (Key Features)

### 1. Truyền dẫn Video/Audio Siêu độ trễ thấp (< 200ms - Objective O1)
- Trực tiếp qua **WebRTC P2P** mã hóa DTLS/SRTP, không qua cloud relay.
- Tích hợp **Embedded HTTP/WebSocket Signaling Server (`shelf`)** chạy thẳng trên điện thoại Android ở cổng TCP `8888`, giúp các client bắt tay trực tiếp mà không cần server trung gian.
- Cơ chế **Auto-Reconnect (< 5s)** với Exponential Backoff tự động khôi phục luồng stream khi sóng Wi-Fi chập chờn.

### 2. Tự động Nhận diện & Ghép đôi Tầm gần (< 3s - Objective O2)
- **Zero-Config LAN Discovery:** Tự động phát hiện camera qua **mDNS/DNS-SD** (`_opensentinel._tcp`) và gói tin UDP Broadcast Beacon dự phòng (cổng `8889`).
- **Proximity BLE Pairing:** Quét Service UUID BLE và ước tính khoảng cách qua bộ lọc RSSI ($\ge -65\text{dBm} \approx < 2\text{m}$) để xác thực ghép đôi an toàn vật lý, chống kết nối nhầm thiết bị lạ.

### 3. Phân tích Biên & Tối ưu Năng lượng (Edge Analytics & Green Computing - Objective O4)
- **Edge Motion Detection Isolate:** Thuật toán so khớp sai phân độ xám (**Frame Grayscale Differencing**) viết bằng pure Dart, chạy tách biệt trên Dart Isolate chuyên dụng (NFR-03). Phát hiện chuyển động khi tỉ lệ biến đổi $> 15\%$ và phát cảnh báo tức thì qua DataChannel mà không làm giật lag giao diện.
- **Stealth Black Screen Mode:** Chế độ màn hình đen tuyệt đối (AMOLED 0 nit) tắt rendering preview cục bộ trên Android, tiết kiệm **40–60% pin**, duy trì CPU $\le 25\%$ khi stream liên tục.

### 4. Kho Lưu trữ Bằng chứng & Ghi hình Cục bộ (Evidence Vault)
- **Drift ORM (SQLite Native):** Cơ sở dữ liệu type-safe 100% tại compile-time, hỗ trợ Reactive Streams (`watch()`) tự động cập nhật UI thời gian thực khi có sự kiện mới.
- **Ghi hình MP4 & Chụp ảnh Snapshot:** Ghi trực tiếp luồng stream WebRTC thành file `.mp4` và ảnh `.png`, lưu trữ cục bộ tại máy trạm Windows kèm nhãn OSD `● REC` nhấp nháy.
- **Evidence Gallery:** Giao diện xem lại snapshot/video, thông tin kích thước, mã băm SHA-256 và hỗ trợ xóa file vật lý an toàn.

### 5. Trung tâm Điều khiển Chiến thuật (Tactical HUD - Objective O3)
- Giao diện Dark HUD chuẩn công nghiệp (`#0B0F19`), độ tương phản cao đạt chuẩn **WCAG AA** ($\ge 4.5:1$).
- **Multi-View Grid:** Chuyển đổi linh hoạt giữa chế độ Focus $1\times 1$, Lưới $2\times 2$ và Multi-Feed Grid với tốc độ mượt mà 60 FPS.
- **On-Screen Display (OSD):** Lớp phủ thông số viễn trắc thời gian thực với màu sắc cảnh báo động:
  - **FPS:** Xanh ($\ge 28$), Vàng ($15–27$), Đỏ ($< 15$).
  - **Độ trễ (RTT):** Xanh ($< 200\text{ms}$), Vàng ($200–500\text{ms}$), Đỏ ($> 500\text{ms}$).
- **Điều khiển Phần cứng Từ xa (Actuators):** Bật/tắt Flash/Torch, chuyển Camera Trước/Sau, Phóng to/Thu nhỏ (Zoom), kích hoạt Còi báo động khẩn cấp (Siren).

---

## 🛠️ Công nghệ & Kiến trúc (Tech Stack & Architecture)

- **Ngôn ngữ & Framework:** Flutter 3.41+ / Dart 3.11+
- **Kiến trúc Mã nguồn:** Pragmatic Clean Architecture kết hợp BLoC Pattern (`flutter_bloc`)
- **Dart 3 Modernization:** Sử dụng triệt để `sealed class`, Pattern Matching & Exhaustiveness Switch Expressions cho State & Event management.
- **Database & Local Storage:** [Drift ORM](https://drift.simonbinder.eu/) + `drift_flutter` + SQLite Native FFI.
- **P2P Streaming & Protocol:** `flutter_webrtc`, `shelf`, `shelf_web_socket`, `nsd` (mDNS), `universal_ble` / `win_ble`.
- **Dependency Injection:** `get_it` + `injectable`.
- **Background Multithreading:** Dart Isolates (`IsolateHelper.runCompute`) xử lý tách biệt tác vụ nặng (Differencing, Encoding, I/O).

---

## 📂 Cấu trúc dự án (Directory Layout)

```text
opensentinel/
├── android/                   # Native Android host & Camera permissions
├── windows/                   # Windows Desktop runner & C++ capabilities
├── web/                       # Web Field Monitor client
├── docs/                      # Hồ sơ kiến trúc, BRD v1.2.0, Master Roadmap & Phases
│   ├── BRD.md                 # Business Requirements Document
│   ├── ROADMAP.md             # Master Roadmap qua 4 Phases
│   └── phases/                # Chi tiết thực thi từng Phase (0, 1, 2, 3)
├── tool/
│   └── pre_commit_check.ps1   # Script tự động hóa 4 tầng Quality & Security Gate
├── lib/
│   ├── core/                  # Hạ tầng dùng chung
│   │   ├── constants/         # Default ports (8888, 8889), HudStrings, Timeouts
│   │   ├── di/                # Dependency Injection (get_it + injectable)
│   │   ├── network/           # Local IP resolver & network status
│   │   ├── platform/          # PlatformDetector & Role resolution (Android/Win/Web)
│   │   ├── theme/             # Tactical Dark Theme & OSD dynamic color coding
│   │   └── utils/             # AppLogger & IsolateHelper (NFR-03)
│   ├── features/
│   │   ├── app_role/          # Role Cubit & Multiplatform HUD views (Desktop/Edge/Web)
│   │   ├── discovery/         # mDNS (nsd) & BLE proximity scanner
│   │   ├── streaming/         # WebRTC PeerConnection, Local Shelf Signaling Server, Multi-view Grid
│   │   ├── telemetry/         # DataChannel actuators, Edge Motion Analytics Isolate, Siren, Battery
│   │   └── local_storage/     # Drift Database, Evidence Recording (MP4/PNG), Evidence Gallery
│   └── main.dart              # Entrypoint ứng dụng
└── test/                      # 77 Unit & Widget tests (100% green coverage)
```

---

## 🚀 Hướng dẫn cài đặt & Khởi chạy (Quickstart)

### Yêu cầu môi trường (Prerequisites)
* **Flutter SDK:** $\ge 3.41.0$ (kèm Dart SDK $\ge 3.11$)
* **Android:** Thiết bị thật chạy Android 8.0+ (khuyến nghị cho Edge Node) hoặc Android Emulator
* **Windows:** Windows 10/11 x64 (Visual Studio C++ Desktop Development workload)
* **Web:** Google Chrome, Microsoft Edge hoặc Safari

### 1. Cài đặt Dependencies
```powershell
flutter pub get
```

### 2. Sinh mã nguồn tự động (DI & Drift ORM)
```powershell
dart run build_runner build --delete-conflicting-outputs
```

### 3. Khởi chạy theo từng vai trò (Roles)

* **Khởi động trên Android (Edge Node Camera):**
  ```powershell
  flutter run -d <android-device-id>
  ```
* **Khởi động trên Windows (Command Center Console):**
  ```powershell
  flutter run -d windows
  ```
* **Khởi động trên Web (Field Monitor):**
  ```powershell
  flutter run -d chrome
  ```

### 4. Đóng gói Ứng dụng Windows (MSIX Packaging)

Dự án hỗ trợ đóng gói định dạng tiêu chuẩn **Windows MSIX** phục vụ triển khai môi trường sản xuất hoặc cài đặt trực tiếp trên máy trạm Windows:
```powershell
# Yêu cầu kích hoạt Windows Developer Mode (hỗ trợ symlinks: start ms-settings:developers)
dart run msix:create
```
File cài đặt `.msix` hoàn chỉnh kèm chứng chỉ số và quyền truy cập phần cứng (`webcam`, `microphone`, `privateNetworkClientServer`, `bluetooth`) sẽ được tự động xuất ra thư mục `build/windows/x64/runner/Release/`.

---

## 🛡️ Kiểm thử & Đảm bảo Chất lượng (Quality & Security Gate)

Dự án áp dụng quy trình kiểm soát chất lượng 4 bước tự động hóa nghiêm ngặt trước khi commit hoặc push mã nguồn:

```powershell
powershell -ExecutionPolicy Bypass -File ./tool/pre_commit_check.ps1
```

1. **Vệ sinh Git & Bí mật:** Kiểm tra chống rò rỉ file cấu hình, khóa bảo mật (`.env*`, `*.key`) và file media (`*.mp4`, `*.db`).
2. **Zero-Cloud Enforcement:** Xác thực WebRTC cấu hình `iceServers: []`, tuyệt đối không gửi frame ra Internet.
3. **Phân tích Tĩnh (Static Analysis):** Đạt **0 errors, 0 warnings** trên toàn bộ codebase (`flutter analyze`).
4. **Kiểm thử Tự động (Automated Testing):** Bộ kiểm thử gồm **77 unit & widget tests** đạt **100% Pass** (`flutter test --no-pub`).

---

## 📜 Tài liệu Tham khảo (Documentation)
* [Tài liệu Yêu cầu Nghiệp vụ (BRD v1.2.0)](docs/BRD.md)
* [Kế hoạch Thực thi Tổng thể (Master Roadmap)](docs/ROADMAP.md)
* [Tài liệu Giai đoạn 0: Khung Kiến trúc & DI](docs/phases/PHASE_0_ARCHITECTURE_FOUNDATION.md)
* [Tài liệu Giai đoạn 1: WebRTC Streaming & Signaling Cục bộ](docs/phases/PHASE_1_CORE_STREAMING.md)
* [Tài liệu Giai đoạn 2: Khám phá mDNS, Điều khiển Viễn trắc & Multi-Grid](docs/phases/PHASE_2_DISCOVERY_TELEMETRY.md)
* [Tài liệu Giai đoạn 3: Proximity BLE, Drift Vault & Edge Analytics](docs/phases/PHASE_3_BLE_EVIDENCE_ANALYTICS.md)

---

## 📄 Bản quyền (License)
Phát hành theo giấy phép [PolyForm Noncommercial License 1.0.0](LICENSE) - Cho phép tự do sử dụng, nghiên cứu, học tập và phát triển phi thương mại. Nghiêm cấm mọi hình thức sử dụng vì mục đích thương mại hoặc trục lợi tài chính.
