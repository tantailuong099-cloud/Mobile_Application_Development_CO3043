# TÀI LIỆU ĐẶC TẢ KIẾN TRÚC & NGHIỆP VỤ HỆ THỐNG DAILY CREW

> **Dự án**: Nền tảng Mạng xã hội Chia sẻ Khoảnh khắc & Thử thách Hằng ngày (Daily Crew Social App)  
> **Cập nhật lần cuối**: 28/11/2026  
> **Trạng thái**: Phiên bản hoàn thiện tổng thể (Full-Stack Architecture & Media Pipeline Documentation)

---

## MỤC LỤC
1. [TỔNG QUAN HỆ THỐNG](#1-tổng-quan-hệ-thống)
2. [SƠ ĐỒ USE CASE TỔNG THỂ (USE CASE DIAGRAM)](#2-sơ-đồ-use-case-tổng-thể)
3. [KIẾN TRÚC DATABASE & SƠ ĐỒ THỰC THỂ QUAN HỆ (ERD)](#3-kiến-trúc-database--sơ-đồ-thực-thể-quan-hệ-erd)
4. [ĐẶC TẢ ĐƯỜNG ỐNG XỬ LÝ ẢNH & LƯU TRỮ CỤC BỘ (MEDIA PIPELINE & LOCAL STORAGE)](#4-đặc-tả-đường-ống-xử-lý-ảnh--lưu-trữ-cục-bộ)
5. [QUY TẮC NGHIỆP VỤ CỐT LÕI (BUSINESS RULES)](#5-quy-tắc-nghiệp-vụ-cốt-lõi-business-rules)
6. [SƠ ĐỒ TRÌNH TỰ CHI TIẾT (SEQUENCE DIAGRAMS)](#6-sơ-đồ-trình-tự-chi-tiết-sequence-diagrams)
7. [SƠ ĐỒ TRẠNG THÁI & LUỒNG HOẠT ĐỘNG (STATE MACHINE & FLOWCHARTS)](#7-sơ-đồ-trạng-thái--luồng-hoạt-động)
8. [ĐẶC TẢ CÁC MODULE CHỨC NĂNG CỐT LÕI](#8-đặc-tả-các-module-chức-năng-cốt-lõi)

---

## 1. TỔNG QUAN HỆ THỐNG

**Daily Crew** là nền tảng mạng xã hội thu nhỏ dành cho các nhóm bạn thân (Close Circles / Crews). Khác với các mạng xã hội truyền thống tràn ngập quảng cáo và áp lực tương tác ảo, Daily Crew tập trung vào tính chân thật (authenticity) và thói quen tích cực mỗi ngày:
- Mỗi ngày, mỗi nhóm (Crew) sẽ có một thử thách chụp ảnh chung (**Daily Challenge / Daily Frame**).
- Thành viên chỉ được xem ảnh của bạn bè trong nhóm sau khi chính mình đã hoàn thành thử thách chụp ảnh của ngày hôm đó (cơ chế *Give-to-Get* tương tự BeReal).
- Chuỗi hoạt động liên tục (**Streaks**) được duy trì để khích lệ sự gắn kết giữa các thành viên.

### Kiến trúc Kỹ thuật (Technology Stack):
- **Frontend (Mobile & Web)**:
  - Framework: **Flutter 3.x**, ngôn ngữ **Dart 3.x**.
  - Quản lý trạng thái: **Riverpod 3.x** (StateNotifier, Provider).
  - Điều hướng: **GoRouter** (Declarative URL-based routing).
  - Networking: **Dio 5.x** kèm interceptor tự động tiêm JWT Token và xử lý refresh session.
  - Xử lý hình ảnh: **Pure Dart `image` package** (nén client-side không phụ thuộc nền tảng) kết hợp **`camera` / `camera_web`**.
  - Thiết kế: Modern Mobile UI Tokens, tối ưu hoá Thumb-zone, Dark Theme hiện đại.
- **Backend (API Server)**:
  - Framework: **NestJS 11**, ngôn ngữ **TypeScript**.
  - Cơ sở dữ liệu: **PostgreSQL** (NeonDB Serverless), quản lý qua **Sequelize ORM & Sequelize-TypeScript**.
  - Quản lý tệp tin: **Local Storage Module** lưu trữ đĩa máy chủ (`uploads/`) kèm bảng quản trị metadata `stored_files` (hỗ trợ tích hợp Cloudflare R2 / AWS S3 khi mở rộng).
  - Bảo mật: JWT (Access Token 15 phút, Refresh Token 30 ngày lưu DB), Argon2/Bcrypt hash password, Idempotency Key chống trùng lặp request mạng yếu.

---

## 2. SƠ ĐỒ USE CASE TỔNG THỂ

Hệ thống phục vụ 2 nhóm Actor chính:
1. **Chủ nhóm / Trưởng nhóm (Crew Owner / Leader)**: Người khởi tạo nhóm, quản lý thành viên, tạo thử thách và quay vòng mã mời.
2. **Thành viên nhóm (Crew Member)**: Người tham gia nhóm qua mã mời, chụp ảnh nén gửi lên server, thả reaction và theo dõi lịch sử Timeline.

```mermaid
flowchart LR
  subgraph Actors ["Tác nhân (Actors)"]
    Owner["Chủ nhóm (Crew Owner)"]
    Member["Thành viên (Crew Member)"]
  end

  subgraph UC_Auth ["Phân hệ Xác thực & Hồ sơ"]
    UC1["Đăng ký / Đăng nhập (JWT & Refresh Token)"]
    UC2["Thiết lập thông tin cá nhân & Avatar"]
    UC3["Theo dõi chuỗi ngày Streak"]
  end

  subgraph UC_Crew ["Phân hệ Quản lý Nhóm (Crew Management)"]
    UC4["Tạo Crew mới & Sinh mã mời (Invite Code)"]
    UC5["Gia nhập Crew bằng Invite Code"]
    UC6["Quay vòng mã mời (Rotate Invite Code)"]
    UC7["Đổi tên nhóm / Mời rời nhóm (Kick Member)"]
    UC8["Giải thể nhóm (Disband Crew)"]
  end

  subgraph UC_Challenge ["Phân hệ Thử thách & Khoảnh khắc"]
    UC9["Tạo thử thách hằng ngày (Daily Prompt)"]
    UC10["Xem kính ngắm camera & chụp ảnh trực tiếp"]
    UC11["Nén ảnh tự động trên thiết bị (Client Compression)"]
    UC12["Gửi ảnh kèm chú thích (Submit Daily Snap)"]
    UC13["Chụp lại/Ghi đè ảnh trong ngày (Retake Snap)"]
    UC14["Thả biểu cảm (Reaction Heart/Fire)"]
    UC15["Xem dòng thời gian lịch sử (Calendar Timeline)"]
  end

  Member --> UC1
  Member --> UC2
  Member --> UC3
  Member --> UC5
  Member --> UC10
  Member --> UC11
  Member --> UC12
  Member --> UC13
  Member --> UC14
  Member --> UC15

  Owner --> UC4
  Owner --> UC6
  Owner --> UC7
  Owner --> UC8
  Owner --> UC9
  Owner --> UC10
  Owner --> UC12
```

---

## 3. KIẾN TRÚC DATABASE & SƠ ĐỒ THỰC THỂ QUAN HỆ (ERD)

Database sử dụng các bảng chuẩn hóa với khóa chính dạng `UUIDv4`, quản lý toàn diện quan hệ giữa Người dùng, Nhóm, Thử thách, Bài đăng, Biểu cảm và Kho lưu trữ Metadata tệp tin:

```mermaid
erDiagram
    users ||--o{ refresh_sessions : "sở hữu phiên"
    users ||--o{ group_memberships : "tham gia nhóm"
    users ||--o{ groups : "làm chủ nhóm"
    users ||--o{ posts : "đăng bài"
    users ||--o{ post_reactions : "thả reaction"
    users ||--o{ stored_files : "tải lên tệp"

    groups ||--o{ group_memberships : "chứa thành viên"
    groups ||--o{ daily_challenges : "có thử thách ngày"
    groups ||--o{ posts : "chứa bài đăng"

    daily_challenges ||--o{ posts : "thuộc về thử thách"

    posts ||--|| post_images : "gắn liền hình ảnh"
    posts ||--o{ post_reactions : "nhận biểu cảm"

    users {
        uuid id PK
        string email UK
        string password_hash
        string display_name
        string avatar_url
        integer streak_count
        date last_post_date
        timestamp created_at
        timestamp updated_at
    }

    refresh_sessions {
        uuid id PK
        uuid user_id FK
        string refresh_token_hash
        string user_agent
        string ip_address
        timestamp expires_at
        timestamp created_at
    }

    groups {
        uuid id PK
        string name
        uuid owner_id FK
        string invite_code UK
        integer max_members "Default 50"
        timestamp created_at
        timestamp updated_at
    }

    group_memberships {
        uuid id PK
        uuid group_id FK
        uuid user_id FK
        string role "OWNER | MEMBER"
        timestamp joined_at
    }

    daily_challenges {
        uuid id PK
        uuid group_id FK
        date challenge_date
        string prompt
        uuid created_by FK
        boolean is_active
        timestamp created_at
    }

    posts {
        uuid id PK
        uuid group_id FK
        uuid author_id FK
        uuid challenge_id FK
        string caption
        integer reaction_count "Default 0"
        timestamp created_at
        timestamp updated_at
    }

    post_images {
        uuid id PK
        uuid post_id FK,UK
        uuid uploader_id FK
        string object_key UK
        string image_url
        string mime_type "Default image/jpeg"
        integer byte_size
        integer width
        integer height
        timestamp created_at
    }

    post_reactions {
        uuid id PK
        uuid post_id FK
        uuid user_id FK
        string emoji "Default heart"
        timestamp created_at
    }

    stored_files {
        uuid id PK
        string original_name
        string file_name UK
        string file_path
        string url
        string mime_type
        integer byte_size
        string checksum "MD5 hash"
        string folder "Default images"
        uuid uploader_id FK
        integer width
        integer height
        timestamp created_at
        timestamp updated_at
    }

    upload_intents {
        uuid id PK
        uuid user_id FK
        uuid group_id FK
        uuid challenge_id FK
        string object_key
        string image_url
        string status "PENDING | CONSUMED | FAILED"
        timestamp expires_at
    }

    idempotency_keys {
        string key PK
        string target
        uuid user_id FK
        jsonb response
        timestamp expires_at
        timestamp created_at
    }
```

---

## 4. ĐẶC TẢ ĐƯỜNG ỐNG XỬ LÝ ẢNH & LƯU TRỮ CỤC BỘ

### 4.1. Cơ chế Nén Ảnh Đa Nền tảng (Client-side Compression)
Để ứng dụng hoạt động trơn tru trên cả Web (Chrome/Safari), Android và iOS mà không bị phụ thuộc vào các thư viện native hay platform channel dễ lỗi, dự án triển khai bộ nén thuần Dart `ImageCompressor` (package `image: ^4.3.0`):
- **Thuật toán xử lý**:
  - Kiểm tra kích thước byte: Nếu ảnh $< 250\text{ KB}$, bỏ qua nén sâu.
  - Tính toán tỷ lệ cạnh: Nếu chiều dài hoặc chiều rộng $> 1280\text{ px}$, tự động resize giữ nguyên tỷ lệ khung hình với thuật toán nội suy `Interpolation.linear`.
  - Mã hoá sang chuẩn nén **JPEG** với `quality = 80`.
- **Kết quả**:
  - Giảm dung lượng file từ $4\text{ MB} - 10\text{ MB}$ xuống chỉ còn **$150\text{ KB} - 300\text{ KB}$** (giảm $95\%$).
  - Tốc độ tải lên nhanh hơn 15 lần, tiết kiệm tối đa băng thông 4G/Wifi cho người dùng di động.

### 4.2. Cơ chế Lưu trữ Local Server & Quản trị Metadata (Storage Engine)
Hệ thống loại bỏ sự phụ thuộc vào các dịch vụ lưu trữ đám mây tốn kém, triển khai module lưu trữ cục bộ:
1. **Lưu file vật lý**:
   - Tệp tin được ghi tuần tự vào thư mục `uploads/crew-<groupId>/` trên máy chủ.
   - Tên tệp được băm duy nhất chống xung đột: `<timestamp>-<crypto_random_hex>.jpg`.
   - Tính mã băm MD5 `checksum` để xác thực tính toàn vẹn của tệp tin.
2. **Đồng bộ Metadata Database**:
   - Bản ghi được tạo trong bảng `stored_files` lưu giữ đầy đủ nguồn gốc, kích thước, định dạng và người tải.
3. **Phục vụ tệp tĩnh (Static Web Serving)**:
   - Server cấu hình route tĩnh `app.use('/uploads', express.static(uploadDir))` cho phép Client truy cập ảnh tức thời qua giao thức HTTP chuẩn.

---

## 5. QUY TẮC NGHIỆP VỤ CỐT LÕI (BUSINESS RULES)

### 5.1. Nhóm Quy tắc Nhóm & Mã mời (Crews & Invitations)
- **BR-CREW-01 (Giới hạn Thành viên)**: Mỗi nhóm bạn có sức chứa tối đa mặc định 50 thành viên nhằm đảm bảo tính riêng tư của vòng tròn bạn bè thân thiết.
- **BR-CREW-02 (Quyền Chủ nhóm)**: Chỉ có Chủ nhóm (`owner_id`) mới có thẩm quyền đổi tên nhóm, xóa thành viên, kích hoạt vòng xoay mã mời mới hoặc giải thể nhóm.
- **BR-CREW-03 (Quay vòng Mã mời - Rotate Code)**: Khi Chủ nhóm chọn Rotate Code, mã mời cũ lập tức hết hiệu lực và mã 8 ký tự ngẫu nhiên mới được phát hành. Người đang dùng mã cũ sẽ không thể gia nhập.

### 5.2. Nhóm Quy tắc Thử thách & Khoảnh khắc Ngày (Challenges & Snaps)
- **BR-SNAP-01 (Thử thách ngày duy nhất)**: Mỗi nhóm chỉ có tối đa một thử thách hoạt động trong cùng một ngày (`challenge_date = TODAY_UTC`).
- **BR-SNAP-02 (Một ảnh mỗi người mỗi ngày)**: Một thành viên chỉ được có 1 ảnh hoàn thành thử thách trong ngày cho một Crew. Nếu đăng lần 2, hệ thống yêu cầu xác nhận `replace: true` để cập nhật ghi đè ảnh cũ (không tạo rác dữ liệu).
- **BR-SNAP-03 (Give-to-Get Visibility)**: Thành viên chưa gửi ảnh thử thách ngày hôm nay sẽ chỉ nhìn thấy các thẻ chờ "Waiting for friend..." mà không xem được ảnh của người khác, kích thích việc hoàn thành thử thách thật.
- **BR-SNAP-04 (Tính chuỗi Streak)**: Đăng ảnh thử thách đúng ngày thành công sẽ tăng `streak_count` của người dùng lên $+1$. Nếu cách quãng $> 1$ ngày, chuỗi Streak tự động trở về $1$.

---

## 6. SƠ ĐỒ TRÌNH TỰ CHI TIẾT (SEQUENCE DIAGRAMS)

### 6.1. Quy trình Đăng bài: Chụp ảnh $\rightarrow$ Nén $\rightarrow$ Lưu Server $\rightarrow$ Đồng bộ DB

```mermaid
sequenceDiagram
    autonumber
    actor User as Người dùng (Client)
    participant Cam as CameraScreen
    participant Comp as ImageCompressor
    participant Prev as PreviewScreen
    participant API as NestJS PostsController
    participant Stor as StorageService
    participant Disk as Local Server (uploads/)
    participant DB as PostgreSQL Database

    User->>Cam: Bấm nút Shutter (Chụp ảnh)
    Cam->>Cam: Lấy luồng byte XFile từ Camera
    Cam->>Comp: compress(rawBytes, maxDim=1280, quality=80)
    Comp-->>Cam: Trả về Uint8List (~200KB)
    Cam->>Prev: Điều hướng sang PreviewScreen (truyền bytes đã nén)
    User->>Prev: Nhập caption & bấm "Share with Circle"
    Prev->>API: POST /api/v1/groups/:groupId/posts (Multipart form-data)
    
    API->>API: AuthGuard kiểm tra JWT & checkMembership(groupId, userId)
    API->>API: Kiểm tra challengeId còn mở trong ngày không
    API->>Stor: saveFile(file, uploaderId, subfolder='crew-id')
    Stor->>Disk: Ghi file vật lý: uploads/crew-xxx/timestamp-hex.jpg
    Disk-->>Stor: File saved on disk
    Stor->>DB: INSERT INTO stored_files (original_name, file_name, file_path, url, checksum, ...)
    Stor-->>API: Trả về StoredFile (url: /uploads/crew-xxx/...)
    
    API->>DB: INSERT INTO posts (group_id, author_id, challenge_id, caption)
    API->>DB: INSERT INTO post_images (post_id, uploader_id, image_url, byte_size, ...)
    API->>DB: Cập nhật last_post_date & tăng streak_count trong bảng users
    API-->>Prev: Phản hồi 201 Created (PostModel JSON)
    Prev-->>User: Hiển thị SnackBar thành công & cập nhật Timeline
```

### 6.2. Quy trình Gia nhập Crew bằng Invite Code

```mermaid
sequenceDiagram
    autonumber
    actor User as Thành viên mới
    participant App as Flutter Mobile
    participant API as GroupsController & Service
    participant DB as Database

    User->>App: Nhập mã 8 ký tự (Invite Code)
    App->>API: POST /api/v1/groups/join (code: "ABC12XYZ")
    API->>DB: SELECT * FROM groups WHERE invite_code = code
    alt Mã không tồn tại
        DB-->>API: null
        API-->>App: 404 Not Found ("Mã mời không tồn tại")
    else Mã hợp lệ
        API->>DB: Kiểm tra số lượng thành viên hiện tại vs max_members (50)
        alt Nhóm đã đầy
            API-->>App: 400 Bad Request ("Nhóm đã đạt giới hạn thành viên")
        else Còn chỗ
            API->>DB: Kiểm tra xem User đã ở trong nhóm chưa
            API->>DB: INSERT INTO group_memberships (group_id, user_id, role='MEMBER')
            API-->>App: 200 OK (Thông tin Crew vừa tham gia)
            App->>User: Chuyển thẳng vào giao diện Crew Detail
        end
    end
```

---

## 7. SƠ ĐỒ TRẠNG THÁI & LUỒNG HOẠT ĐỘNG

### 7.1. Vòng đời Thử thách Hằng ngày (Daily Challenge Lifecycle)

```mermaid
stateDiagram-v2
    [*] --> NOT_CREATED: Bắt đầu ngày mới (00:00 UTC)
    
    NOT_CREATED --> ACTIVE: Chủ nhóm tạo đề bài (Create Challenge Prompt)
    
    state ACTIVE {
        [*] --> WAITING_MEMBERS: Thành viên chưa đăng ảnh
        WAITING_MEMBERS --> SUBMITTED: Thành viên chụp ảnh & gửi bài
        SUBMITTED --> REPLACED: Thành viên chụp lại ảnh trong ngày (Retake)
        REPLACED --> SUBMITTED
    }
    
    ACTIVE --> CLOSED: Hết ngày (Qua ngày kế tiếp)
    CLOSED --> [*]: Chuyển vào lịch sử Calendar Timeline
```

---

## 8. ĐẶC TẢ CÁC MODULE CHỨC NĂNG CỐT LÕI

| Phân hệ / Module | Mã Endpoint / Màn hình | Chức năng chi tiết | Bảo mật & Phân quyền |
|---|---|---|---|
| **Auth Module** | `POST /auth/register`<br>`POST /auth/login`<br>`POST /auth/refresh` | Đăng ký tài khoản, mã hóa Argon2, cấp phát cặp Access Token (15p) & Refresh Token (30 ngày). | Public (Rate limit 10 req/phút). |
| **Groups Module** | `POST /groups`<br>`POST /groups/join`<br>`PATCH /groups/:id`<br>`DELETE /groups/:id/members/:uid` | Khởi tạo nhóm, gia nhập bằng mã mời, đổi tên, quay vòng mã code, khai trừ thành viên, giải thể nhóm. | `AuthGuard`, Kiểm tra vai trò `OWNER` với các tác vụ quản trị. |
| **Challenges Module** | `GET /groups/:id/challenges/today`<br>`POST /groups/:id/challenges` | Lấy thử thách hoạt động trong ngày của nhóm hoặc tạo đề bài mới cho cả nhóm thực hiện. | `AuthGuard`, Thành viên nhóm. |
| **Storage Module** | `POST /storage/upload`<br>`GET /storage/files/:id`<br>`GET /storage/files/:id/download`<br>`DELETE /storage/files/:id` | Tiếp nhận file ảnh, nén lưu trữ thư mục cục bộ `uploads/`, băm MD5 và lưu metadata trong bảng `stored_files`. | `AuthGuard`, Người tải lên sở hữu file. |
| **Posts Module** | `POST /groups/:id/posts`<br>`GET /groups/:id/timeline`<br>`PUT /groups/:id/posts/:id/reaction` | Nhận ảnh nén gửi lên từ client, gắn vào bài đăng, tính toán streak, xem bảng tin và tương tác thả tim. | `AuthGuard`, Thành viên nhóm. |
| **Flutter UI (FE)** | `HomeScreen`<br>`CrewDetailScreen`<br>`CameraScreen`<br>`PreviewScreen` | Giao diện chuẩn Modern Mobile UI: Kính ngắm camera thời gian thực, bảng tin Daily Frame tỉ lệ 0.76, Floating Tab Bar. | Client-side validation, Secure Storage. |

---

> **Tài liệu được phát hành và duy trì bởi Đội ngũ Kỹ thuật Dự án Daily Crew.**  
> Mọi thay đổi về kiến trúc dữ liệu và API phải được cập nhật đồng bộ vào tài liệu này.
