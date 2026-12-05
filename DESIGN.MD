# DESIGN CONTEXT v2: Dark Neon UI + Motion System (Flutter)

## 1. Vai trò và mục tiêu
Bạn là Flutter developer kiêm UI/motion engineer. Hãy xây dựng ứng dụng mobile
Flutter chụp ảnh theo thử thách hằng ngày (ý tưởng gần với Locket và Setlog):
người dùng nhận đề bài, chụp ảnh, ảnh hiện ra, hoàn thành thử thách, giữ streak,
xem ảnh của bạn bè.

Phong cách: "Dark Cyberpunk Neon". Nền đen thuần, thành phần chính có VIỀN NEON
PHÁT SÁNG với màu chạy vòng quanh. Nguyên tắc cốt lõi:
- Nền thì tối và tĩnh; chỉ viền và các khoảnh khắc quan trọng mới sáng và động.
- Mỗi màn hình chỉ có MỘT điểm nhấn chuyển động chính.
- Animation phục vụ cảm xúc ở 3 khoảnh khắc: chụp ảnh, ảnh hiện ra, hoàn thành thử thách.

## 2. Thư viện (đã cài sẵn, CHỈ được dùng các thư viện này)
| Thư viện | Vai trò duy nhất |
|---|---|
| flutter_animate | Mọi animation nhỏ bằng code: fade, slide, scale, blur, saturate, shake, flip, shimmer |
| animations | Chuyển trang: OpenContainer, SharedAxis, FadeThrough |
| rive | Animation tương tác bằng state machine (mascot, ngọn lửa streak) |
| lottie | Animation phát một lần có sẵn (tick, loading, hiệu ứng phụ) |
| confetti | Pháo giấy khi hoàn thành thử thách |

Có sẵn trong Flutter: Hero, ImageFiltered, ColorFiltered, HapticFeedback,
CustomPainter, FragmentProgram.

QUY TẮC: KHÔNG tự thêm thư viện animation hay UI khác. Nếu cần thêm,
hãy dừng lại và hỏi tôi trước.

## 3. Design tokens (lib/core/theme/neon_tokens.dart)

### Màu
| Token | Hex | Dùng cho |
|---|---|---|
| background | #000000 | Nền màn hình (đen thuần, KHÔNG dùng xám) |
| surface | #0A0A0F | Nền card, input, bottom sheet |
| neonPink | #FF00E5 | Neon 1 |
| neonPurple | #7B2FFF | Neon 2 |
| neonCyan | #00F0FF | Neon 3 |
| neonGreen | #39FF14 | Thành công, hoàn thành |
| textPrimary | #FFFFFF | Chữ chính |
| textSecondary | #A0A0B0 | Chữ phụ |
| borderIdle | #2A2A35 | Viền khi không active |
| error | #FF3366 | Lỗi |

Dải gradient viền (khép kín): `[neonPink, neonPurple, neonCyan, neonPink]`

### Kích thước
| Token | Giá trị |
|---|---|
| borderWidth | 2.0 |
| radiusCard | 20 |
| radiusButton | 16 |
| glowBlur | 16 |
| glowOpacity | 0.5 |
| spacing | 4 / 8 / 12 / 16 / 24 / 32 |

### Typography
Font Inter hoặc Poppins (google_fonts). Tiêu đề w700, nội dung w400, số liệu w600.

## 4. Motion tokens (lib/core/theme/motion_tokens.dart)

Tạo file riêng, mọi animation PHẢI lấy duration và curve từ đây, không hard-code.

| Token | Giá trị | Dùng cho |
|---|---|---|
| fast | 150ms | Phản hồi chạm: nhấn nút, chọn tab |
| normal | 300ms | Fade/slide thành phần UI |
| page | 450ms | Chuyển trang, mở container |
| moment | 1400ms | Khoảnh khắc "wow": ảnh hiện ra |
| stagger | 60ms | Độ lệch giữa các item trong lưới/danh sách |
| neonCard | 4s/vòng | Viền neon của card |
| neonCta | 2s/vòng | Viền neon của button chính |
| neonSheet | 6s/vòng | Viền neon của dialog/bottom sheet |

| Curve | Giá trị | Dùng cho |
|---|---|---|
| standard | Curves.easeOutCubic | Mặc định cho phần lớn animation |
| emphasized | Curves.easeInOutCubic | Chuyển trang |
| bounce | Curves.elasticOut | Chỉ dùng cho khoảnh khắc hoàn thành, dùng tiết kiệm |
| linear | Curves.linear | Chỉ cho viền neon xoay và loading |

## 5. Component lõi: NeonBorder (lib/core/widgets/neon_border.dart)

Tạo MỘT widget tái sử dụng duy nhất, mọi màn hình đều dùng.

### API
```dart
NeonBorder({
  required Widget child,
  List<Color> colors = NeonTokens.gradient,
  double borderWidth = 2.0,
  double radius = 20,
  Duration duration = const Duration(seconds: 4),
  double glowBlur = 16,
  double glowOpacity = 0.5,
  bool animate = true,
  Color? fillColor,        // mặc định NeonTokens.surface
  EdgeInsets padding = EdgeInsets.zero,
})
```

### Triển khai (bắt buộc)
1. StatefulWidget + SingleTickerProviderStateMixin +
   AnimationController(duration: duration)..repeat() (linear, vô hạn).
2. Vẽ bằng CustomPainter, dùng `repaint: controller` để chỉ repaint painter.
3. Viền: SweepGradient với `transform: GradientRotation(controller.value * 2 * pi)`,
   shader từ `gradient.createShader(rect)`, vẽ RRect stroke, strokeWidth = borderWidth.
4. Glow: vẽ thêm một lớp RRect stroke cùng shader, MaskFilter.blur(BlurStyle.normal, glowBlur),
   alpha = glowOpacity, vẽ TRƯỚC lớp viền chính.
5. Nền bên trong: RRect fill bằng fillColor (màu đặc, KHÔNG gradient);
   child được clip theo `radius - borderWidth`.
6. Bọc painter bằng RepaintBoundary.
7. Nếu `MediaQuery.of(context).disableAnimations == true` thì dừng controller
   và hiển thị viền tĩnh.
8. dispose() controller đúng cách.

## 6. Quy tắc dùng từng thư viện animation

### flutter_animate (thư viện chính)
- Dùng cho mọi hiệu ứng nhỏ. Ưu tiên chuỗi `.animate().fadeIn().slideY()...`.
- Duration và curve lấy từ MotionTokens.
- Danh sách/lưới: stagger bằng `delay: (MotionTokens.stagger * index)`,
  CHỈ animate lần xuất hiện đầu tiên, không animate lại khi cuộn.
- Điều khiển theo state bằng tham số `target`
  (ví dụ `.animate(target: pressed ? 1 : 0)`).

### animations (chuyển trang)
- Thumbnail ảnh thì chi tiết: OpenContainer (hoặc Hero nếu đơn giản hơn).
- Chuyển giữa các tab chính: FadeThrough.
- Chuyển giữa các bước trong một luồng (ví dụ chụp thì xem lại thì đăng): SharedAxis.
- transitionDuration = MotionTokens.page.

### rive
- CHỈ dùng cho 2 thứ: (1) ngọn lửa streak, (2) mascot/phản ứng ở màn hoàn thành.
- Điều khiển bằng state machine input (ví dụ input số `level` cho streak).
- Đặt file trong `assets/rive/`. Khai báo trong pubspec.yaml.
- Dùng đúng API của phiên bản rive đang cài trong pubspec.lock.
  KHÔNG đoán API từ trí nhớ, hãy đọc tài liệu/gốc code của package đã cài.
- Nếu chưa có file .riv, tạo widget wrapper với placeholder đơn giản
  và để TODO rõ ràng; KHÔNG bịa file asset.

### lottie
- CHỈ cho animation phát một lần hoặc loading: tick thành công, loading.
- Đặt file trong `assets/lottie/`. Có `errorBuilder` và fallback khi lỗi tải file.
- Không dùng Lottie cho thứ cần phản ứng theo input người dùng (dùng Rive).

### confetti
- CHỈ dùng khi hoàn thành thử thách hoặc đạt mốc streak mới.
- Dùng màu trong dải neon (pink, purple, cyan, green).
- Một ConfettiController cho mỗi màn, nhớ dispose().

### HapticFeedback
- Nhấn nút chụp: mediumImpact. Hoàn thành thử thách: heavyImpact.
- Chọn tab, bấm nút thường: selectionClick hoặc lightImpact.
- Mỗi hành động tối đa 1 lần rung.

## 7. Bản đồ chuyển động theo khoảnh khắc

| Khoảnh khắc | Hiệu ứng | Công cụ |
|---|---|---|
| Nút chụp | Viền neon chạy; nhấn thì co về 0.9 rồi bật lại; rung | NeonBorder + flutter_animate (scaleXY) + HapticFeedback |
| Đếm ngược thử thách | Vòng neon cạn dần theo thời gian còn lại | CustomPainter, đổi sweepAngle |
| Ảnh vừa chụp hiện ra | "Rửa ảnh Polaroid": mờ + đen trắng chuyển thành nét + màu | flutter_animate (blur + saturate + fadeIn), 1400ms |
| Lật thẻ đề bài | Thẻ lật 3D để lộ thử thách | flutter_animate (flip) |
| Mở ảnh xem chi tiết | Thumbnail giãn nở thành màn chi tiết | animations (OpenContainer) |
| Hoàn thành thử thách | Tick neon xanh + pháo giấy + rung mạnh | lottie hoặc CustomPainter + confetti + HapticFeedback |
| Streak | Ngọn lửa lớn dần theo số ngày liên tiếp | rive (state machine) |
| Lưới/feed ảnh | Ô hiện lần lượt, lệch nhịp | flutter_animate (stagger) |
| Đang tải | Khung xương neon nhẹ | shimmer thủ công bằng flutter_animate |

### Mẫu code chuẩn (bám theo cấu trúc này)
```dart
// Ảnh vừa chụp hiện ra
Image.file(photoFile)
  .animate()
  .blur(begin: const Offset(14, 14), end: Offset.zero,
        duration: MotionTokens.moment, curve: MotionTokens.standard)
  .saturate(begin: 0, end: 1, duration: MotionTokens.moment)
  .fadeIn(duration: MotionTokens.normal);

// Item trong lưới
PhotoTile(photos[i])
  .animate(delay: MotionTokens.stagger * i)
  .fadeIn(duration: MotionTokens.normal)
  .slideY(begin: 0.15, end: 0, curve: MotionTokens.standard);

// Thumbnail mở rộng
OpenContainer(
  transitionDuration: MotionTokens.page,
  closedColor: Colors.transparent,
  closedElevation: 0,
  closedBuilder: (context, open) =>
      GestureDetector(onTap: open, child: PhotoTile(photo)),
  openBuilder: (context, close) => PhotoDetailScreen(photo),
)
```

## 8. Quy tắc áp dụng UI

| Thành phần | Quy tắc |
|---|---|
| Màn hình | Scaffold(backgroundColor: #000000), dùng SafeArea |
| Card | NeonBorder, 4s/vòng, radius 20 |
| Button chính (CTA) | NeonBorder 2s/vòng, glowOpacity 0.7, chữ trắng đậm |
| Button phụ | Viền tĩnh borderIdle, không glow, không animate |
| TextField | Thường: viền borderIdle. Focus: NeonBorder chạy màu |
| Bottom nav | Nền #000000; tab chọn có glow neon cyan; tab khác màu xám |
| AppBar | Nền đen, chỉ một đường kẻ mảnh borderIdle bên dưới |
| Dialog/Bottom sheet | Nền surface, NeonBorder 6s/vòng |

## 9. Hiệu năng và accessibility
- Mỗi màn hình tối đa 3-4 thành phần animate liên tục (như NeonBorder).
- Item trong ListView/GridView dài: NeonBorder dùng `animate: false`,
  chỉ animate item đang được chọn.
- Có thể dùng chung một AnimationController cho nhiều viền cùng nhịp.
- Bọc widget animate liên tục bằng RepaintBoundary.
- Chỉ animate transform/opacity/paint, không animate thứ làm layout thay đổi mỗi frame.
- Khi `MediaQuery.disableAnimations == true`: tắt viền chạy, bỏ confetti,
  rút ngắn hoặc bỏ hiệu ứng "rửa ảnh"; vẫn hiển thị đầy đủ nội dung.
- Mục tiêu: ~60fps trên máy tầm trung, kiểm tra bằng `flutter run --profile`.

## 10. ĐIỀU CẤM
- KHÔNG tô gradient vào nền card/button; gradient CHỈ dành cho viền.
- KHÔNG dùng nền xám; nền màn hình phải là #000000.
- KHÔNG dùng BoxShadow đen; chỉ dùng glow có màu.
- KHÔNG dùng màu nhạt/pastel; màu neon phải rực.
- KHÔNG giả viền gradient bằng Container + Border.all; phải dùng CustomPainter.
- KHÔNG hard-code màu, kích thước, duration, curve; luôn dùng NeonTokens và MotionTokens.
- KHÔNG thêm thư viện ngoài danh sách ở mục 2 mà chưa hỏi tôi.
- KHÔNG animate mọi thành phần cùng lúc; mỗi màn chỉ một điểm nhấn chính.
- KHÔNG dùng curve elasticOut ngoài khoảnh khắc hoàn thành thử thách.
- KHÔNG bịa file asset (.riv/.json); thiếu asset thì dùng placeholder và ghi TODO.

## 11. Cấu trúc thư mục
```
assets/
├── rive/        # .riv (streak, mascot)
└── lottie/      # .json (tick, loading)
lib/
├── core/
│   ├── theme/
│   │   ├── neon_tokens.dart
│   │   ├── motion_tokens.dart
│   │   └── app_theme.dart
│   └── widgets/
│       ├── neon_border.dart
│       ├── neon_button.dart
│       ├── neon_card.dart
│       ├── neon_text_field.dart
│       ├── develop_photo.dart       # hiệu ứng "rửa ảnh"
│       ├── streak_flame.dart        # wrapper rive
│       └── complete_celebration.dart # tick + confetti + haptic
└── features/
    └── ...   # chỉ dùng widget ở core/widgets, không tự viết animation riêng
```

## 12. Quy trình (làm lần lượt, DỪNG chờ tôi xác nhận sau mỗi bước)
1. Tạo neon_tokens.dart, motion_tokens.dart, app_theme.dart.
2. Tạo NeonBorder + NeonShowcaseScreen (card, button, input, bottom nav).
3. Tạo develop_photo.dart (hiệu ứng rửa ảnh) và nút chụp có nhấn + rung.
4. Thêm chuyển trang bằng `animations` (OpenContainer, FadeThrough).
5. Tạo complete_celebration.dart và streak_flame.dart.
6. Sau khi tôi duyệt cả 5 bước, mới áp dụng vào các màn hình thật.

## 13. Tiêu chí hoàn thành
- Viền neon chạy mượt, không lộ đường nối, glow đều quanh viền.
- Nền bên trong card luôn là màu đặc tối.
- Mọi duration/curve/màu đều đến từ tokens.
- Không có thư viện ngoài danh sách; `flutter analyze` không lỗi.
- Hiệu ứng ảnh hiện ra và hoàn thành thử thách chạy mượt trên máy thật.
- Hoạt động đúng khi bật "giảm chuyển động" của hệ thống.