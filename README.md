# IClipVault

Ứng dụng quản lý lịch sử Clipboard cá nhân cho iOS (**SwiftUI + Keyboard Extension + App Intents**), hoạt động 100% cục bộ trên máy, hỗ trợ song ngữ **Tiếng Việt / English**.

## Tính năng v1
- **Lưu clipboard 3 cách:** tự bắt khi mở app, bấm `+ Lưu` ngay trên `IClipVault Keyboard`, hoặc chạy Shortcut (`SaveClipboardIntent` gắn vào Back Tap / Control Center / AssistiveTouch).
- **Chống trùng thông minh:** nếu nội dung đã tồn tại sẽ đẩy lên đầu và cập nhật thời gian.
- **Phân loại & cảnh báo nhạy cảm:** tự nhận diện Liên kết, SĐT, Văn bản và gắn nhãn cảnh báo nhỏ cho mã OTP / số thẻ (kiểm tra Luhn).
- **Ghim (Pin) & quản lý:** tìm kiếm, lọc (*Tất cả / Đã ghim / Liên kết*), sửa, thêm thủ công, giới hạn số mục chưa ghim (mặc định 100) & tự dọn sau 30 ngày (mục đã ghim luôn giữ vĩnh viễn).
- **Sao lưu cục bộ:** xuất / nhập file `.json`.
- **Bàn phím dán nhanh (`IClipVault Keyboard`):** tab *Gần đây / Đã ghim*, chạm 1 phát chèn thẳng văn bản, nút Quả cầu / Dấu cách / Xóa lùi (nhấn giữ) / Xuống dòng.
- **Chẩn đoán App Group tự động:** đọc động Group ID từ `embedded.mobileprovision` và `CFBundleIdentifier` (hỗ trợ trường hợp Sideloadly tự đổi Group ID khi ký bằng Apple ID miễn phí).

## Build `.ipa` không cần Mac
1. Đẩy code lên nhánh `main` (hoặc chạy thủ công tab **Actions → Build Unsigned IPA → Run workflow**).
2. Tải artifact **`IClipVault-unsigned-ipa`** (`IClipVault-unsigned.ipa`).
3. Mở **Sideloadly** trên Windows, kéo file `.ipa` vào, ký và cài qua USB vào iPhone.

## Thiết lập lần đầu trên iPhone
1. **Tin cậy chứng chỉ:** *Cài đặt → Cài đặt chung → Quản lý VPN & Thiết bị → Tin cậy*.
2. **Bật bàn phím & Full Access:** *Cài đặt → Cài đặt chung → Bàn phím → Bàn phím → Thêm bàn phím mới → IClipVault → bật "Cho phép quyền truy cập đầy đủ"*.
3. **Cho phép dán:** *Cài đặt → Ứng dụng → IClipVault → Dán từ ứng dụng khác → Cho phép*.
4. *(Tùy chọn)* **Back Tap Shortcut:** tạo phím tắt với tác vụ *Lưu Clipboard vào IClipVault* rồi gán vào *Cài đặt → Trợ năng → Cảm ứng → Chạm vào mặt sau*.
