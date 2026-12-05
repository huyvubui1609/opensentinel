# TÀI LIỆU YÊU CẦU NGHIỆP VỤ (BRD)
## DỰ ÁN: OPENSENTINEL (EDGE SURVEILLANCE & MISSION CONTROL)

---

### THÔNG TIN TÀI LIỆU
* **Tên dự án:** OpenSentinel – Open-Source Edge Surveillance & Mission Control Platform
* **Loại hình:** Nền tảng mã nguồn mở (Open-Source), Phi thương mại (Non-Commercial)
* **Đối tượng phục vụ:** Sinh viên, nhà nghiên cứu kỹ thuật số, cộng đồng bảo mật & IoT
* **Phiên bản:** 1.0.0-Draft
* **Ngày phát hành:** Tháng 12/2026

---

### 1. TỔNG QUAN DỰ ÁN (EXECUTIVE SUMMARY)

#### 1.1. Bối cảnh & Vấn đề thực tiễn (Problem Statement)
* **Lãng phí phần cứng:** Hàng triệu thiết bị di động cũ (smartphone Android) bị thải loại hàng năm dù vẫn sở hữu camera độ phân giải cao, cảm biến hiện đại và vi xử lý mạnh mẽ.
* **Rủi ro bảo mật & Phụ thuộc Cloud:** Hầu hết các giải pháp camera an ninh thương mại hiện nay đều bắt buộc định tuyến dữ liệu qua máy chủ đám mây của bên thứ ba, tiềm ẩn nguy cơ lộ lọt hình ảnh riêng tư và độ trễ cao.
* **Rào cản học tập trong giáo dục kỹ thuật:** Sinh viên ngành CNTT/IoT thiếu các hệ thống mẫu mã nguồn mở hoàn chỉnh, chuẩn công nghiệp để nghiên cứu thực tế về truyền thông đa phương tiện thời gian thực (Real-time Streaming), giao tiếp ngoại vi (BLE/mDNS) và kiến trúc đa nền tảng (Cross-platform Desktop & Mobile).

#### 1.2. Mục tiêu dự án (Project Mission)
Xây dựng một hệ thống giám sát và điều hành tác nghiệp cục bộ mã nguồn mở, biến các thiết bị Android sẵn có thành camera giám sát thông minh (Edge Node), kết nối đồng bộ với Trạm điều hành trên máy tính (Windows Desktop Console) và Bảng giám sát hiện trường (Web Monitor) thông qua mạng nội bộ bảo mật, không phụ thuộc vào hạ tầng internet bên ngoài.

---

### 2. PHẠM VI DỰ ÁN (PROJECT SCOPE)

#### 2.1. Nằm trong phạm vi (In-Scope)
* **Module Edge Camera (Android Mobile):**
  * Đóng gói thiết bị thành một Edge Node phát luồng video/audio thời gian thực.
  * Tự động công bố dịch vụ trong mạng LAN qua giao thức zero-configuration (mDNS).
  * Phát tín hiệu ghép đôi không dây tầm gần qua Bluetooth Low Energy (BLE Advertising).
  * Tiếp nhận và thực thi các lệnh điều khiển phần cứng từ xa (bật/tắt đèn flash, chuyển đổi camera, zoom số, kích hoạt còi cảnh báo).
* **Module Command Center (Windows Desktop):**
  * Tự động quét và phát hiện các Edge Node trong mạng LAN.
  * Hiển thị lưới đa camera (Multi-view Grid) với độ trễ siêu thấp qua WebRTC.
  * Bảng điều khiển từ xa (Telemetry & Remote Controls) giao tiếp qua WebRTC DataChannel.
  * Ghép đôi an toàn với thiết bị qua BLE Client.
  * Giám sát thông số kỹ thuật đường truyền (FPS, Latency, Bitrate, Packet Loss).
* **Module Web Field Monitor (Web Browser):**
  * Giao diện web nhẹ, không cần cài đặt, hỗ trợ xem luồng trực tiếp và tình trạng thiết bị qua trình duyệt tiêu chuẩn.

#### 2.2. Nằm ngoài phạm vi (Out-of-Scope)
* Không xây dựng hệ thống tài khoản đám mây (Cloud SaaS) hoặc máy chủ trung gian lưu trữ dữ liệu tập trung.
* Không hỗ trợ các định dạng camera công nghiệp độc quyền (Proprietary Closed Protocols).
* Không cung cấp tính năng thanh toán hoặc thương mại hóa.

---

### 3. ĐỐI TƯỢNG SỬ DỤNG (USER PERSONAS)

| Nhóm đối tượng | Nhu cầu chính | Giá trị OpenSentinel mang lại |
| :--- | :--- | :--- |
| **Sinh viên & Giảng viên Kỹ thuật** | Nghiên cứu kiến trúc WebRTC P2P, Clean Architecture, Flutter Multi-platform, BLE và Edge Computing. | Cung cấp mã nguồn tham khảo chuẩn mực, tài liệu kiến trúc rõ ràng, dễ dàng triển khai và mở rộng làm đồ án. |
| **Người dùng gia đình / Cộng đồng** | Tận dụng điện thoại cũ làm camera an ninh gia đình, camera trông trẻ (Baby monitor) không tốn chi phí. | Bảo mật riêng tư 100% nhờ xử lý thuần mạng nội bộ (Local LAN), không lo dữ liệu bị đưa lên cloud. |
| **Đội cứu trợ / Tình nguyện viên** | Cần thiết lập nhanh hệ thống quan sát hiện trường tạm thời trong các khu vực không có Internet. | Khởi tạo hệ thống quan sát cơ động tức thì chỉ với một mạng Wi-Fi phát từ điện thoại (Hotspot) và laptop. |

---

### 4. MỤC TIÊU NGHIỆP VỤ & CHỈ SỐ ĐO LƯỜNG (SMART OBJECTIVES)

* **O1 - Độ trễ thời gian thực:** Độ trễ truyền dẫn hình ảnh và âm thanh từ Edge Node (Android) đến Trạm điều hành (Windows) đạt dưới **200ms** trong điều kiện mạng Wi-Fi cục bộ tiêu chuẩn.
* **O2 - Tự động phát hiện (Zero-Config):** Thời gian quét và phát hiện thiết bị mới trong cùng dải mạng LAN đạt dưới **3 giây** mà không cần nhập IP thủ công.
* **O3 - Tính tương thích & Triển khai:** 100% các thành phần hệ thống có thể chạy thử nghiệm trực tiếp trên phần cứng tiêu chuẩn: 01 điện thoại Android (Android 8.0 trở lên), 01 máy tính Windows 10/11 và trình duyệt Web hiện đại.
* **O4 - Tiêu thụ tài nguyên tối ưu:** Mức sử dụng CPU của Edge Node trên Android khi stream liên tục không vượt quá **25%** (trên chip tầm trung) và giao diện Windows Desktop duy trì mượt mà **60 FPS**.

---

### 5. YÊU CẦU CHỨC NĂNG (FUNCTIONAL REQUIREMENTS)

```mermaid
flowchart LR
    subgraph EdgeDevice ["Edge Node (Android Mobile)"]
        Cam["Camera & Mic Engine"]
        MDNS_Ad["mDNS Service Advertiser"]
        BLE_Ad["BLE Peripheral Advertiser"]
        RTC_Edge["WebRTC Peer (Streamer)"]
    end

    subgraph CommandStation ["Command Center (Windows Desktop)"]
        MDNS_Scan["mDNS Discovery Scanner"]
        BLE_Client["BLE Central Scanner"]
        RTC_Desk["WebRTC Peer (Viewer)"]
        UI_Grid["Multi-View Dashboard & Telemetry"]
    end

    subgraph WebObserver ["Field Monitor (Web Browser)"]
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

#### 5.1. Phân hệ Edge Node (Android Application)
* **FR-01 (Media Capture & Pipeline):**
  * Khởi tạo và quản lý luồng Camera (Full HD/720p) và Microphone.
  * Hỗ trợ chuyển đổi linh hoạt giữa camera trước/sau và điều chỉnh mức thu phóng (Digital Zoom).
* **FR-02 (Local Service Announcement - mDNS):**
  * Tự động đăng ký dịch vụ mạng nội bộ `_opensentinel._tcp` chứa thông tin định danh máy, ID camera và địa chỉ cổng Signaling cục bộ.
* **FR-03 (Proximity BLE Advertising):**
  * Phát gói tin BLE Advertising chứa Service UUID tùy chỉnh để cho phép trạm Windows quét và nhận diện khoảng cách vật lý.
* **FR-04 (Hardware Actuator Controls):**
  * Lắng nghe gói tin điều khiển để kích hoạt: Bật/tắt đèn Flash/Torch, phát âm thanh cảnh báo (Emergency Siren), ghi lại ảnh chụp nhanh (Snapshot) độ phân giải gốc.

#### 5.2. Phân hệ Command Center (Windows Desktop Console)
* **FR-05 (Automatic Network Discovery):**
  * Quét liên tục mạng LAN để lập danh sách các Edge Node khả dụng theo thời gian thực (trạng thái Online/Offline/Busy).
* **FR-06 (WebRTC Session Establishment):**
  * Thiết lập kênh truyền ngang hàng P2P (Signaling thông qua WebSocket/HTTP nội bộ hoặc trao đổi SDP tự động) với các Edge Node được chọn.
* **FR-07 (Multi-Stream Grid Display):**
  * Hỗ trợ hiển thị bố cục camera dạng 1x1, 2x2 hoặc dạng tiêu điểm (Focus view).
  * Vẽ lớp phủ (OSD - On-Screen Display) thể hiện: Tên camera, thời gian thực, FPS, độ phân giải và chất lượng đường truyền.
* **FR-08 (Remote Telemetry & Command Console):**
  * Gửi lệnh tức thời qua WebRTC DataChannel (kích hoạt đèn chiếu sáng, đổi camera, xoay màn hình).
  * Tiếp nhận trạng thái phần cứng của thiết bị di động (Mức pin, nhiệt độ thiết bị, trạng thái sạc).
* **FR-09 (Evidence Capture & Local Storage):**
  * Cho phép người vận hành chụp ảnh tĩnh hoặc quay lưu trực tiếp luồng video vào ổ đĩa máy tính Windows định dạng MP4 tiêu chuẩn.

#### 5.3. Phân hệ Field Monitor (Web Browser Application)
* **FR-10 (Zero-Install Monitoring):**
  * Cung cấp trang web hiển thị tinh gọn cho phép truy cập trực tiếp bằng địa chỉ IP của trạm chỉ huy hoặc Edge Node.
  * Nhận luồng phát trực tiếp qua WebRTC mà không yêu cầu cài đặt tiện ích mở rộng (Extension).

---

### 6. YÊU CẦU PHI CHỨC NĂNG (NON-FUNCTIONAL REQUIREMENTS)

#### 6.1. Hiệu năng & Băng thông (Performance)
* **NFR-01 (Độ phân giải & Tần số quét):** Tối thiểu 720p @ 30 FPS trong mạng Wi-Fi cục bộ có băng thông ổn định.
* **NFR-02 (Khả năng chịu lỗi kết nối):** Khi xảy ra ngắt kết nối mạng tạm thời, hệ thống tự động tái bắt tay (Auto-reconnect) trong vòng tối đa **5 giây** ngay khi tín hiệu mạng phục hồi.

#### 6.2. An toàn & Bảo mật (Security & Privacy)
* **NFR-03 (Data Sovereignty):** Tuyệt đối không gửi bất kỳ luồng video, âm thanh hay siêu dữ liệu nào ra bên ngoài mạng cục bộ.
* **NFR-04 (Mã hóa truyền dẫn):** Luồng dữ liệu WebRTC bắt buộc được mã hóa mặc định theo chuẩn DTLS/SRTP.

#### 6.3. Kiến trúc & Tính mở rộng (Maintainability & Extensibility)
* **NFR-05 (Kiến trúc phân lớp Clean Architecture):** Tách biệt rõ ràng 3 tầng:
  * *Domain Layer:* Chứa thực thể nghiệp vụ (Entities), logic nghiệp vụ độc lập (Use Cases).
  * *Data Layer:* Quản lý nguồn dữ liệu mạng, WebRTC driver, BLE repository.
  * *Presentation Layer:* Quản lý trạng thái bằng `flutter_bloc`, giao diện người dùng đáp ứng (Responsive UI).
* **NFR-06 (Multi-Platform Single Codebase):** Tận dụng tối đa mã nguồn Dart chung cho cả 3 nền tảng Android, Windows và Web, chỉ sử dụng Platform Channels/Native plugins khi thực sự cần thiết (như BLE native Windows/Android).

---

### 7. GIẢ ĐỊNH VÀ RÀNG BUỘC KỸ THUẬT (ASSUMPTIONS & CONSTRAINTS)

#### 7.1. Giả định (Assumptions)
* Các thiết bị (Android, Windows PC, Web Client) hoạt động trong cùng một mạng Wi-Fi/LAN nội bộ hoặc kết nối qua Mobile Hotspot được phát trực tiếp từ điện thoại.
* Máy tính Windows được kích hoạt quyền truy cập mạng nội bộ trong Windows Defender Firewall.

#### 7.2. Ràng buộc kỹ thuật (Constraints)
* **Nền tảng Web:** Để trình duyệt web truy cập được API camera và WebRTC, ứng dụng Web cần chạy trên môi trường bảo mật (`localhost` hoặc HTTPS).
* **Quản lý năng lượng Android:** Quá trình thu hình liên tục tiêu tốn năng lượng pin; ứng dụng cần tích hợp cơ chế giữ sáng màn hình có kiểm soát (Wakelock) hoặc chế độ tiết kiệm pin (tắt màn hình nhưng vẫn duy trì background camera stream).

---

### 8. LỘ TRÌNH PHÁT TRIỂN & CHU KỲ PHÁT HÀNH (RELEASE ROADMAP)

| Giai đoạn | Mục tiêu chính | Đầu ra bàn giao (Deliverables) |
| :--- | :--- | :--- |
| **Giai đoạn 1 (Milestone 1)**<br>*Core Streaming Engine* | Thiết lập đường truyền P2P cơ bản giữa Android và Windows | - Kết nối WebRTC 1-1 ổn định.<br>- Hiển thị luồng video và thông số FPS/Latency.<br>- Kiến trúc BLoC + Clean Architecture cơ bản. |
| **Giai đoạn 2 (Milestone 2)**<br>*Discovery & Remote Control* | Tự động hóa phát hiện thiết bị và điều khiển phần cứng | - Tích hợp mDNS phát hiện thiết bị tự động trên LAN.<br>- WebRTC DataChannel điều khiển Flash, Camera Switch.<br>- Giao diện Web Monitor kết nối xem stream. |
| **Giai đoạn 3 (Milestone 3)**<br>*Proximity BLE & Hardening* | Hoàn thiện tính năng ngoại vi và đóng gói mã nguồn mở | - Ghép đôi và đo khoảng cách thiết bị bằng BLE.<br>- Ghi hình MP4 và chụp ảnh bằng chứng về Windows.<br>- Bộ tài liệu kỹ thuật hoàn chỉnh và hướng dẫn tự dựng (Build Guide). |
