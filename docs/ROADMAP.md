# OPENSENTINEL MASTER IMPLEMENTATION ROADMAP 🗺️

> Bảng kế hoạch tổng thể phân rã các giai đoạn thực thi dự án **OpenSentinel (Edge Surveillance & Mission Control)** bám sát đặc tả tài liệu **BRD v1.1.0** và các quyết định kiến trúc công nghệ (Architectural Decisions).

---

## 🧭 BẢN ĐỒ GIAI ĐOẠN TRIỂN KHAI (PHASE INDEX)

Mỗi giai đoạn được đóng gói thành một tài liệu hướng dẫn kỹ thuật chi tiết với đầy đủ Checklist, Layer Clean Architecture, Dependencies và Tiêu chuẩn nghiệm thu:

| Giai đoạn | Tài liệu hướng dẫn chi tiết | Trọng tâm nghiệp vụ | Nền tảng chính | Trạng thái |
| :--- | :--- | :--- | :--- | :---: |
| **Phase 0** | [Phase 0: Nền tảng Kiến trúc & DI](phases/PHASE_0_ARCHITECTURE_FOUNDATION.md) | Dựng Clean Architecture, cấu hình DI (`get_it` + `injectable`), BLoC Core, Role Switcher, Tactical Dark Theme. | All (Android, Windows, Web) | ⏳ Sẵn sàng |
| **Phase 1** | [Phase 1: Core Streaming Engine](phases/PHASE_1_CORE_STREAMING.md) | WebRTC 1-1 P2P, Embedded Local Signaling Server (`shelf`), OSD Telemetry & Bộ tính toán băng thông trên Dart Isolate. | Android, Windows, Web | ⏳ Chờ Phase 0 |
| **Phase 2** | [Phase 2: Discovery & Remote Control](phases/PHASE_2_DISCOVERY_AND_CONTROL.md) | mDNS Auto-Discovery LAN (`nsd`), WebRTC DataChannel điều khiển phần cứng (Flash, Camera Switch, Zoom, Siren), Multi-View Grid. | Android, Windows, Web | ⏳ Chờ Phase 1 |
| **Phase 3** | [Phase 3: BLE, Lưu trữ & Analytics](phases/PHASE_3_BLE_EVIDENCE_ANALYTICS.md) | Ghép đôi BLE tầm gần (`win_ble`), ghi hình MP4 & ảnh snapshot, SQLite Evidence DB (`sqflite_common_ffi`), Isolate Edge Analytics. | Android, Windows | ⏳ Chờ Phase 2 |

---

## 📊 MA TRẬN CHỨC NĂNG THEO NỀN TẢNG (PLATFORM FEATURE MATRIX)

| Tính năng cốt lõi | Android (Edge Node) | Windows Desktop (Command Center) | Web Browser (Field Monitor) |
| :--- | :---: | :---: | :---: |
| **Thu & Phát luồng Video/Audio (WebRTC)** | ✅ Publisher (720p/1080p) | ✅ Subscriber (Multi-stream) | ✅ Subscriber (Lightweight) |
| **Máy chủ Signaling nội bộ nhúng** | ✅ Host (HTTP / WebSocket) | ➖ Client kết nối | ➖ Client kết nối |
| **Tự động nhận diện mạng LAN (mDNS)** | ✅ Advertiser (`_opensentinel`) | ✅ Continuous Scanner | ➖ Nhập IP / Query param |
| **Ghép đôi Bluetooth Low Energy (BLE)** | ✅ Peripheral Advertiser | ✅ Central Scanner (`win_ble`) | ➖ Không hỗ trợ |
| **Điều khiển phần cứng qua DataChannel** | ✅ Listener (Thực thi lệnh) | ✅ Controller (Gửi lệnh) | ➖ Chỉ xem |
| **Đa camera (Multi-view 1x1, 2x2, Focus)** | ➖ | ✅ Hỗ trợ đầy đủ | ➖ Đơn luồng |
| **Lưu trữ bằng chứng cục bộ (MP4 / SQLite)** | ➖ (Tiết kiệm bộ nhớ) | ✅ Lưu ổ đĩa & SQLite | ➖ |
| **Xử lý nền & Đa luồng (Dart Isolates)** | ✅ Isolate Frame Differencing | ✅ Isolate Stats & MP4 Encode | ➖ (Single Web Worker) |
| **Chế độ tiết kiệm pin (Black Screen)** | ✅ Có | ➖ | ➖ |

---

## 🎯 CÁC CHỈ SỐ NGHIỆP VỤ BẮT BUỘC (SMART CRITERIA)
Khi hoàn thành cả 4 Phases, hệ thống phải đáp ứng tuyệt đối các chỉ số sau:
1. **O1 (Độ trễ):** $< 200\text{ms}$ truyền luồng video qua Wi-Fi nội bộ.
2. **O2 (Nhận diện Zero-Config):** $< 3\text{giây}$ từ lúc bật thiết bị đến khi xuất hiện trên Command Center.
3. **O3 (Tính khả thi đa nền tảng):** Chạy thực tế mượt mà trên 01 điện thoại Android (Android 8.0+), 01 máy tính Windows 10/11 và trình duyệt Chrome/Edge.
4. **O4 (Tiêu thụ tài nguyên):** $\le 25\%$ CPU Android khi stream; giao diện Windows duy trì $60\text{ FPS}$ nhờ tách biệt Dart Isolates.
