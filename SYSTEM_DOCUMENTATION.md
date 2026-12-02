# TÀI LIỆU ĐẶC TẢ KIẾN TRÚC & NGHIỆP VỤ HỆ THỐNG DAILY CREW

> **Dự án**: Daily Crew — Private Daily Photo Challenges (CO3043)  
> **Cập nhật lần cuối**: 02/12/2026  
> **Trạng thái**: Đồng bộ với Assignment 01 Specification, Slide Chương 1–4 & Mã nguồn A02

---

## MỤC LỤC
1. [TỔNG QUAN HỆ THỐNG & STACK CÔNG NGHỆ](#1-tổng-quan-hệ-thống--stack-công-nghệ)
2. [SƠ ĐỒ USE CASE & PHÂN LOẠI MOSCOW](#2-sơ-đồ-use-case--phân-loại-moscow)
3. [KIẾN TRÚC PHÂN TẦNG & BẢO MẬT ẢNH RIÊNG TƯ](#3-kiến-trúc-phân-tầng--bảo-mật-ảnh-riêng-tư)
4. [KIẾN TRÚC DATABASE & SƠ ĐỒ THỰC THỂ QUAN HỆ (ERD)](#4-kiến-trúc-database--sơ-đồ-thực-thể-quan-hệ-erd)
5. [ĐƯỜNG ỐNG XỬ LÝ ẢNH & LƯU TRỮ CỤC BỘ](#5-đường-ống-xử-lý-ảnh--lưu-trữ-cục-bộ)
6. [QUY TẮC NGHIỆP VỤ CỐT LÕI (BUSINESS RULES)](#6-quy-tắc-nghiệp-vụ-cốt-lõi-business-rules)
7. [SƠ ĐỒ TRÌNH TỰ CHI TIẾT (SEQUENCE DIAGRAMS)](#7-sơ-đồ-trình-tự-chi-tiết-sequence-diagrams)
8. [KIẾN TRÚC UI/UX CHUẨN SLIDE CHƯƠNG 3 (4 LĂNG KÍNH)](#8-kiến-trúc-uiux-chuẩn-slide-chương-3-4-lăng-kính)
9. [ĐẶC TẢ MODULE, REST API & TRẠNG THÁI ĐỒNG BỘ CODE](#9-đặc-tả-module-rest-api--trạng-thái-đồng-bộ-code)

---

## 1. TỔNG QUAN HỆ THỐNG & STACK CÔNG NGHỆ

**Daily Crew** là ứng dụng chia sẻ ảnh hằng ngày riêng tư dành cho nhóm bạn nhỏ (*Crews*). Khác với mạng xã hội công khai hay nhóm chat dễ trôi tin nhắn, Daily Crew tổ chức khoảnh khắc theo ngày UTC với cơ chế **Give-to-Get**:
- Mỗi Crew có **tối đa 1 prompt mỗi ngày UTC** (`YYYY-MM-DD`).
- Thành viên chỉ xem được ảnh của các thành viên khác trong ngày hôm đó sau khi chính mình đã nộp ảnh (*Give-to-Get*).
- Không có public discovery, bình luận/chat, follower count hay thuật toán xếp hạng.

### Stack Công nghệ (Technology Baseline):
- **Frontend (Android MVP & Web Demo)**:
  - **Flutter 3.x / Dart 3.x**
  - **Riverpod 3.x**: Quản lý trạng thái tách biệt khỏi Widget UI (`authProvider`, `crewProvider`, `challengeProvider`, `timelineProvider`).
  - **GoRouter**: Điều hướng khai báo, bảo vệ route theo trạng thái đăng nhập (`ShellRoute` cho 4 tab chính).
  - **Dio 5.x**: HTTP client gắn `Bearer JWT` và tự động refresh session khi gặp `401`.
  - **Flutter Secure Storage**: Lưu Access/Refresh Token an toàn trên thiết bị.
  - **Pure Dart `image` (`^4.3.0`) + `camera` + `image_picker`**: Chuẩn hóa ảnh phía client trước khi upload.
- **Backend (Modular Monolith API)**:
  - **NestJS 11 (TypeScript)** — tổ chức theo domain modules (`auth`, `users`, `groups`, `challenges`, `posts`, `storage`).
  - **PostgreSQL + Sequelize ORM**: Đảm bảo ràng buộc duy nhất và transaction metadata.
  - **Private Local File Store**: Lưu file ảnh trên đĩa server kèm metadata trong `stored_files`.

---

## 2. SƠ ĐỒ USE CASE & PHÂN LOẠI MOSCOW

Hệ thống phục vụ 3 tác nhân con người (`Visitor`, `Crew Member`, `Crew Owner`) và 1 dịch vụ thiết bị (`Camera / System Photo Picker`):
- **Must Have (Release Gate):** Đăng ký/đăng nhập/khôi phục phiên (`UC-01`), Tạo/tham gia Crew (`UC-02`, `UC-03`), Xem prompt hôm nay (`UC-05`), Chọn/chụp & nộp ảnh (`UC-06`), Thay thế ảnh có xác nhận (`UC-10`), Xem Crew Feed kèm Give-to-Get (`UC-07`), Kiểm soát quyền truy cập ở server (`FR-PRIV-01`).
- **Should Have:** Quay vòng mã mời (`UC-04`), Owner tạo prompt (`UC-11`), Calendar Timeline chỉ đọc (`UC-08`), 1 Heart reaction/member/post (`UC-09`), Khôi phục draft gián đoạn (`FR-PHOTO-04`).
- **Won't Have (MVP hiện tại):** Xóa tài khoản/nhóm/bài viết trước khi chốt chính sách lưu trữ (`FR-PRIV-02`), thông báo đẩy/nhắc nhở (`FR-NOTI-FICATION-01`), chat/comment.

```mermaid
flowchart LR
  subgraph Actors ["Tác nhân"]
    Visitor["Visitor"]
    Member["Crew Member"]
    Owner["Crew Owner"]
    Device["Camera / Photo Picker"]
  end

  subgraph System ["Daily Crew Mobile & API"]
    UC1["UC-01: Register / Sign in / Restore session"]
    UC2["UC-02 & UC-03: Create or Join private crew"]
    UC5["UC-05: View today's single prompt"]
    UC6["UC-06 & UC-10: Submit or Replace today's photo"]
    UC7["UC-07: Browse Crew Feed (Give-to-Get)"]
    UC4["UC-04: Rotate invite code (Should Have)"]
    UC11["UC-11: Set today's prompt (Should Have)"]
    UC8["UC-08: Browse Calendar Timeline (Should Have)"]
    UC9["UC-09: Add / remove heart (Should Have)"]
    Media["Choose or capture photo"]
  end

  Visitor --> UC1
  Member --> UC1
  Member --> UC2
  Member --> UC5
  Member --> UC6
  Member --> UC7
  Member --> UC8
  Member --> UC9
  UC6 -.->|include| Media
  Media --> Device
  Owner --> UC4
  Owner --> UC11
```

---

## 3. KIẾN TRÚC PHÂN TẦNG & BẢO MẬT ẢNH RIÊNG TƯ

Hệ thống áp dụng kiến trúc **5 tầng logic** (Code & Responsibility Boundaries) theo Slide Chương 4:
1. **Presentation Layer (Flutter):** Screens + Riverpod Providers + Client Infrastructure (`DioClient`, `SecureStorageService`, `ImageCompressor`). Client là *untrusted client*, không tự quyết định phân quyền.
2. **Application Layer (NestJS):** Controllers, `JwtAuthGuard`, Throttler, DTO Validation, Exception Filter (trả `{statusCode, code, message, requestId}`).
3. **Business Layer (NestJS Services):** `AuthService`, `GroupsService`, `ChallengesService`, `PostsService`, `StorageService` thực thi quy tắc nghiệp vụ, kiểm tra membership, owner role, Give-to-Get và cửa sổ UTC.
4. **Persistence Layer:** Repositories thao tác transaction PostgreSQL + Local File Adapter ghi/đọc/xóa file an toàn trên server.
5. **Database & Storage Layer:** PostgreSQL + Private Local File Store (tên file sinh ngẫu nhiên phía server, không lộ đường dẫn tuyệt đối).

---

## 4. KIẾN TRÚC DATABASE & SƠ ĐỒ THỰC THỂ QUAN HỆ (ERD)

Toàn bộ khóa chính sử dụng `UUIDv4`. Các ràng buộc quan trọng gồm:
- `daily_challenges`: `UNIQUE(group_id, challenge_date)` — mỗi crew tối đa 1 prompt mỗi ngày UTC.
- `posts`: `UNIQUE(group_id, author_id, challenge_id)` — mỗi thành viên chỉ có 1 bài nộp hiện hành cho 1 prompt.
- `post_images`: `UNIQUE(post_id)` và `UNIQUE(stored_file_id)` — quan hệ 1:1 giữa bài viết và metadata ảnh hiện tại.
- `post_reactions` *(Should Have)*: Khóa chính tổ hợp `(post_id, user_id)` — tối đa 1 `HEART` / thành viên / bài viết.
- `idempotency_keys`: `UNIQUE(user_id, scope, idem_key)` — chống tạo trùng khi retry, sai body trả `409 CONFLICT`.

```mermaid
erDiagram
    users ||--o{ refresh_sessions : "owns"
    users ||--o{ group_memberships : "has"
    users ||--o{ groups : "owns"
    users ||--o{ posts : "authors"
    users ||--o{ stored_files : "uploads"
    users ||--o{ post_reactions : "reacts"
    users ||--o{ idempotency_keys : "tracks"

    groups ||--o{ group_memberships : "contains"
    groups ||--o{ daily_challenges : "has"
    groups ||--o{ posts : "contains"

    daily_challenges ||--o{ posts : "receives"
    posts ||--|| post_images : "has_current"
    stored_files ||--|| post_images : "backs"
    posts ||--o{ post_reactions : "receives"

    users {
        uuid id PK
        citext email UK
        text password_hash
        varchar display_name "1..40 chars"
        timestamptz created_at
        timestamptz updated_at
    }

    refresh_sessions {
        uuid id PK
        uuid user_id FK
        char token_hash UK "SHA-256"
        uuid family_id
        uuid replaced_by_id FK
        timestamptz expires_at
        timestamptz revoked_at
        timestamptz created_at
    }

    groups {
        uuid id PK
        varchar name "1..40 chars"
        uuid owner_id FK
        char invite_code_hash "HMAC-SHA256"
        timestamptz invite_code_rotated_at
        int max_members "Default 50"
        timestamptz created_at
        timestamptz updated_at
    }

    group_memberships {
        uuid group_id PK,FK
        uuid user_id PK,FK
        enum role "OWNER | MEMBER"
        timestamptz joined_at
    }

    daily_challenges {
        uuid id PK
        uuid group_id FK
        date challenge_date "UTC YYYY-MM-DD"
        varchar prompt "1..200 chars"
        uuid created_by FK "Nullable if seeded"
        timestamptz created_at
    }

    posts {
        uuid id PK
        uuid group_id FK
        uuid author_id FK
        uuid challenge_id FK
        varchar caption "Nullable, <=120 chars"
        timestamptz created_at
        timestamptz updated_at
    }

    post_images {
        uuid id PK
        uuid post_id FK,UK
        uuid stored_file_id FK,UK
        varchar mime_type "image/jpeg"
        int byte_size "<= 307200 (300KB)"
        int width "long edge <= 1280"
        int height "long edge <= 1280"
        timestamptz created_at
        timestamptz updated_at
    }

    stored_files {
        uuid id PK
        uuid uploader_id FK
        varchar relative_path "Server-generated"
        varchar mime_type "image/jpeg"
        int byte_size
        char checksum_sha256
        timestamptz created_at
    }

    post_reactions {
        uuid post_id PK,FK
        uuid user_id PK,FK
        enum reaction_type "HEART"
        timestamptz created_at
    }

    idempotency_keys {
        uuid id PK
        uuid user_id FK
        enum scope "GROUP_CREATE | CHALLENGE_CREATE | POST_SUBMIT"
        uuid idem_key
        char request_hash
        uuid resource_id
        timestamptz expires_at
        timestamptz created_at
    }
```

---

## 5. ĐƯỜNG ỐNG XỬ LÝ ẢNH & LƯU TRỮ CỤC BỘ

### 5.1. Chuẩn hóa ảnh phía Client (`ImageCompressor`)
- Sửa hướng EXIF (`bakeOrientation`) và composite nền trắng nếu nguồn là PNG trong suốt.
- Nếu cạnh dài nhất `> 1280 px`: resize giữ tỷ lệ với `Interpolation.linear`.
- Nén sang **JPEG** (`quality = 80`) với mục tiêu **≤ 300 KB** (`307,200 bytes`). Nếu vẫn vượt ngưỡng, báo lỗi để không âm thầm gửi file quá lớn.

### 5.2. Lưu trữ & Phân phối ảnh phía Server
1. **Upload:** Client gửi `multipart/form-data` kèm `Idempotency-Key` qua `POST /api/v1/groups/:groupId/posts`.
2. **Ghi file an toàn:** Server kiểm tra JWT, membership, cửa sổ UTC, MIME/size; sinh tên file ngẫu nhiên lưu vào thư mục riêng tư trên đĩa server; ghi metadata vào `stored_files`, `posts`, `post_images` trong cùng transaction. Nếu commit DB lỗi, xóa file vừa ghi (hoặc đưa vào hàng đợi dọn dẹp).
3. **Truy cập ảnh bảo mật:**
   - Theo đặc tả `FR-PRIV-01`: Ảnh phải được tải qua route xác thực `GET /api/v1/storage/files/:fileId/download` (kiểm tra lại JWT, membership hiện tại, và Give-to-Get cho ảnh hôm nay; trả `Cache-Control: private, no-store`). **Không dùng static `/uploads/` công khai.**
   - *Lưu ý đồng bộ code hiện tại:* Trong `BE/src/main.ts` vẫn đang bật `app.use('/uploads', express.static(uploadDir))`. Cần tắt dòng này và chuyển URL ảnh sang `/api/v1/storage/files/:fileId/download` trước khi thu thập ảnh thật.

---

## 6. QUY TẮC NGHIỆP VỤ CỐT LÕI (BUSINESS RULES)

1. **Crews & Invitations:**
   - `BR-CREW-01`: Mặc định tối đa **50 thành viên** / crew.
   - `BR-CREW-02`: Chỉ `OWNER` mới có quyền đổi tên crew, xóa thành viên, đặt prompt ngày (Should Have) hoặc xoay vòng mã mời (Should Have).
   - `BR-CREW-03`: Mã mời 8 ký tự lưu dạng hash; khi rotate, mã cũ mất hiệu lực ngay lập tức; nhập mã sai/hết hạn/đã xoay vòng đều trả cùng mã `404` trung lập.
2. **Challenges & Give-to-Get:**
   - `BR-CHAL-01`: Tối đa **1 prompt / crew / ngày UTC**. Cửa sổ nộp bài đóng lúc `00:00:00 UTC` ngày kế tiếp (nộp vào ngày đã đóng trả `409 CHALLENGE_CLOSED`).
   - `BR-SNAP-01`: Mỗi thành viên chỉ có **1 bài nộp hiện hành** cho prompt hôm nay. Lần nộp thứ 2 bắt buộc xác nhận `replace: true` để cập nhật `post_images` và giữ nguyên `posts.id` & `posts.created_at`; file cũ chỉ bị dọn sau khi transaction thay thế commit thành công.
   - `BR-PRIV-01`: **Give-to-Get** — trước khi thành viên nộp bài hôm nay, API không trả về bytes ảnh hay URL ảnh của thành viên khác.

---

## 7. SƠ ĐỒ TRÌNH TỰ CHI TIẾT (SEQUENCE DIAGRAMS)

### 7.1. Nộp hoặc Thay thế ảnh hôm nay (`UC-06` / `UC-10`)

```mermaid
sequenceDiagram
    autonumber
    actor User as Thành viên
    participant App as Flutter (Camera/Preview)
    participant API as NestJS PostsController
    participant Disk as Private Local Disk
    participant DB as PostgreSQL

    User->>App: Chọn/chụp ảnh & nhập caption (<=120)
    App->>App: Chuẩn hóa JPEG (<=1280px, <=300KB)
    User->>App: Bấm Share (hoặc xác nhận Replace)
    App->>API: POST /api/v1/groups/:groupId/posts (Multipart + Idempotency-Key)
    API->>API: Verify JWT, membership, UTC window, MIME/size, replace flag
    API->>Disk: Write generated filename to private directory
    Disk-->>API: Persisted
    API->>DB: Transaction: INSERT/UPDATE posts, post_images, stored_files
    alt DB Commit Thành công
        DB-->>API: Committed
        API-->>App: 201 Created / 200 Replaced (PostModel)
        App-->>User: Báo thành công & mở khóa Give-to-Get
    else DB Commit Thất bại
        API->>Disk: Cleanup orphan file
        API-->>App: Error envelope (4xx/5xx + requestId)
        App-->>User: Giữ caption & hiện nút Retry Upload
    end
```

### 7.2. Xem Crew Feed & Stream ảnh riêng tư (`UC-07` / `FR-PRIV-01`)

```mermaid
sequenceDiagram
    autonumber
    actor User as Thành viên
    participant App as Flutter Feed
    participant API as NestJS API
    participant DB as PostgreSQL
    participant Disk as Private Local Disk

    User->>App: Mở Crew Feed
    App->>API: GET /api/v1/groups/:groupId/posts?limit=20 (+ Bearer JWT)
    API->>DB: Check membership & Give-to-Get state
    alt Chưa nộp bài hôm nay
        API-->>App: 200 OK (Waiting state only, no other-member image refs)
    else Đã nộp bài hôm nay
        API-->>App: 200 OK (Newest-first metadata + opaque fileIds)
        App->>API: GET /api/v1/storage/files/:fileId/download (+ Bearer JWT)
        API->>DB: Recheck membership & Give-to-Get
        API->>Disk: Read private file
        API-->>App: 200 Image bytes (Cache-Control: private, no-store)
    end
```

---

## 8. KIẾN TRÚC UI/UX CHUẨN SLIDE CHƯƠNG 3 (4 LĂNG KÍNH)

Giao diện Flutter (`lib/`) được thiết kế và tinh chỉnh theo 4 lăng kính trong Slide Chương 3:

1. **Component:**
   - 4 tab Bottom Navigation có nhãn rõ ràng + pill chỉ báo (`Home`, `Timeline`, `Crew`, `Profile`).
   - Sử dụng Material 3 `SegmentedButton` (có icon + dấu tích ✓ + nhãn) để chuyển đổi `Feed` / `Calendar` trong `CalendarTimelineScreen`.
   - Chip chọn sĩ số trong `CreateCrewSheet` đi kèm icon `Icons.check_rounded` + `Semantics(selected)`.
2. **Flow:**
   - Mỗi màn hình chỉ có 1 nút chính điền đặc (`ElevatedButton`); nút phụ dùng `OutlinedButton` / `TextButton`.
   - Các `TextField` / `TextFormField` có persistent `labelText` + `helperText` hiển thị yêu cầu nhập liệu *trước* khi người dùng bấm gửi.
   - `PreviewScreen` giữ nguyên caption khi upload lỗi và đổi nút thành `Retry Upload`.
3. **Access:**
   - Dark theme chuẩn (`#0B0B0C` nền, `#1E1E20` card, `#EAEAEF` chữ off-white tránh chói 21:1; `#FFC83D` primary, `#FF6B6B` coral kèm chữ tối `#0B0B0C` đạt ~7.1:1 > 4.5:1).
   - `SnackBarTheme` nền tối `#26272B` chữ `#EAEAEF` đảm bảo độ tương phản.
   - Vùng chạm tối thiểu `≥ 48×48dp` cho nút thả tim, pill chọn crew, tab điều hướng, nút icon; `ProfileSetupScreen` dùng `LayoutBuilder` + `SingleChildScrollView` chống tràn ở **font scale 200%**.
   - Bổ sung `Semantics(header: true)`, `Semantics(button, selected, label)`, `tooltip: 'Navigate up'`, không chỉ dùng màu sắc để báo trạng thái.
4. **State:**
   - Dùng **Skeleton Cards** ở `TodayChallengesScreen` và `CalendarTimelineScreen` khi đang tải dữ liệu thay cho spinner trống.
   - `CameraScreen` hiển thị thông báo lỗi ngôn ngữ tự nhiên (không in raw exception `$e` ra UI) và luôn có phương án dự phòng Photo Picker.

---

## 9. ĐẶC TẢ MODULE, REST API & TRẠNG THÁI ĐỒNG BỘ CODE

| Phân hệ | Đường dẫn / Endpoint chính (`/api/v1`) | Trạng thái & Lưu ý |
| :--- | :--- | :--- |
| **Auth** | `POST /auth/register`, `POST /auth/login`, `POST /auth/refresh`, `PATCH /users/me` | Đã tích hợp `SecureStorageService` & `DioClient` refresh interceptor. |
| **Groups** | `GET /groups`, `POST /groups`, `POST /groups/join`, `PATCH /groups/:id`, `POST /groups/:id/invite/rotate`, `DELETE /groups/:id/members/:uid` | Kiểm tra membership & `OWNER` role phía server. |
| **Challenges** | `GET /groups/:id/challenges/today`, `POST /groups/:id/challenges`, `GET /groups/:id/challenges/calendar` | Client sử dụng `ChallengeModel.isSubmitted` (đã sửa đồng bộ trong `TodayChallengesScreen`). |
| **Posts & Reactions** | `POST /groups/:id/posts`, `GET /groups/:id/posts`, `GET /groups/:id/timeline`, `PUT/DELETE /groups/:id/posts/:postId/reaction` | Nén JPEG client-side + xác nhận khi `replace`. |
| **Storage** | `GET /storage/files/:fileId/download` *(mục tiêu A01)* | Cần tắt static `/uploads` trong `BE/src/main.ts` trước khi dùng ảnh thật. |
| **Verification** | `flutter analyze` (0 compile errors), Unit tests (`image_compressor_test.dart`, `models_test.dart`: 6/6 PASS) | `test/widget_test.dart` cần mock `flutter_secure_storage` để tránh timeout `pumpAndSettle`. |
