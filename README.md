# TodoLock — App To-Do List + Lock Screen Widget cho iOS (Build từ Windows)

App iOS thuần SwiftUI + WidgetKit, hỗ trợ **tick hoàn thành task trực tiếp ngay trên màn hình khóa**, build tự động bằng **GitHub Actions (macOS miễn phí)** và cài lên iPhone bằng **SideStore**.

---

## Bước 1: Build ra file `.ipa` bằng GitHub Actions (không cần Mac)

1. Tạo một repository mới trên GitHub (public hoặc private đều được).
2. Push toàn bộ thư mục này lên nhánh `main`:
   ```powershell
   git init
   git add .
   git commit -m "Initial TodoLock iOS app"
   git branch -M main
   git remote add origin https://github.com/<TEN_GITHUB_CUA_BAN>/TodoLock.git
   git push -u origin main
   ```
3. Mở repo trên GitHub -> vào tab **Actions** -> chờ workflow **Build Unsigned iOS IPA** chạy xong (khoảng 3–5 phút).
4. Bấm vào lần chạy thành công -> kéo xuống mục **Artifacts** -> tải **`TodoLock-IPA`** (giải nén ra được file `TodoLock.ipa`).

---

## Bước 2: Cài SideStore lên iPhone từ Windows (chỉ cần cắm cáp 1 lần duy nhất)

Làm theo trang chủ chính thức của SideStore tại `https://sidestore.io`:

1. **Trên Windows:**
   - Cài **iTunes** và **iCloud** bản cài đặt trực tiếp từ Apple (không phải bản Microsoft Store).
   - Tải **AltServer** cho Windows (dùng để đẩy SideStore vào iPhone lần đầu).
   - Tải file `SideStore.ipa` từ trang chủ SideStore.
   - Tải **JitterbugPair** (Windows) để tạo file pairing cho iPhone.
2. **Trên iPhone:**
   - Bật **Developer Mode** (Cài đặt -> Quyền riêng tư & Bảo mật -> Chế độ nhà phát triển).
   - Cắm cáp USB vào Windows -> chạy AltServer (nhấn giữ phím `Shift` + click icon AltServer ở khay hệ thống -> *Sideload .ipa...* -> chọn `SideStore.ipa` -> đăng nhập Apple ID).
   - Vào *Cài đặt -> Cài đặt chung -> Quản lý VPN & Thiết bị* -> bấm **Tin cậy (Trust)** Apple ID của bạn.
   - Chạy **JitterbugPair** trên Windows để sinh file `.mobiledevicepairing`, gửi file đó sang iPhone (qua iCloud/Telegram/Email) rồi chọn nó khi mở SideStore lần đầu.
   - Cài **WireGuard** hoặc **StosVPN** (theo hướng dẫn mới nhất trên sidestore.io) để SideStore tự gia hạn qua Wi-Fi mà không cần máy tính nữa.

---

## Bước 3: Cài `TodoLock.ipa` & Thêm Widget ra Màn hình khóa

1. Mở GitHub bằng Safari trên iPhone -> tải `TodoLock-IPA` -> giải nén trong app **Tệp (Files)** để lấy `TodoLock.ipa`.
2. Mở **SideStore** -> bấm dấu **`+`** -> chọn `TodoLock.ipa` -> đợi SideStore ký và cài xong.
3. Mở app **TodoLock**, thêm vài task và bấm icon ghim (📌).
4. Khóa màn hình iPhone -> nhấn giữ màn hình khóa -> **Tùy chỉnh (Customize)** -> chọn khung Widget dưới đồng hồ -> tìm **TodoLock** và thêm vào!
5. Giờ bạn có thể nhìn thấy 3 việc ưu tiên nhất và **bấm trực tiếp vào từng dòng để tick hoàn thành ngay trên màn hình khóa**.
