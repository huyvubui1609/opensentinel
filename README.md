# OpenSentinel 🛡️
> **Open-Source Edge Surveillance & Mission Control Platform**  
> Nền tảng giám sát biên thông minh và điều hành tác nghiệp thời gian thực cục bộ, đa nền tảng (Android, Windows Desktop & Web).

[![License: PolyForm Noncommercial 1.0.0](https://img.shields.io/badge/License-PolyForm%20Noncommercial%201.0.0-orange.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.41+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.11+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Windows%20%7C%20Web-success)]()

---

## 📖 Giới thiệu (Overview)

**OpenSentinel** là một giải pháp mã nguồn mở phi thương mại phục vụ mục đích nghiên cứu, học tập và cộng đồng. Dự án giải quyết hai bài toán lớn:
1. **Tận dụng tài nguyên phần cứng:** Biến những chiếc smartphone Android cũ thành các camera an ninh thông minh (Edge Node) với đầy đủ tính năng thu hình, đo đạc từ xa và phát hiện chuyển động.
2. **Bảo mật tuyệt đối & Zero-Cloud:** Hoạt động 100% trong mạng cục bộ (LAN / Ad-hoc Wi-Fi), không định tuyến qua máy chủ trung gian hay dịch vụ đám mây của bên thứ ba, bảo vệ tối đa quyền riêng tư của dữ liệu hình ảnh.

---

## 🏛️ Kiến trúc hệ thống (System Architecture)

```mermaid
flowchart LR
    subgraph EdgeDevice ["📱 Edge Node (Android Mobile)"]
        Cam["Camera & Mic Engine"]
        MDNS_Ad["mDNS Service Advertiser"]
        BLE_Ad["BLE Peripheral Advertiser"]
        RTC_Edge["WebRTC Peer (Streamer)"]
    end

    subgraph CommandStation ["💻 Command Center (Windows Desktop)"]
        MDNS_Scan["mDNS Discovery Scanner"]
        BLE_Client["BLE Central Scanner"]
        RTC_Desk["WebRTC Peer (Viewer)"]
        UI_Grid["Multi-View Dashboard & Telemetry"]
    end

    subgraph WebObserver ["🌐 Field Monitor (Web Browser)"]
        RTC_Web["WebRTC Client"]
        UI_Web["Lightweight Live Viewer"]
    end

    MDNS_Ad -. "Phát hiện thiết bị (LAN)" .-> MDNS_Scan
    BLE_Ad -. "Ghép đôi tầm gần (BLE)" .-> BLE_Client
    Cam --> RTC_Edge
    RTC_Edge == "Video/Audio Stream (RTP)" ==> RTC_Desk
    RTC_Edge == "Video Stream (RTP)" ==> RTC_Web
    RTC_Desk -- "Lệnh điều khiển (DataChannel)" --> RTC_Edge
    RTC_Desk --> UI_Grid
    RTC_Web --> UI_Web
```

---

## ✨ Tính năng chính (Key Features)

* **⚡ Ultra-low Latency Video/Audio:** Truyền video trực tiếp qua **WebRTC** P2P với độ trễ dưới 200ms trong mạng Wi-Fi nội bộ.
* **🔍 Zero-Config Local Discovery:** Tự động phát hiện các thiết bị trong mạng LAN bằng **mDNS/Bonjour** mà không cần nhập IP thủ công.
* **📶 Proximity BLE Pairing:** Hỗ trợ quét và ghép đôi tầm gần qua **Bluetooth Low Energy (BLE)** giữa máy tính và điện thoại.
* **🎮 Remote Hardware Actuators:** Điều khiển từ xa qua WebRTC DataChannel (Bật/tắt đèn Flash, đổi camera trước/sau, phóng to/thu nhỏ, kích hoạt còi báo động).
* **🖥️ Multi-platform Console:** Giao diện điều phối trên Windows Desktop hỗ trợ xem nhiều camera đồng thời, hiển thị lớp phủ thông số mạng (FPS, Bitrate, Latency) và ghi video MP4 cục bộ.
* **🌐 Zero-install Web Monitor:** Xem trực tiếp luồng camera từ bất kỳ trình duyệt web nào trong mạng nội bộ.

---

## 📂 Cấu trúc thư mục (Project Structure)

```text
opensentinel/
├── android/            # Nền tảng Android (Edge Node Camera)
├── windows/            # Nền tảng Windows Desktop (Command Center Console)
├── web/                # Nền tảng Web (Field Monitor)
├── docs/               # Tài liệu dự án
│   └── BRD.md          # Tài liệu Yêu cầu Nghiệp vụ chi tiết (Business Requirements)
├── lib/
│   ├── core/           # Cấu hình chung, theme, network & utils
│   ├── features/
│   │   ├── discovery/  # mDNS & BLE discovery services
│   │   ├── streaming/  # WebRTC peer connection, signaling, media stream
│   │   ├── telemetry/  # Điều khiển từ xa qua DataChannel
│   │   └── dashboard/  # Giao diện người dùng cho Desktop/Web/Mobile
│   └── main.dart       # Entry point đa nền tảng
└── pubspec.yaml        # Quản lý dependencies
```

---

## 🚀 Hướng dẫn cài đặt & Khởi chạy (Quickstart)

### Yêu cầu tiên quyết (Prerequisites)
* **Flutter SDK:** >= 3.41.0 ([Hướng dẫn cài đặt Flutter](https://docs.flutter.dev/get-started/install))
* **Android:** Thiết bị thật chạy Android 8.0+ hoặc Android Studio Emulator
* **Windows:** Windows 10/11 (Cài đặt Visual Studio với C++ workload để build desktop)
* **Web:** Google Chrome / Microsoft Edge

### Cài đặt dependencies
```bash
flutter pub get
```

### Chạy trên các nền tảng
* **Khởi động trên Android (Edge Node):**
  ```bash
  flutter run -d <android-device-id>
  ```
* **Khởi động trên Windows (Command Center):**
  ```bash
  flutter run -d windows
  ```
* **Khởi động trên Web (Field Monitor):**
  ```bash
  flutter run -d chrome
  ```

---

## 📜 Tài liệu chi tiết (Documentation)
* [Tài liệu Yêu cầu Nghiệp vụ (BRD v1.1.0)](docs/BRD.md) - Đặc tả yêu cầu, NFR và Bảng quyết định công nghệ.
* [Kế hoạch Thực thi Step-by-Step (Master Roadmap)](docs/ROADMAP.md) - Chi tiết các bước thực hiện theo từng Phase (Phase 0 đến Phase 3).

---

## 🤝 Đóng góp (Contributing)
Dự án được phát triển hoàn toàn phi thương mại vì mục đích cộng đồng. Mọi đóng góp (Issue, Pull Request, Ý tưởng cải tiến) từ các bạn học sinh, sinh viên và cộng đồng kỹ thuật đều được hoan nghênh!

---

## 📄 Bản quyền (License)
Phát hành theo giấy phép [PolyForm Noncommercial License 1.0.0](LICENSE) - Cho phép tự do sử dụng, nghiên cứu, học tập và phát triển phi thương mại. Nghiêm cấm mọi hình thức sử dụng vì mục đích thương mại hoặc trục lợi tài chính.
