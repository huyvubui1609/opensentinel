# OpenSentinel
> **Source-available edge surveillance platform**
> Nền tảng giám sát biên và điều hành hoạt động thời gian thực trên mạng cục bộ, hỗ trợ Android, Windows Desktop và Web.

**[English](README.md) | [Tiếng Việt](README.vi.md)**

<p align="left"><a href="https://github.com/huyvubui1609/opensentinel/actions/workflows/ci.yml"><img src="https://github.com/huyvubui1609/opensentinel/actions/workflows/ci.yml/badge.svg" height="20" style="height: 20px; vertical-align: middle;" alt="CI Pipeline" /></a> <a href="LICENSE"><img src="https://img.shields.io/badge/License-PolyForm-orange.svg" height="20" style="height: 20px; vertical-align: middle;" alt="License" /></a> <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.41+-02569B.svg" height="20" style="height: 20px; vertical-align: middle;" alt="Flutter" /></a> <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.11+-0175C2.svg" height="20" style="height: 20px; vertical-align: middle;" alt="Dart" /></a> <a href="https://drift.simonbinder.eu"><img src="https://img.shields.io/badge/Storage-Drift-blue.svg" height="20" style="height: 20px; vertical-align: middle;" alt="Drift" /></a> <a href="https://webrtc.org"><img src="https://img.shields.io/badge/Streaming-WebRTC-red.svg" height="20" style="height: 20px; vertical-align: middle;" alt="WebRTC" /></a> <img src="https://img.shields.io/badge/Tests-77%20Passed-brightgreen.svg" height="20" style="height: 20px; vertical-align: middle;" alt="Tests" /></p>

---

## Giới thiệu

**OpenSentinel** là một nền tảng phi thương mại phục vụ nghiên cứu, học tập và cộng đồng. Dự án giải quyết hai bài toán công nghệ:
1. **Tái sử dụng thiết bị cũ:** Dùng smartphone Android cũ làm camera Edge Node, hỗ trợ thu hình WebRTC, telemetry, phát hiện chuyển động và chế độ màn hình đen tiết kiệm pin.
2. **Dữ liệu chạy trong mạng cục bộ:** Hoạt động trên LAN hoặc Wi-Fi hotspot, không chuyển dữ liệu qua dịch vụ đám mây của bên thứ ba (`iceServers: []`). Luồng P2P sử dụng mã hóa **DTLS/SRTP**.

<p align="center">
  <img src="docs/assets/opensentinel_demo_preview.svg" alt="OpenSentinel Tactical HUD & Edge Node Demo" width="100%" />
</p>

---

## Kiến trúc hệ thống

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

## Tính năng chính

### 1. Truyền video và âm thanh WebRTC
- Trực tiếp qua **WebRTC P2P** mã hóa DTLS/SRTP, không qua cloud relay.
- Tích hợp **Embedded HTTP/WebSocket Signaling Server (`shelf`)** chạy thẳng trên điện thoại Android ở cổng TCP `8888`, giúp các client bắt tay trực tiếp mà không cần server trung gian.
- Cơ chế **Auto-Reconnect (< 5s)** với Exponential Backoff tự động khôi phục luồng stream khi sóng Wi-Fi chập chờn.

### 2. Nhận diện và ghép đôi trên mạng cục bộ
- **Tìm thiết bị trên LAN:** Tự động phát hiện camera qua **mDNS/DNS-SD** (`_opensentinel._tcp`) và gói UDP broadcast dự phòng (cổng `8889`).
- **Proximity BLE Pairing:** Quét Service UUID BLE và ước tính khoảng cách qua bộ lọc RSSI ($\ge -65\text{dBm} \approx < 2\text{m}$) để xác thực ghép đôi an toàn vật lý, chống kết nối nhầm thiết bị lạ.

### 3. Phân tích tại thiết bị Edge
 - **Phát hiện chuyển động bằng Isolate:** Thuật toán sai phân khung ảnh xám chạy trên Dart Isolate chuyên dụng (NFR-03). Phát hiện chuyển động khi tỉ lệ thay đổi vượt ngưỡng đã đặt và gửi cảnh báo qua DataChannel.
- **Chế độ màn hình đen:** Tắt phần xem trước trên Android để giảm tải hiển thị khi đang stream.

### 4. Kho lưu trữ bằng chứng và ghi hình cục bộ
- **Drift ORM (SQLite Native):** Cơ sở dữ liệu type-safe 100% tại compile-time, hỗ trợ Reactive Streams (`watch()`) tự động cập nhật UI thời gian thực khi có sự kiện mới.
- **Ghi hình MP4 và ảnh Snapshot:** Ghi luồng stream WebRTC thành file `.mp4` và ảnh `.png`, lưu trữ cục bộ trên máy trạm Windows.
- **Evidence Gallery:** Giao diện xem lại snapshot/video, thông tin kích thước, mã băm SHA-256 và hỗ trợ xóa file vật lý an toàn.

### 5. Trung tâm điều khiển
- Giao diện Dark HUD (`#0B0F19`) với màu sắc tương phản cao.
- **Multi-View Grid:** Chuyển đổi linh hoạt giữa chế độ Focus $1\times 1$, Lưới $2\times 2$ và Multi-Feed Grid với tốc độ mượt mà 60 FPS.
- **On-Screen Display (OSD):** Lớp phủ thông số viễn trắc thời gian thực với màu sắc cảnh báo động:
  - **FPS:** Xanh ($\ge 28$), Vàng ($15–27$), Đỏ ($< 15$).
  - **Độ trễ (RTT):** Xanh ($< 200\text{ms}$), Vàng ($200–500\text{ms}$), Đỏ ($> 500\text{ms}$).
- **Điều khiển Phần cứng Từ xa (Actuators):** Bật/tắt Flash/Torch, chuyển Camera Trước/Sau, Phóng to/Thu nhỏ (Zoom), kích hoạt Còi báo động khẩn cấp (Siren).

---

## Công nghệ

- **Ngôn ngữ & Framework:** Flutter 3.41+ / Dart 3.11+
- **Kiến trúc mã nguồn:** Clean Architecture kết hợp BLoC Pattern (`flutter_bloc`)
- **Dart:** Sử dụng `sealed class`, pattern matching và switch expression để xử lý state và event.
- **Database & Local Storage:** [Drift ORM](https://drift.simonbinder.eu/) + `drift_flutter` + SQLite Native FFI.
- **P2P Streaming & Protocol:** `flutter_webrtc`, `shelf`, `shelf_web_socket`, `nsd` (mDNS), `universal_ble` / `win_ble`.
- **Dependency Injection:** `get_it` + `injectable`.
- **Background Multithreading:** Dart Isolates (`IsolateHelper.runCompute`) xử lý tách biệt tác vụ nặng (Differencing, Encoding, I/O).

---

## Cấu trúc dự án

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
└── test/                      # Unit and widget test suite
```

---

## Hướng dẫn cài đặt và khởi chạy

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

Dự án hỗ trợ đóng gói thành gói **Windows MSIX** để cài đặt trực tiếp trên máy trạm Windows:
```powershell
# Yêu cầu kích hoạt Windows Developer Mode (hỗ trợ symlinks: start ms-settings:developers)
dart run msix:create
```
File cài đặt `.msix` hoàn chỉnh kèm chứng chỉ số và quyền truy cập phần cứng (`webcam`, `microphone`, `privateNetworkClientServer`, `bluetooth`) sẽ được tự động xuất ra thư mục `build/windows/x64/runner/Release/`.

---

## Kiểm thử và kiểm tra chất lượng

Dự án dùng quy trình kiểm tra chất lượng 4 bước trước khi commit hoặc push mã nguồn:

```powershell
powershell -ExecutionPolicy Bypass -File ./tool/pre_commit_check.ps1
```

1. **Vệ sinh Git & Bí mật:** Kiểm tra chống rò rỉ file cấu hình, khóa bảo mật (`.env*`, `*.key`) và file media (`*.mp4`, `*.db`).
2. **Kiểm tra cấu hình mạng:** Xác thực WebRTC có `iceServers: []` để không dùng relay đám mây.
3. **Phân tích tĩnh:** Chạy `flutter analyze` trên toàn bộ mã nguồn.
4. **Kiểm thử tự động:** Chạy unit và widget test bằng `flutter test --no-pub`.

---

## Tài liệu tham khảo
* [Tài liệu Yêu cầu Nghiệp vụ (BRD v1.2.0)](docs/BRD.md)
* [Kế hoạch Thực thi Tổng thể (Master Roadmap)](docs/ROADMAP.md)
* [Tài liệu Giai đoạn 0: Khung Kiến trúc & DI](docs/phases/PHASE_0_ARCHITECTURE_FOUNDATION.md)
* [Tài liệu Giai đoạn 1: WebRTC Streaming & Signaling Cục bộ](docs/phases/PHASE_1_CORE_STREAMING.md)
* [Tài liệu Giai đoạn 2: Khám phá mDNS, Điều khiển Viễn trắc & Multi-Grid](docs/phases/PHASE_2_DISCOVERY_TELEMETRY.md)
* [Tài liệu Giai đoạn 3: Proximity BLE, Drift Vault & Edge Analytics](docs/phases/PHASE_3_BLE_EVIDENCE_ANALYTICS.md)

---

## Giấy phép
Phát hành theo giấy phép [PolyForm Noncommercial License 1.0.0](LICENSE) - Cho phép tự do sử dụng, nghiên cứu, học tập và phát triển phi thương mại. Nghiêm cấm mọi hình thức sử dụng vì mục đích thương mại hoặc trục lợi tài chính.
