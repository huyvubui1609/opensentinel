# GIAI ĐOẠN 2: ZERO-CONFIG DISCOVERY, ĐIỀU KHIỂN TỪ XA & MULTI-VIEW (PHASE 2)
> **Trọng tâm (Milestone 2 BRD):** Tự động phát hiện Edge Node trên mạng LAN qua mDNS (`nsd`) trong $< 3\text{giây}$, thiết lập kênh `RTCDataChannel` song công để gửi lệnh điều khiển phần cứng từ xa (Flash, Đổi Camera, Zoom, Còi báo động), dựng Bảng điều khiển đa camera (Multi-view Grid) trên Windows và Web Field Monitor.

---

## 1. MỤC TIÊU & TIÊU CHUẨN HOÀN THÀNH (DEFINITION OF DONE)
* [ ] Edge Node tự động công bố dịch vụ mDNS `_opensentinel._tcp` kèm TXT record (Device ID, Name, Port) khi khởi động.
* [ ] Command Center (Windows) tự động quét và lập danh sách các Node khả dụng trong dải mạng LAN trong vòng $< 3\text{giây}$ không cần nhập IP (Mục tiêu O2).
* [ ] Thiết lập kênh dữ liệu thời gian thực `RTCDataChannel` (`sentinel-control`) song song với luồng media WebRTC.
* [ ] Điều khiển thành công phần cứng thiết bị Android từ máy tính Windows:
  * Bật/Tắt đèn Flash (Torch).
  * Chuyển đổi Camera trước/sau (Front/Back Camera).
  * Thu phóng số (Digital Zoom).
  * Kích hoạt còi hú cảnh báo (Emergency Siren).
* [ ] Nhận thông số trạng thái phần cứng của điện thoại (Mức pin, nhiệt độ, trạng thái sạc) hiển thị lên Console.
* [ ] Bố cục lưới Multi-view trên Windows: hỗ trợ hiển thị đồng thời $1\times 1$, $2\times 2$, hoặc chế độ Tiêu điểm (Focus View).
* [ ] Web Field Monitor hoạt động trơn tru trên trình duyệt Chrome/Edge không cần cài đặt thêm phần mềm.

---

## 2. DANH SÁCH DEPENDENCIES CẦN BỔ SUNG
Cập nhật vào `pubspec.yaml`:

```yaml
dependencies:
  # Local Service Discovery (mDNS / DNS-SD v5.x)
  nsd: ^5.0.1

  # Audio Feedback (Còi cảnh báo khẩn cấp trên Android)
  audioplayers: ^6.1.1
```

---

## 3. BẢNG PHÂN RÃ CÔNG VIỆC CHI TIẾT (TASK BREAKDOWN)

### Task 2.1: LAN Zero-Configuration Discovery (mDNS Engine)
* [ ] Tầng Domain:
  * Entity: `DiscoveredEdgeNode` (`id`, `name`, `host`, `port`, `status`, `lastSeen`).
  * Repository Interface: `IDiscoveryRepository`.
  * Use Cases: `AdvertiseServiceUseCase`, `ScanNetworkNodesUseCase`.
* [ ] Tầng Data:
  * Xây dựng `NsdDiscoveryRepositoryImpl`:
    * **Edge Node (Advertiser):** Gọi `register(Service(name: 'OpenSentinel-$id', type: '_opensentinel._tcp', port: 8888, txt: {...}))`.
    * **Command Center (Scanner):** Khởi động `startDiscovery('_opensentinel._tcp')`, lắng nghe stream thiết bị tìm thấy và phân giải IP (`resolve`).
* [ ] Heartbeat & Liveness Tracker:
  * Gửi gói tin ping định kỳ qua HTTP/WebSocket để cập nhật trạng thái: `Online`, `Busy` (đang có người xem), `Offline`.

### Task 2.2: WebRTC DataChannel Telemetry & Control Protocol
* [ ] Tạo kênh `RTCDataChannel` tên `sentinel-control` trong `WebRtcRepositoryImpl`.
* [ ] Thiết kế Bộ thông điệp chuẩn (Control & Telemetry DTOs):
  ```json
  // Command từ Windows -> Android
  {
    "type": "COMMAND",
    "action": "TOGGLE_TORCH" | "SWITCH_CAMERA" | "SET_ZOOM" | "TRIGGER_SIREN",
    "payload": { "enabled": true, "zoomFactor": 2.0 }
  }

  // Telemetry từ Android -> Windows
  {
    "type": "TELEMETRY",
    "batteryLevel": 82,
    "isCharging": true,
    "thermalState": "nominal",
    "torchActive": true,
    "currentFacing": "back",
    "zoomLevel": 2.0
  }
  ```
* [ ] Xây dựng `DataChannelManager` để đóng gói/giải mã JSON và phát Event vào BLoC.

### Task 2.3: Thực thi Lệnh Phần cứng trên Android Edge Node (Hardware Actuators)
* [ ] **Flash Torch Control:** Gọi `MediaStreamTrack.setTorch(bool)` trên Video Track đang hoạt động.
* [ ] **Camera Switch:** Gọi `Helper.switchCamera(videoTrack)` mượt mà không làm đứt kết nối PeerConnection.
* [ ] **Digital Zoom:** Điều chỉnh thông số thu phóng hình ảnh thông qua camera constraints hoặc xử lý ma trận Matrix4 trên canvas nếu phần cứng không hỗ trợ zoom trực tiếp.
* [ ] **Emergency Siren:** Kích hoạt file âm thanh còi báo động lặp lại (Siren audio loop) trên loa ngoài điện thoại với âm lượng tối đa khi nhận lệnh cảnh báo.
* [ ] **Báo cáo định kỳ:** Lấy thông tin từ `battery_plus` và `device_info_plus` gửi ngược về Desktop mỗi 3 giây.

### Task 2.4: Multi-View Dashboard Grid (Windows Command Center)
* [ ] Xây dựng `DashboardBloc` quản lý danh sách nhiều `StreamSession` đồng thời.
* [ ] Thiết kế Widget `CameraGridContainer`:
  * Hỗ trợ chuyển đổi nhanh chế độ bố cục:
    * **Chế độ $1\times 1$:** Xem chi tiết một camera lớn.
    * **Chế độ $2\times 2$:** Xem 4 camera cùng lúc trên màn hình chia 4.
    * **Chế độ Focus View:** 1 camera lớn ở trung tâm, thanh thumbnail danh sách camera nhỏ ở cạnh dưới.
* [ ] Thiết kế Widget `CameraControlToolbar`:
  * Thanh công cụ gắn kèm mỗi ô camera: nút Bật đèn, Đổi cam, Thanh trượt Zoom, Nút Báo động đỏ, Nút Ngắt kết nối.

### Task 2.5: Phân hệ Web Field Monitor (Zero-Install Browser App)
* [ ] Tối ưu hóa giao diện khi chạy trên nền tảng Web (`kIsWeb`):
  * Màn hình tinh gọn, tối giản, tải nhanh.
  * Tự động kết nối tới WebRTC Stream khi mở đường dẫn URL có tham số (e.g. `http://<web-host>/?node=192.168.1.50`).
  * Hỗ trợ xem video chuẩn HTML5 Video Element thông qua renderer WebRTC.

---

## 4. HƯỚNG DẪN KIỂM THỬ & XÁC MINH (VERIFICATION)
1. **Kiểm tra Zero-Config Discovery:**
   * Bật app trên Android $\rightarrow$ Trong vòng $\le 3\text{giây}$, danh sách "Available Nodes" trên Windows Desktop tự động nhảy xuất hiện tên thiết bị kèm địa chỉ IP nội bộ.
2. **Kiểm tra Điều khiển phần cứng từ xa:**
   * Bấm nút "Flashlight" trên Windows $\rightarrow$ Đèn flash điện thoại bật sáng ngay lập tức (độ trễ phản hồi $< 100\text{ms}$).
   * Bấm nút "Switch Camera" $\rightarrow$ Luồng video chuyển từ cam sau sang cam trước mà không bị đen màn hình hay đứt kết nối.
3. **Kiểm tra Bố cục Đa camera:**
   * Mở 2 thiết bị Android hoặc 1 thiết bị thật + 1 giả lập.
   * Trên Windows chọn bố cục $2\times 2$ $\rightarrow$ Cả 2 camera cùng phát song song, FPS của mỗi ô đều giữ vững $\ge 25\text{ FPS}$.

---

## 5. GHI CHÚ PONYTAIL (SHORTCUTS & RỦI RO KỸ THUẬT)
* **Shortcut mDNS:** Gói `nsd` chạy rất tốt trên Android và macOS/Linux, nhưng trên một số bản Windows 10/11 cũ có thể gặp hạn chế về DNS-SD API của hệ điều hành. Nếu máy tính Windows không quét thấy, thiết kế sẵn cơ chế fallback **UDP Broadcast Socket (`RawDatagramSocket`)** trên subnet LAN để đảm bảo 100% tìm thấy thiết bị.
* **Quyền Camera Android:** Việc bật tắt Torch yêu cầu Camera đang mở ở chế độ hỗ trợ Flash. Cần xử lý bắt lỗi gracefully nếu camera trước (thường không có đèn flash) đang hoạt động mà người dùng bấm bật đèn pin.
