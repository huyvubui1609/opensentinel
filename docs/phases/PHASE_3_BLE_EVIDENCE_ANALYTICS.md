# GIAI ĐOẠN 3: PROXIMITY BLE, LƯU TRỮ CHỨNG CỨ SQLITE & TỐI ƯU HÓA (PHASE 3)
> **Trọng tâm (Milestone 3 BRD):** Ghép đôi tầm gần qua Bluetooth Low Energy (BLE), ghi hình video MP4 và chụp ảnh snapshot lưu trữ vào máy tính Windows, lập chỉ mục nhật ký sự kiện với SQLite cục bộ, thiết lập đường ống Edge Analytics trên Isolate, và tối ưu hóa thời lượng pin cho Android Node.

---

## 1. MỤC TIÊU & TIÊU CHUẨN HOÀN THÀNH (DEFINITION OF DONE)
* [ ] Android Edge Node phát tín hiệu BLE Peripheral Advertising với Service UUID tùy chỉnh.
* [ ] Windows Command Center quét BLE qua `win_ble`, nhận diện thiết bị ở cự ly gần thông qua chỉ số RSSI và thực hiện bắt tay xác thực vật lý.
* [ ] Tính năng chụp ảnh tức thời (Snapshot) lưu file PNG/JPEG chất lượng cao trên ổ đĩa máy tính Windows.
* [ ] Tính năng ghi hình video trực tiếp từ luồng WebRTC ra file MP4 tiêu chuẩn trên máy tính.
* [ ] Quản lý cơ sở dữ liệu SQLite cục bộ (`sqflite_common_ffi`) trên Windows lưu trữ: danh sách Edge Node tin cậy, lịch sử kết nối và danh mục bằng chứng (Evidence Metadata Log).
* [ ] Thiết kế hoàn thiện Hook xử lý Edge Analytics chạy trên Dart Isolate riêng biệt (`tflite_flutter` ready), phát hiện chuyển động cơ bản mà không làm giảm tốc độ khung hình của stream.
* [ ] Chế độ tiết kiệm pin "Black Screen Stream" trên Android: tắt sáng màn hình trong khi camera vẫn duy trì stream ổn định, CPU duy trì $\le 25\%$ (Mục tiêu O4).
* [ ] Cơ chế tự động kết nối lại (Auto-reconnect) trong $< 5\text{giây}$ khi mạng Wi-Fi bị ngắt quãng (NFR-02).

---

## 2. DANH SÁCH DEPENDENCIES CẦN BỔ SUNG
Cập nhật vào `pubspec.yaml`:

```yaml
dependencies:
  # BLE (Bluetooth Low Energy)
  # Khuyến nghị: universal_ble hỗ trợ thống nhất Android, Windows Desktop & Web
  universal_ble: ^3.4.2
  # Hoặc bộ đôi chuyên dụng theo BRD:
  win_ble: ^1.1.1                       # Dành cho Windows Central Scanner
  flutter_reactive_ble: ^5.0.3          # Dành cho Android BLE Peripheral/Central
  flutter_ble_peripheral: ^1.1.2        # BLE Advertising trên Android

  # Local Database & Storage
  sqflite_common_ffi: ^2.4.7            # SQLite cross-platform cho Desktop Windows
  path_provider: ^2.1.5                 # Thư mục lưu trữ tài liệu / video
  path: ^1.9.0

  # Video & Image Capture
  image: ^4.3.0                         # Xử lý ảnh snapshot trên Isolate

  # Edge Analytics Engine (Google AI Edge LiteRT - kế nhiệm TFLite)
  flutter_litert: ^4.3.0                # On-device ML inference chính thức từ Google (In-Isolate)
```

---

## 3. BẢNG PHÂN RÃ CÔNG VIỆC CHI TIẾT (TASK BREAKDOWN)

### Task 3.1: Proximity BLE Pairing & RSSI Distance Estimator
* [ ] **Android BLE Advertiser:**
  * Tạo Service UUID cố định: `0000FEA0-0000-1000-8000-00805F9B34FB` (OpenSentinel Service).
  * Phát gói tin BLE Advertising chứa Device ID và cờ trạng thái ghép đôi.
* [ ] **Windows BLE Central Scanner (`win_ble`):**
  * Khởi tạo `WinBle.initialize()`.
  * Quét các thiết bị phát Service UUID của OpenSentinel.
  * Lọc tín hiệu dựa trên ngưỡng RSSI (ví dụ: $\text{RSSI} \ge -65\text{dBm}$ tương ứng cự ly $< 2\text{m}$) để tự động gợi ý nút "Ghép đôi thiết bị ở gần".
* [ ] Bắt tay xác thực vật lý: Chỉ cho phép kết nối tự động khi thiết bị đã được ghép đôi BLE thành công ít nhất một lần.

### Task 3.2: Evidence Capture & Video Recording Engine (Windows)
* [ ] **Snapshot Capture:**
  * Trích xuất frame hình trực tiếp từ `RTCVideoRenderer` hoặc gửi lệnh qua DataChannel yêu cầu Android chụp ảnh tĩnh độ phân giải gốc của cảm biến (Full Camera Sensor Resolution).
  * Đẩy mảng byte ảnh sang Dart Isolate để encode PNG/JPEG và lưu vào thư mục `~/OpenSentinel/Snapshots/`.
* [ ] **MP4 Video Recorder:**
  * Tích hợp `MediaRecorder` của `flutter_webrtc` để ghi trực tiếp luồng video/audio nhận được ra file `.mp4` vào thư mục `~/OpenSentinel/Recordings/`.
  * Hiển thị chỉ báo "REC" đỏ nhấp nháy trên OSD khi đang ghi hình.

### Task 3.3: Cơ sở Dữ liệu Chứng cứ Cục bộ SQLite (`sqflite_common_ffi`)
* [ ] Cấu hình `sqfliteFfiInit()` và `databaseFactoryFfi` cho Windows Desktop.
* [ ] Thiết kế Lược đồ Cơ sở Dữ liệu (Schema):
  ```sql
  -- Bảng thiết bị camera đã tin cậy
  CREATE TABLE trusted_nodes (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      mac_address TEXT,
      last_ip TEXT,
      created_at INTEGER
  );

  -- Bảng nhật ký bằng chứng (ảnh / video)
  CREATE TABLE evidence_logs (
      id TEXT PRIMARY KEY,
      node_id TEXT NOT NULL,
      type TEXT NOT NULL, -- 'SNAPSHOT' | 'VIDEO'
      file_path TEXT NOT NULL,
      file_size INTEGER,
      duration_seconds INTEGER,
      timestamp INTEGER NOT NULL,
      notes TEXT,
      FOREIGN KEY (node_id) REFERENCES trusted_nodes (id)
  );

  -- Bảng nhật ký sự kiện bảo mật
  CREATE TABLE audit_events (
      id TEXT PRIMARY KEY,
      node_id TEXT,
      event_type TEXT NOT NULL, -- 'CONNECTED', 'DISCONNECTED', 'SIREN_TRIGGERED', 'BATTERY_LOW'
      details TEXT,
      timestamp INTEGER NOT NULL
  );
  ```
* [ ] Xây dựng Màn hình "Evidence Gallery" trên Windows để xem lại danh sách ảnh/video và phát lại trực tiếp.

### Task 3.4: Đường ống Edge Analytics Hook (Dart Isolate) (FR-05)
* [ ] Xây dựng `FrameProcessingPipeline`:
  * Trích xuất frame đệm từ camera chuyển vào `Isolate`.
  * Thuật toán phát hiện chuyển động cơ bản (Pixel Difference / Frame Grayscale Differencing):
    * So sánh sự biến thiên điểm ảnh giữa 2 khung hình liên tiếp.
    * Khi tỉ lệ thay đổi $> 15\%$, kích hoạt sự kiện `MotionEvent` qua DataChannel để cảnh báo trạm Windows.
  * Chuẩn bị sẵn giao diện `IModelInferenceEngine` để cắm model TensorFlow Lite (`tflite_flutter`) sau này.

### Task 3.5: Tối ưu Pin & Khả năng Chịu lỗi (Hardening)
* [ ] **Chế độ Black Screen Stream (Android):**
  * Thêm nút chuyển chế độ "Stealth / Battery Saver": Phủ một Container màu đen tuyệt đối (`Colors.black`) toàn màn hình, tắt hiển thị preview camera nội bộ trên màn hình điện thoại (chỉ giữ stream WebRTC ngầm).
  * Tiết kiệm tới $40-60\%$ mức tiêu thụ pin của màn hình AMOLED/OLED.
* [ ] **Cơ chế Auto-Reconnect (< 5s):**
  * Lắng nghe sự kiện `RTCPeerConnectionState.RTCPeerConnectionStateDisconnected` và `RTCPeerConnectionState.RTCPeerConnectionStateFailed`.
  * Kích hoạt bộ đếm thời gian Exponential Backoff tự động gọi lại quy trình bắt tay qua WebSocket/mDNS ngay khi mạng thông trở lại.

---

## 4. HƯỚNG DẪN KIỂM THỬ & XÁC MINH (VERIFICATION)
1. **Kiểm tra Ghi hình & Chụp ảnh:**
   * Bấm nút "Capture Snapshot" trên Desktop $\rightarrow$ Ảnh tĩnh xuất hiện trong thư mục `Snapshots` kèm metadata được lưu vào bảng `evidence_logs` của SQLite.
   * Bấm nút "Record Video" 30 giây $\rightarrow$ File MP4 tạo ra mở bằng VLC/Windows Media Player phát mượt mà có cả âm thanh và hình ảnh.
2. **Kiểm tra Auto-reconnect:**
   * Tắt Wi-Fi trên điện thoại 3 giây rồi bật lại $\rightarrow$ Command Center tự động kết nối lại và khôi phục luồng stream trong vòng $< 5\text{giây}$ mà không cần người dùng thao tác chuột.
3. **Kiểm tra CPU & Năng lượng:**
   * Bật stream liên tục 30 phút trên Android: CPU tiêu thụ duy trì $\le 25\%$, điện thoại không bị quá nhiệt.

---

## 5. GHI CHÚ PONYTAIL (SHORTCUTS & RỦI RO KỸ THUẬT)
* **Shortcut BLE:** Quét BLE có thể tốn pin và bị giới hạn quyền trên Windows (cần bật Bluetooth và Location Services trên Windows). Cho phép người vận hành bỏ qua bước ghép đôi BLE và dùng trực tiếp mDNS LAN nếu môi trường phòng lab không yêu cầu định vị vật lý.
* **Shortcut Edge AI:** Không nhúng mô hình AI nặng hàng chục MB vào app cốt lõi ngay từ đầu; chỉ cần dựng thuật toán Frame Differencing (tính độ lệch frame) thuần Dart trong Isolate để thỏa mãn yêu cầu FR-05 mà không làm tăng kích thước file APK.
