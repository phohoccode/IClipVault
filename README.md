# IClipVault

Ứng dụng quản lý lịch sử Clipboard cá nhân cho iOS (**SwiftUI + Keyboard Extension + App Intents**), hỗ trợ **Liquid Glass (iOS 26/27)**, **Shared Keychain cho Apple ID miễn phí**, hoạt động 100% cục bộ và song ngữ **Tiếng Việt / English**.

## Tính năng v2.0
- **Giao diện Liquid Glass (Xcode 26 / iOS 26 SDK):** TabBar kính nổi, toolbar, chip lọc & bàn phím đồng bộ chuẩn iOS 26/27.
- **`PasteButton` chính chủ Apple (0 popup):** chạm 1 phát trên bàn phím hoặc app chính để lưu clipboard mà không hiện hộp thoại hỏi quyền dán.
- **Tên gợi nhớ (Tiêu đề / Alias):** đặt tên ngắn (*STK VCB*, *Địa chỉ nhà*...) hiện nổi bật trên cả app chính lẫn bàn phím.
- **Phân loại Nhóm / Tag:** sẵn 4 tag gợi ý (*STK*, *Địa chỉ*, *Công việc*, *Cá nhân*) + tự tạo/xóa tag, lọc nhanh cả trong app và bàn phím.
- **Tự xóa nhanh mã OTP:** tự dọn OTP chưa ghim sau 10 phút (tùy chỉnh *Tắt / 5p / 10p / 30p / 60p*), mục đã ghim luôn được bảo vệ.
- **Ghim & Xóa 1 chạm trên Bàn phím:** chạm thẻ để dán ngay, kèm 2 nút icon gọn để Ghim/Xóa ngay tại bàn phím.
- **Khóa Face ID tùy chọn:** khóa app chính bằng Face ID / mật mã máy, bàn phím vẫn dán nhanh bình thường.
- **Chia sẻ kho tự động trên Apple ID miễn phí:** ưu tiên App Group nếu có, tự động chuyển sang **Shared Keychain** (`<TEAMID>.*`) nén LZFSE cục bộ khi sideload bằng Apple ID free.
- **Sao lưu cục bộ:** xuất / nhập file `.json`.

## Build `.ipa` không cần Mac
1. Push lên nhánh `main` (hoặc chạy **Actions → Build Unsigned IPA → Run workflow** trên runner `macos-26`).
2. Tải artifact **`IClipVault-unsigned-ipa`** (`IClipVault-unsigned.ipa`).
3. Kéo vào **Sideloadly** trên Windows, ký và cài qua USB vào iPhone (giữ nguyên *Use automatic bundle ID* để bảo toàn dữ liệu khi cập nhật/gia hạn).
