# Thực hành 6

Mở thư mục thuchanh6 trong Android Studio. Chạy lib/main.dart với cấu hình Firebase thật khi đã có android/app/google-services.json và bật Email/Password cùng Realtime Database. Áp dụng database.rules.json trước khi sử dụng. Tài khoản mới có vai trò User. Chủ dự án cấp Admin đầu tiên bằng cách sửa role của UID tương ứng trong Firebase Console.

## Thử trên máy ảo Android

Chạy .\start.ps1 trong PowerShell ở thư mục dự án nếu Emulator chưa chạy. Giữ cửa sổ này mở. Dùng Ctrl+C để lưu dữ liệu khi dừng.

Chạy flutter run --dart-define=LOCAL_FIREBASE=true trên máy ảo Android. Để kiểm thử, tạo tài khoản trên Emulator, đặt role thành Admin trong dữ liệu cục bộ và truyền TEST_ADMIN_EMAIL cùng TEST_ADMIN_PASSWORD bằng --dart-define khi chạy flutter test integration_test/firebase_test.dart --dart-define=LOCAL_FIREBASE=true. Liên kết đặt lại mật khẩu xuất hiện ở terminal Emulator.

## Vấn đáp

- DatabaseReference trỏ đến một vị trí trong cây dữ liệu, ví dụ /users/{uid}.
- DataSnapshot chứa giá trị tại thời điểm nhận sự kiện. Khóa của hồ sơ là UID do Firebase Auth cấp.
- Stream phát dữ liệu mới khi có thay đổi. StreamBuilder cập nhật giao diện từ dữ liệu mới nhất.
- authStateChanges theo dõi phiên đăng nhập. Luồng hồ sơ theo dõi vai trò và trạng thái khóa. Quy tắc Database kiểm tra quyền ghi độc lập với giao diện.
- Khóa ngăn sử dụng các chức năng hồ sơ. Tài khoản Firebase Authentication vẫn tồn tại.
