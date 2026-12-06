# GIAI ĐOẠN 1: CORE STREAMING ENGINE & BĂNG THÔNG THỜI GIAN THỰC (PHASE 1)
> **Trọng tâm (Milestone 1 BRD):** Thiết lập đường truyền P2P WebRTC 1-1 ổn định giữa Android (Edge Node) và Windows/Web, triển khai máy chủ Signaling nội bộ nhúng (Embedded Local Signaling), và tính toán thông số mạng (FPS, Latency, Bitrate) trên Dart Isolate độc lập.

---

## 1. MỤC TIÊU & TIÊU CHUẨN HOÀN THÀNH (DEFINITION OF DONE)
* [ ] Android Edge Node thu hình từ camera phần cứng (720p/1080p @ 30 FPS) và micro mượt mà.
* [ ] Máy chủ nhúng Signaling (`shelf` + WebSocket) tự chạy trên Edge Node khi mở app, tiếp nhận yêu cầu kết nối từ mạng LAN không cần internet.
* [ ] Thiết lập thành công phiên truyền P2P WebRTC giữa Android và Windows Desktop qua mạng nội bộ.
* [ ] Độ trễ hình ảnh đo đạc thực tế $< 200\text{ms}$ trong mạng Wi-Fi cục bộ tiêu chuẩn (Mục tiêu O1).
* [ ] Xử lý decode thông số `getStats()` chạy hoàn toàn trong **Dart Isolate** riêng (NFR-03), không gây giật lag giao diện (giữ vững 60 FPS trên Desktop).
* [ ] Lớp phủ OSD (HUD Overlay) hiển thị chuẩn: Tên Camera, Timestamp, FPS, Latency (RTT), Bitrate, Packet Loss.

---

## 2. DANH SÁCH DEPENDENCIES CẦN BỔ SUNG
Cập nhật vào `pubspec.yaml`:

```yaml
dependencies:
  # WebRTC Engine (v1.x modern libwebrtc)
  flutter_webrtc: ^1.7.0

  # Embedded Local Signaling Server (Dành cho Android Edge Node)
  shelf: ^1.4.3
  shelf_web_socket: ^3.0.0
  shelf_router: ^1.1.5
  web_socket_channel: ^3.0.2

  # Network Info (Lấy IP LAN của thiết bị)
  network_info_plus: ^6.1.1
```

---

## 3. BẢNG PHÂN RÃ CÔNG VIỆC CHI TIẾT (TASK BREAKDOWN)

### Task 1.1: Local Embedded Signaling Server (Edge Node)
* [ ] Xây dựng `LocalSignalingServer` sử dụng `shelf` và `shelf_web_socket`:
  * Mở cổng nội bộ (Default: `8888`).
  * Cung cấp endpoint HTTP `GET /status` trả về thông tin thiết bị (ID, Model, Pin).
  * Cung cấp endpoint WebSocket `GET /ws/signaling` để trao đổi gói tin bắt tay P2P.
* [ ] Định nghĩa giao thức gói tin Signaling (JSON DTOs):
  * `SignalingMessage`: `type` (`offer`, `answer`, `candidate`), `sdp`, `candidateMap`.
* [ ] Tích hợp `NetworkInfo` để lấy địa chỉ IP LAN cục bộ (e.g. `192.168.1.x`) và hiển thị mã QR / văn bản trên màn hình Android.

### Task 1.2: Media Stream Driver & Camera Pipeline (Android)
* [ ] Khởi tạo `RTCVideoRenderer` trong Data Layer (`WebRtcMediaDataSource`).
* [ ] Lấy luồng `MediaStream` thông qua `navigator.mediaDevices.getUserMedia`:
  ```dart
  final mediaConstraints = <String, dynamic>{
    'audio': true,
    'video': {
      'mandatory': {
        'minWidth': '1280',
        'minHeight': '720',
        'minFrameRate': '30',
      },
      'facingMode': 'environment',
      'optional': [],
    }
  };
  ```
* [ ] Xử lý cấu hình ICE Server tối ưu cho mạng LAN:
  * Không đưa STUN server công cộng vào danh sách khi không có Internet; chỉ dùng `iceTransportPolicy: all` và ưu tiên host candidates cục bộ.

### Task 1.3: WebRTC Peer Connection & State Management
* [ ] Tầng Domain:
  * Entity: `StreamSession`, `ConnectionQuality`, `MediaTrackState`.
  * Repository Interface: `IWebRtcRepository`.
  * Use Cases: `StartStreamingUseCase`, `ConnectToPeerUseCase`, `StopStreamingUseCase`.
* [ ] Tầng Data:
  * Triển khai `WebRtcRepositoryImpl`:
    * Khởi tạo `RTCPeerConnection` với cấu hình DTLS/SRTP mặc định.
    * Gắn audio/video tracks vào peer.
    * Lắng nghe `onIceCandidate` và gửi qua WebSocket Signaling.
    * Xử lý Offer / Answer exchange.
* [ ] Tầng Presentation:
  * `StreamingBloc` (`StreamingEvent`, `StreamingState`):
    * States: `StreamingInitial`, `SignalingWaiting`, `Connecting`, `ConnectedLive`, `ConnectionFailed`.

### Task 1.4: Command Center Receiver View (Windows Desktop)
* [ ] Xây dựng màn hình `SingleStreamView`:
  * Ô nhập IP thủ công của Edge Node (kết nối trước khi có mDNS ở Phase 2).
  * Nút "Connect Stream".
  * Widget `RTCVideoView` render luồng video nhận về với chế độ phóng to/thu nhỏ tương thích (`RTCVideoViewObjectFit.RTCVideoViewObjectFitContain`).

### Task 1.5: Đa luồng Dart Isolate cho Telemetry Stats Engine (NFR-03)
* [ ] Xây dựng `WebRtcStatsIsolateEngine`:
  * Khởi tạo `Isolate` riêng biệt nhận danh sách thô từ `peerConnection.getStats()`.
  * Tính toán công thức:
    * $\text{Bitrate (kbps)} = \frac{(\text{bytesReceived}_t - \text{bytesReceived}_{t-1}) \times 8}{1000 \times \Delta t}$
    * $\text{FPS} = \text{framesDecodedPerSec}$
    * $\text{Round Trip Time (RTT/Latency)} = \text{currentRoundTripTime} \times 1000\text{ (ms)}$
    * $\text{Packet Loss Rate} = \frac{\text{packetsLost}}{\text{packetsReceived} + \text{packetsLost}} \times 100\%$
  * Bắn kết quả dạng `Stream<StreamTelemetry>` về Main UI Thread mỗi 1000ms.
* [ ] Xây dựng Widget `SentinelOsdOverlay`:
  * Lớp phủ bán trong suốt trên góc video stream.
  * Hiển thị: Chip tag xanh/đỏ trạng thái kết nối, FPS (màu xanh lá nếu $\ge 28$, vàng nếu $15-27$, đỏ nếu $<15$), Latency (ms), Bitrate (kbps).

---

## 4. HƯỚNG DẪN KIỂM THỬ & XÁC MINH (VERIFICATION)
1. **Kiểm thử máy chủ Signaling cục bộ:**
   * Khởi động app trên Android hoặc giả lập.
   * Dùng trình duyệt hoặc curl trên PC gõ `http://<ip-android>:8888/status` $\rightarrow$ Trả về JSON trạng thái `200 OK`.
2. **Kiểm thử bắt tay WebRTC 1-1:**
   * Mở app trên Windows Desktop, nhập `ws://<ip-android>:8888/ws/signaling`.
   * Bấm Connect $\rightarrow$ Luồng camera Android xuất hiện trên Windows trong vòng $< 1.5\text{s}$.
3. **Đo đạc chỉ số:**
   * Lớp phủ OSD hiển thị FPS ổn định $\approx 30$, Latency $< 200\text{ms}$ trên cùng mạng Wi-Fi.
   * Quan sát Task Manager trên Windows: UI Thread giữ vững 60 FPS, không có hiện tượng giật chuột khi stream.

---

## 5. GHI CHÚ PONYTAIL (SHORTCUTS & RỦI RO KỸ THUẬT)
* **Shortcut:** Ở Phase 1, dùng ô nhập IP thủ công thay vì chờ làm mDNS để có thể test ngay luồng WebRTC giữa 2 thiết bị mà không phụ thuộc lẫn nhau.
* **Cạm bẫy STUN:** Tuyệt đối không thêm `stun:stun.l.google.com:19302` nếu test trong mạng Hotspot không có 4G/Internet; WebRTC sẽ mất 10-30s chờ timeout trước khi fallback về local candidate. Hãy dùng mảng `iceServers: []` rỗng cho mạng LAN thuần.
* **Cấp quyền Windows:** Khi mở cổng `8888` trên Windows (nếu chạy test), Windows Firewall sẽ hiện popup yêu cầu cấp quyền; chọn "Private Network".
