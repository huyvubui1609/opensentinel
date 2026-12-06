# AGENTS.md — OpenSentinel Platform

> **Operating guidelines and development rules for AI Agents working on `opensentinel`.**  
> Every interaction, architectural proposal, and code modification must strictly adhere to the standards outlined below.

---

## 1. Project Vision & Core Principles

**OpenSentinel** is an open-source, non-commercial (PolyForm Noncommercial 1.0.0) **Edge Surveillance & Mission Control Platform**. It repurposes aging Android smartphones into intelligent, low-power **Edge Nodes** (cameras & environmental sensors) paired seamlessly with a **Windows Desktop Command Center** and a lightweight **Web Field Monitor** over local networks.

### ⚠️ Strict Architectural Commandments:
1. **Zero-Cloud & Absolute Data Sovereignty (NFR-04):**
   - **Never** route video, audio, or telemetry frames through third-party cloud servers or external STUN/TURN relays.
   - All communications must resolve strictly within the local area network (LAN / Ad-hoc Wi-Fi Hotspot) over peer-to-peer WebRTC encrypted with DTLS/SRTP.
2. **Ultra-Low Latency Direct Pipeline (< 200ms - Objective O1):**
   - Stream video via WebRTC RTP directly from device to console.
   - Run an **Embedded HTTP/WebSocket Signaling Server** directly on the Android Edge Node (`shelf`) so clients can handshake without external brokers.
3. **Zero-Config LAN Discovery (< 3s - Objective O2):**
   - Automatically broadcast and discover services using mDNS/DNS-SD (`_opensentinel._tcp` via `nsd`) and proximity BLE. Manual IP input is strictly a dev fallback.
4. **Non-Blocking Main Thread & Dart Isolates (NFR-03):**
   - **Never** compute heavy operations (RTP stats parsing, frame differencing, MP4 encoding, disk I/O) on the Flutter Main UI Thread.
   - Strictly offload compute workloads to dedicated **Dart Isolates** (`compute` / `Isolate.spawn`) to preserve 60 FPS UI responsiveness.
5. **Clean Architecture & Decoupled Hardware (NFR-06 & NFR-07):**
   - Enforce clean separation across **Domain** (Pure Dart Entities & Use Cases), **Data** (WebRTC/BLE/mDNS Drivers & Repositories), and **Presentation** (`flutter_bloc` Event-State streams).
   - All hardware modules must be injected via `get_it` + `injectable` to guarantee testability with mocks without physical devices.

---

## 2. Coding Philosophy (Ponytail — Lazy Senior Dev Mode)

Adopt the **Ponytail** engineering ethos: *The best code is the code never written. Solve the entire problem with the minimum amount of new code.*

- **YAGNI (You Aren't Gonna Need It):** Reject speculative code, over-abstracted wrappers, and unnecessary abstractions when standard Flutter/Dart libraries suffice.
- **Shortest Working Diff:** Aim for the minimal diff that completely satisfies the scope—including updating affected callers, tests, and configurations.
- **No Speculative Code:** Avoid premature optimization, unused options, or "for-later" helpers nobody asked for.
- **Explicit Shortcut Tracking:** If an intentional shortcut or interim limitation is taken, always tag it with:
  `// shortcut: <known limit>, <when to upgrade>`
- **Concise Reporting:** Conclude every response with 1–2 plain sentences stating what was skipped or unverified and any technical risk the user must know.

---

## 3. UI/UX Standards (Tactical Mission Control HUD)

The visual design system of OpenSentinel reflects a mission-critical, professional command center:

1. **Tactical Dark Theme (HUD Palette):**
   - Background: `#0B0F19` (Deep Obsidian / Space Cadet).
   - Surface / Card: `#111827` (Rich Graphite).
   - Accents: `#10B981` (Sentinel Emerald for active feeds) & `#3B82F6` (Electric Blue for discovery).
   - Warning / Alert: `#EF4444` (Crimson Red for sirens/errors) & `#F59E0B` (Amber for degraded bitrate).
   - Typography: Monospaced figures (Roboto Mono / JetBrains Mono) for timestamps, FPS, bitrate, and telemetry meters.
2. **Multi-View Responsiveness (Desktop):**
   - Support seamless transitions between $1\times 1$ Focus View, $2\times 2$ Grid, and Multi-Feed Grid with zero dropped frames.
   - Maintain a minimum interactive touch/click target of **44×44px** for all hardware control actuators (Torch, Camera Switch, Siren).
3. **On-Screen Display (OSD Overlay):**
   - Semi-transparent HUD overlay on video tiles with dynamic color coding:
     - FPS: Green ($\ge 28$), Amber ($15–27$), Red ($< 15$).
     - Latency (RTT): Green ($< 200\text{ms}$), Amber ($200–500\text{ms}$), Red ($> 500\text{ms}$).
4. **Accessibility (WCAG AA):**
   - Text contrast ratio must meet or exceed **4.5:1** against dark surveillance surfaces.

---

## 4. Cross-Platform Capability Routing Matrix

A single Flutter codebase powers all 3 operational roles:

| Platform | Primary System Role | Core Capabilities |
| :--- | :--- | :--- |
| **Android** | **Edge Node (Camera / Sensor)** | Hardware Camera/Mic capture, Embedded Local Signaling Server (`shelf`), mDNS Advertiser (`_opensentinel._tcp`), BLE Peripheral Advertiser, Hardware Actuators (Flash/Torch, Front/Back switch, Siren, Zoom), Black Screen Battery Saver mode. |
| **Windows** | **Command Center Console** | mDNS Scanner (`nsd`), BLE Central Scanner (`universal_ble` / `win_ble`), Multi-stream WebRTC Receiver (1x1, 2x2, Focus), Telemetry HUD (FPS, Latency, Bitrate), MP4 Evidence Recording, SQLite Local Database (`sqflite_common_ffi`). |
| **Web** | **Field Monitor (Browser)** | Zero-install lightweight viewer, URL-parameter auto-connect, WebRTC video render via HTML5 Video element. |

### Role Resolution Rules:
```dart
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

AppRole resolveDefaultRole() {
  if (kIsWeb) return AppRole.fieldMonitor;
  if (Platform.isAndroid) return AppRole.edgeNode;
  if (Platform.isWindows) return AppRole.commandCenter;
  return AppRole.commandCenter; // Fallback
}
```
*Always provide a manual Role Switcher in debug builds or app settings for multi-instance emulator testing.*

---

## 5. Architectural Directory Layout

```text
opensentinel/lib/
├── core/
│   ├── constants/             # Default ports (8888), Service UUIDs, Network timeouts
│   ├── di/                    # injection.dart, injection.config.dart (get_it + injectable)
│   ├── errors/                # Failure, Exception definitions
│   ├── network/               # Local IP resolver, network state tracker
│   ├── platform/              # PlatformDetector & Role definitions
│   ├── theme/                 # SentinelTheme (Tactical Dark HUD)
│   └── utils/                 # Loggers, Isolates runner helpers
├── features/
│   ├── app_role/              # Role Cubit & Multiplatform shell navigation
│   ├── discovery/             # mDNS (nsd) & BLE (universal_ble/win_ble)
│   │   ├── domain/            # Entities, IDiscoveryRepository, Use Cases
│   │   ├── data/              # NsdDiscoveryDataSource, BleDataSource
│   │   └── presentation/      # NodeListBloc, DiscoveryRadarWidget
│   ├── streaming/             # WebRTC PeerConnection, MediaStream, Local Signaling
│   │   ├── domain/            # StreamSession, IWebRtcRepository, Use Cases
│   │   ├── data/              # WebRtcMediaDataSource, LocalSignalingServer
│   │   └── presentation/      # StreamingBloc, MultiViewGrid, OsdOverlayWidget
│   ├── telemetry/             # WebRTC DataChannel remote control & device stats
│   │   ├── domain/            # TelemetryMessage, ActuatorCommand, Use Cases
│   │   └── presentation/      # ActuatorToolbarWidget, BatteryThermalBadge
│   └── local_storage/         # SQLite Evidence DB & Local MP4 Recorder
│       ├── domain/            # EvidenceLog, IStorageRepository
│       └── data/              # SqliteDatabaseHelper, EvidenceFileDataSource
└── main.dart                  # Application bootstrap & dependency injection init
```

---

## 6. Codebase Intelligence & Navigation (CodeGraph & Graphify — BẮT BUỘC)

> ⚠️ **TIẾT KIỆM TOKEN & BẢO TOÀN NGỮ CẢNH (MANDATORY TOKEN-SAVING CONSTRAINTS):**  
> Dự án đã được hệ thống hóa toàn diện bằng **CodeGraph** (AST Symbol-level) và **Graphify** (Macro-Architecture/Community Graph).  
> **NGHIÊM CẤM** Agent đọc file hàng loạt (`read_file` tràn lan) hoặc dùng shell grep (`Select-String` / `grep`) để mò mẫm code khi chưa tra cứu đồ thị tri thức!

### 🎯 Quy định sử dụng công cụ:
1. **Tra cứu chi tiết mã nguồn (Symbol-Level Navigation) $\rightarrow$ BẮT BUỘC CodeGraph:**
   - Khi cần hiểu class, method, callers, callees, DI registration, hay test coverage:
     - Dùng MCP tool: `codegraph_explore` (trả về code + call paths trong 1 turn duy nhất).
     - Hoặc CLI: `codegraph explore "<symbol or question>"`, `codegraph callers "<symbol>"`, `codegraph callees "<symbol>"`.
   - Giảm 90–95% lượng token tiêu thụ so với việc mở đọc thủ công từng file.

2. **Tra cứu kiến trúc tổng thể & quan hệ module (Macro-Architecture) $\rightarrow$ BẮT BUỘC Graphify:**
   - Khi bước vào tính năng mới, tái cấu trúc hoặc tìm luồng dữ liệu xuyên suốt giữa các domain/data layer:
     - Dùng CLI: `graphify query "<question or feature>"` (BFS traversal cho ngữ cảnh rộng, DFS cho luồng sâu).
     - Tìm đường kết nối giữa 2 khái niệm: `graphify path "<NodeA>" "<NodeB>"`.
     - Hoặc đọc báo cáo tóm tắt kiến trúc tại: `graphify-out/GRAPH_REPORT.md` (phát hiện God nodes, import cycles).

---

### 🔄 Chiến lược Vòng đời Cập nhật (Start vs End of Phase):
| Giai đoạn | Hành động bắt buộc | Mục đích & Tiết kiệm tài nguyên |
| :--- | :--- | :--- |
| **ĐẦU MỖI PHASE** *(Phase Kickoff & Research)* | **CHỈ ĐỌC / QUERY INDEX SẴN CÓ**<br>• Dùng `graphify query` để nắm bức tranh toàn cảnh.<br>• Dùng `codegraph explore` để định vị đúng các symbol cần mở rộng. | **TUYỆT ĐỐI KHÔNG REBUILD.** Tiết kiệm 100% token quét lại toàn bộ repository vì index từ cuối phase trước vẫn hoàn toàn đồng bộ với `main`. |
| **TRONG KHI LÀM** *(Development)* | Tận dụng index hiện tại.<br>Chỉ chạy `codegraph sync .` khi có đợt refactor cấu trúc file lớn. | Giữ context tập trung vào diff nhỏ nhất (Ponytail mode). |
| **CUỐI MỖI PHASE** *(Phase Milestone Gate)* | **BẮT BUỘC CHẠY ĐỒNG BỘ:**<br>```powershell<br>codegraph sync .<br>graphify update .<br>``` | **Chốt hạ snapshot kiến trúc:** Cập nhật lại toàn bộ AST và đồ thị phụ thuộc tương ứng với Milestone tag; phát hiện God nodes hoặc architecture drift trước khi đóng Phase. |

---

### 🛡️ 3 Tầng Chốt chặn ép Agent tuân thủ (3-Tier Enforcement):
1. **Tầng 1 (Antigravity Global Prompt):** Khi tồn tại thư mục `.codegraph/` tại repo root, prompt hệ thống tự động kích hoạt rule: *"reach for CodeGraph BEFORE grep/find or reading files"*.
2. **Tầng 2 (Project Guidelines `AGENTS.md`):** Điều khoản cấm đọc file hàng loạt tại Mục 6 này.
3. **Tầng 3 (Git Hook / Quality Script):** Script `tool/pre_commit_check.ps1` kiểm tra tính toàn vẹn của `.codegraph/` và bảo đảm `.gitignore` chặn rò rỉ cache đồ thị ra git history.

---

## 7. Verification & Quality Assurance Workflow

Before signing off on any code change or finishing a task, execute the quality gate:

```powershell
flutter analyze
flutter test
```

- **Zero-Tolerance Quality Gate:** `flutter analyze` must pass with **0 errors and 0 warnings** (`No issues found!`).
- **Self-Checking Logic:** Every non-trivial logic block (Signaling JSON parser, DataChannel command deserializer, Telemetry stats math, SQLite schema migration) must have a focused unit test.
- **DI Code Generation:** Whenever modifying `@injectable` annotations, execute:
  ```powershell
  dart run build_runner build --delete-conflicting-outputs
  ```

### 🌿 Solo Git Workflow (Trunk-Based, Spikes & Milestone Tags)

Since OpenSentinel is maintained as a focused solo project without external contributors, reject complex GitFlow, intermediate `develop` branches, and self-approved Pull Requests (YAGNI):

1. **Trunk-Based on `main`:**
   - Commit directly to `main` **CHỈ SAU KHI** đã hoàn thành và vượt qua toàn bộ **BƯỚC BẮT BUỘC TRƯỚC KHI COMMIT VÀ PUSH** bên dưới.
   - Use clear conventional commit messages:
     - `feat(phase-0): setup clean architecture and di foundation`
     - `feat(discovery): implement mdns local node advertising`
     - `fix(streaming): resolve webrtc rtp frame drop on windows`
2. **Spike Branches for High-Risk Exploration:**
   - When attempting high-risk, volatile prototypes (e.g., C++ Native Assets FFI, raw hardware camera quirks, breaking WebRTC refactors), isolate changes in a temporary spike branch:
     ```bash
     git checkout -b spike/<feature-name>
     ```
   - **Success:** Fast-forward or squash merge into `main` after passing the quality gate, then delete the spike branch.
   - **Failure / Dead End:** Discard and delete the branch immediately with zero collateral damage to `main`.
3. **Milestone Tagging:**
   - Upon completing each architectural Phase or major deliverable, create an annotated tag:
     ```bash
     git tag -a v0.1.0-phase0 -m "Milestone: Phase 0 Architecture Foundation completed"
     ```

### 🔒 BƯỚC BẮT BUỘC TRƯỚC KHI COMMIT VÀ PUSH (Mandatory Pre-Commit & Pre-Push Gate)
> ⚠️ **NGHIÊM CẤM:** Tuyệt đối KHÔNG chạy `git commit` hay `git push` nếu chưa thực hiện đầy đủ 4 bước kiểm tra tuần tự dưới đây. Git hooks tự động tại `.githooks/` (`core.hooksPath .githooks`) sẽ lập tức chặn lệnh nếu phát hiện vi phạm.

```powershell
# Chạy script tự động hóa toàn bộ Quality & Security Gate trước khi commit/push:
./tool/pre_commit_check.ps1
```

1. **Bước 1: Quality Gate (Phân tích tĩnh & Kiểm thử tự động 100%)**
   - `flutter analyze`: Bắt buộc đạt **0 errors, 0 warnings** (`No issues found!`).
   - `flutter test --no-pub`: Bắt buộc đạt **100% pass** toàn bộ unit tests.
   - Khi có thay đổi annotation `@injectable`: Bắt buộc chạy `dart run build_runner build --delete-conflicting-outputs`.

2. **Bước 2: Ponytail Audit & Review Gate (`/ponytail-review` & `/ponytail-audit`)**
   - Rà soát tính tinh gọn: Đảm bảo diff là nhỏ nhất có thể (Shortest Working Diff, Lean, YAGNI), loại bỏ code speculative / dead code.
   - Rà soát callers/callees: Đảm bảo thay đổi không làm vỡ các module liên quan và mọi logic rủi ro mới đều có test đi kèm.
   - Rà soát sổ nợ kỹ thuật: Mọi đường tắt tạm thời phải được đánh dấu rõ:
     `// shortcut: <known limit>, <when to upgrade>`

3. **Bước 3: Security & Network Ports Gate (`/security-audit`)**
   - **Rà soát cổng mạng mở:**
     - Port 8888 (TCP): Server `shelf` phải có giới hạn client (`maxSignalingClients = 8`), kích thước payload tối đa ($\le 64\text{KB}$), CORS header cho Web Monitor.
     - Port 8889 (UDP): Kiểm tra dải cổng hợp lệ `[1..65535]` trên mọi beacon nhận được.
     - WebRTC dynamic ports: Tuyệt đối rỗng `iceServers: []` (Zero-Cloud Enforcer), bắt buộc mã hóa DTLS/SRTP (`DtlsSrtpKeyAgreement: true`).
     - DataChannel: Sanitize toàn bộ input người dùng/lệnh (clamping số thực, kiểm tra `isFinite`, độ dài chuỗi $\le 128$).
   - **Vệ sinh Git & Bí mật:**
     - Kiểm tra [.gitignore](file:///c:/Users/Vu%20Bui/StudioProjects/opensentinel/.gitignore) và `git status` trước khi stage/commit.
     - Tuyệt đối không stage/commit file bí mật (`.env*`, `*.pem`, `*.key`, `*.keystore`, `*.jks`, `key.properties`, `local.properties`), file bằng chứng giám sát video/audio (`*.mp4`, `*.h264`, `*.db`, `*.sqlite`) hoặc cache platform/build.

4. **Bước 4: Minh bạch Báo cáo (Audit Transparency)**
   - Trong phản hồi trước/khi commit, Agent phải xuất báo cáo tóm tắt xác nhận đã hoàn tất cả 4 bước kiểm tra trên kèm kết luận an ninh rõ ràng.

### 🛡️ Mandatory Review & Audit Constraints:
1. **Sau mỗi lượt code xong (Per-Turn / Per-Change Gate):**
   - **BẮT BUỘC** thực hiện review theo quy trình `/ponytail-review`.
   - **Mục tiêu:** Kiểm tra tính đúng đắn của logic, an toàn dữ liệu, tính tinh gọn (Lean/YAGNI), kiểm tra code kết nối (callers/callees) và xác nhận mọi logic rủi ro mới đều có test đi kèm.
2. **Sau mỗi MVP, Feature hoặc Milestone hoàn thành (Milestone / Release Gate):**
   - **BẮT BUỘC** thực hiện audit kỹ thuật toàn diện theo `/ponytail-audit`.
   - **Mục tiêu:** Quét toàn bộ repository để tìm bug tiềm ẩn, lỗ hổng hiệu năng, điểm nghẽn chịu tải (CPU/Memory leaks), dead code, rà soát danh sách nợ kỹ thuật (`// shortcut:` ledger) và đối chiếu với 4 chỉ số SMART (O1, O2, O3, O4) trong BRD.
3. **Bảo mật & Chủ quyền Dữ liệu (Security Gate):**
   - **BẮT BUỘC** chạy `/security-audit` trước khi bàn giao các module mạng/server (đặc biệt là Embedded Signaling Server `shelf`, WebRTC DTLS/SRTP handshake, xác thực BLE và input validation trên DataChannel).
   - **BẮT BUỘC** kiểm tra vệ sinh `.gitignore` và `git status` trước mỗi lần commit: tuyệt đối không stage/commit file bí mật (`.env*`, `*.pem`, `*.key`, `*.keystore`, `*.jks`, `key.properties`, `local.properties`), file bằng chứng giám sát video/audio (`*.mp4`, `*.h264`, `*.db`) hay cache platform/build.
   - Nếu dự án có tích hợp backend lưu trữ hoặc đồng bộ đám mây sử dụng Supabase, **BẮT BUỘC** kích hoạt `/supabase-security-audit` để kiểm tra RLS (Row-Level Security), secret leakage và trust boundaries.
4. **Kiểm tra Trải nghiệm & Giao diện (UI/UX Quality Gate):**
   - Kích hoạt `/ui-ux-pro-max` và `/ui-styling` để rà soát tính nhất quán của bảng màu HUD Tactical, độ phản hồi 60 FPS, độ tương phản WCAG AA ($\ge 4.5:1$) và kích thước tap/click target $\ge 44\times 44\text{px}$.
   - Sử dụng `/generative_ui` khi cần tạo biểu đồ telemetry, widget HTML tương tác hoặc bảng theo dõi trạng thái thiết bị trực quan trong báo cáo.

---

## 8. Installed Plugins, MCP Tools & Specialized Skills Arsenal

AI Agents working on OpenSentinel must proactively leverage the installed toolset:

### A. Flutter & Dart MCP Tools & Skills (`flutter_dart-mcp-server`)
- **Static Analysis & Formatting:** `dart_fix`, `dart_format`, and skill `dart-run-static-analysis`.
- **Testing:** `dart-add-unit-test` (repositories, use cases, signaling serialization), `flutter-add-widget-test` (multi-view grid, OSD overlay).
- **Diagnostics:** `flutter-fix-layout-issues` (solving desktop multi-grid overflow), `dart-fix-runtime-errors`.
- **Architecture Best Practices:** Follow `flutter-apply-architecture-best-practices` for layered domain/data/presentation decoupling.

### B. Android Device Hub (`android-cli-plugin`)
- **Edge Node Verification:** Use `android-cli` and `android-device-hub` to mirror and inspect running Android camera instances, check orientation changes, test permission requests, and take screenshots via ADB.

### C. UI/UX Pro Max, UI Styling & Generative UI Arsenal
- **`/ui-ux-pro-max` (Design Intelligence):** Sử dụng khi thiết kế hoặc audit giao diện HUD, tra cứu bảng màu công nghiệp, 141 nguyên tắc UX di động/desktop, và tỷ lệ tương phản WCAG AA.
- **`/ui-styling` (Design Tokens & Styling Patterns):** Áp dụng kiến trúc token 3 lớp (primitive $\rightarrow$ semantic $\rightarrow$ component), quy chuẩn typography monospaced cho telemetry meters, và tối ưu hóa layout responsive trên Desktop multi-grid.
- **`/generative_ui` (Interactive Dashboards & Artifacts):** Tạo các widget HTML/SVG tương tác hiển thị đồ thị RTT/FPS thời gian thực, sơ đồ mạng P2P trực quan hoặc dashboard telemetry sinh động khi tương tác với người dùng.

### D. Security & Trust Boundaries Arsenal
- **`/security-audit` (Comprehensive Security Audit):**
  - Quét lỗ hổng bảo mật trên Embedded WebSocket/HTTP server (`shelf`), chống tấn công DoS trong mạng LAN, rà soát buffer overflow khi xử lý frame nhị phân, kiểm tra xác thực DTLS/SRTP và đảm bảo không có rò rỉ dữ liệu ra Internet (Zero-Cloud Enforcer).
- **`/supabase-security-audit` (Postgres & Supabase Security Audit):**
  - Kích hoạt khi có module backend hoặc hybrid cloud sync dùng Supabase: audit toàn diện Row-Level Security (RLS), phân quyền multi-tenant, bảo vệ API keys/service_role keys và client-backend trust boundaries.

### E. Gemini API & Docs MCP (`gemini-api_gemini-api-docs`)
- Reference upstream Google SDK and real-time streaming architectures when evaluating WebRTC/WebSocket patterns.
