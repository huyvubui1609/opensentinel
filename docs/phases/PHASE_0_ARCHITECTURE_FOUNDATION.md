# GIAI ĐOẠN 0: NỀN TẢNG KIẾN TRÚC & DEPENDENCY INJECTION (PHASE 0)
> **Trọng tâm:** Thiết lập khung Clean Architecture chuẩn, cấu hình Dependency Injection (`get_it` + `injectable`), State Management (`flutter_bloc`), và cơ chế điều hướng vai trò đa nền tảng (Platform Role Routing).

---

## 1. MỤC TIÊU & TIÊU CHUẨN HOÀN THÀNH (DEFINITION OF DONE)
* [ ] Hoàn thiện cây thư mục Clean Architecture tách biệt 3 tầng: `core/`, `features/`, với Domain, Data, Presentation.
* [ ] Cấu hình xong Dependency Injection (`get_it` + `injectable`) cho phép mock toàn bộ hardware/network driver khi viết test.
* [ ] Khởi tạo hệ thống Theme tối màu chuyên dụng (Tactical Mission Control Dark Theme) chuẩn 60 FPS.
* [ ] Cơ chế tự động nhận diện vai trò khi khởi động ứng dụng:
  * **Android:** Chuyển vào chế độ **Edge Node**.
  * **Windows Desktop:** Chuyển vào chế độ **Command Center**.
  * **Web:** Chuyển vào chế độ **Field Monitor**.
  * Cung cấp menu Debug Switcher để chuyển vai trò thủ công khi chạy giả lập.

---

## 2. DANH SÁCH DEPENDENCIES CẦN CÀI ĐẶT
Cập nhật vào `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

  # State Management & Architecture
  flutter_bloc: ^9.1.2
  equatable: ^2.0.7
  get_it: ^9.3.0
  injectable: ^3.0.0

  # Concurrency & Helpers
  uuid: ^4.5.1
  logger: ^2.5.0

  # Hardware Info & Power Management
  device_info_plus: ^11.3.0
  battery_plus: ^6.2.1
  wakelock_plus: ^1.2.8
  permission_handler: ^11.3.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  injectable_generator: ^3.1.3
  build_runner: ^2.4.15
  mocktail: ^1.0.4
```

---

## 3. BẢNG PHÂN RÃ CÔNG VIỆC CHI TIẾT (TASK BREAKDOWN)

### Task 0.1: Cấu trúc Thư mục Clean Architecture
* [ ] Tạo cấu trúc thư mục chuẩn:
  ```text
  lib/
  ├── core/
  │   ├── constants/            # Port mặc định (Signaling 8888), Service UUIDs
  │   ├── di/                   # injection.dart, injection.config.dart
  │   ├── errors/               # Failure, Exception definitions
  │   ├── network/              # IP Address Resolver, Network State
  │   ├── platform/             # PlatformDetector (Android, Windows, Web)
  │   ├── theme/                # SentinelTheme (Dark tactical, Neon accents)
  │   └── utils/                # Loggers, Extensions
  ├── features/
  │   ├── app_role/             # Quản lý chế độ (Edge Node, Command Center, Web Monitor)
  │   ├── discovery/            # Domain & Data contracts cho mDNS/BLE
  │   ├── streaming/            # Domain & Data contracts cho WebRTC
  │   ├── telemetry/            # Protocol & DataChannel contracts
  │   └── local_storage/        # SQLite Evidence DB contracts
  └── main.dart
  ```

### Task 0.2: Cấu hình Dependency Injection (`get_it` + `injectable`)
* [ ] Tạo `lib/core/di/injection.dart` với hàm `configureDependencies(String environment)`.
* [ ] Định nghĩa các Environment: `Environment.dev`, `Environment.prod`, `Environment.test`.
* [ ] Tạo `build.yaml` tối ưu hóa thời gian build của `build_runner`.

### Task 0.3: Core Platform Detector & Role Switcher
* [ ] Tạo `PlatformRole` enum: `edgeNode`, `commandCenter`, `fieldMonitor`.
* [ ] Xây dựng `AppRoleCubit` và `AppRoleState` (`flutter_bloc`):
  * Tự động phát hiện OS:
    * `Platform.isAndroid` $\rightarrow$ Mặc định `edgeNode`.
    * `Platform.isWindows` $\rightarrow$ Mặc định `commandCenter`.
    * `kIsWeb` $\rightarrow$ Mặc định `fieldMonitor`.
  * Cho phép người dùng chuyển đổi vai trò thủ công trong Drawer/AppBar.

### Task 0.4: Theme & Khung Giao diện Nền tảng (Tactical Dark UI)
* [ ] Định nghĩa bảng màu HUD (Heads-Up Display):
  * Background: `#0B0F19` (Deep Obsidian)
  * Surface/Card: `#111827`
  * Accent/Active: `#10B981` (Emerald Sentinel Green)
  * Alert/Warning: `#EF4444` (Crimson Red) & `#F59E0B` (Amber)
  * Typography: JetBrains Mono / Roboto Mono cho các chỉ số telemetry.
* [ ] Xây dựng Widget vỏ khung (Shell Scaffold) phản hồi theo kích thước màn hình (Responsive Wrapper).

---

## 4. HƯỚNG DẪN KIỂM THỬ & XÁC MINH (VERIFICATION)
1. **Kiểm tra DI:**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
   Đảm bảo file `lib/core/di/injection.config.dart` được sinh ra không có lỗi linter.
2. **Kiểm tra khởi động đa nền tảng:**
   * Chạy lệnh `flutter test` kiểm tra unit test của `PlatformDetector` và `AppRoleCubit`.
   * Khởi chạy thử:
     ```bash
     flutter run -d windows
     flutter run -d chrome
     ```
     Màn hình hiển thị đúng giao diện Shell theo từng vai trò.

---

## 5. GHI CHÚ PONYTAIL (SHORTCUTS & RỦI RO KỸ THUẬT)
* **Shortcut:** Không dựng hệ thống theme đa sắc (Light/Dark toggle) vì hệ thống tác nghiệp camera yêu cầu nền tối (Dark HUD) để tiết kiệm năng lượng và chống chói màn hình máy tính.
* **Rủi ro:** Trên môi trường Web, thư viện `dart:io` không khả dụng. Mọi module thuộc `core/platform` hoặc networking phải dùng `foundation.dart` (`kIsWeb`) trước khi gọi các hàm native để tránh crash Web runner.
