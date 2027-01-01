<div align="center">
  <img src="IClipVault/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png" alt="Biểu tượng ứng dụng IClipVault" width="96" height="96" />
  <h1>IClipVault</h1>
  <p><strong>Trình quản lý lịch sử Clipboard đa mục cục bộ và bàn phím dán nhanh cho iOS.</strong></p>
  <p>
    Lưu, phân loại, tìm kiếm, ghim và dán nhiều mục clipboard trên mọi ứng dụng bằng SwiftUI, Keyboard Extension và Apple Shortcuts — lưu trữ hoàn toàn cục bộ trên thiết bị.
  </p>

  <p>
    <a href="https://github.com/phohoccode/IClipVault/releases/latest">
      <img src="https://img.shields.io/github/v/release/phohoccode/IClipVault?color=007AFF" alt="Phiên bản mới nhất" />
    </a>
    <a href="https://github.com/phohoccode/IClipVault/actions/workflows/build-ipa.yml">
      <img src="https://github.com/phohoccode/IClipVault/actions/workflows/build-ipa.yml/badge.svg" alt="Build Unsigned IPA" />
    </a>
    <img src="https://img.shields.io/badge/platform-iOS%2017.0%2B-007AFF" alt="Nền tảng: iOS 17.0+" />
    <img src="https://img.shields.io/badge/Swift-5%20%2F%20SwiftUI-F05138" alt="Swift 5 / SwiftUI" />
    <img src="https://img.shields.io/badge/license-Unspecified-lightgrey" alt="Giấy phép: Chưa xác định" />
  </p>

  <p>
    <a href="README.md">English</a> | <strong>Tiếng Việt</strong>
  </p>

  <p>
    <a href="https://github.com/phohoccode/IClipVault/releases/latest">Tải file IPA</a> ·
    <a href="#ảnh-giao-diện">Ảnh giao diện</a> ·
    <a href="#tính-năng-chính">Tính năng</a> ·
    <a href="#cài-đặt">Cài đặt</a> ·
    <a href="#tổng-quan-kiến-trúc">Kiến trúc</a> ·
    <a href="docs/INSTALLATION.md">Hướng dẫn cài đặt</a> ·
    <a href="docs/TROUBLESHOOTING.md">Khắc phục sự cố</a>
  </p>
</div>

---

## Tổng quan

Mặc định iOS chỉ giữ **1 mục gần nhất** trong bảng nhớ tạm (clipboard). **IClipVault** bổ sung kho lịch sử clipboard đa mục hoạt động 100% cục bộ trên máy, viết hoàn toàn bằng các framework hệ thống của Apple (`SwiftUI`, `UIKit`, `AppIntents`, `Security`, `LocalAuthentication`) và không dùng thư viện runtime bên thứ ba.

Dự án hướng đến người dùng iOS cá nhân (kể cả người dùng Windows không có máy Mac) muốn dán nhanh nhiều mục ở bất kỳ ứng dụng nào mà vẫn giữ dữ liệu hoàn toàn trên thiết bị.

## Ảnh giao diện

Chụp trực tiếp trên iPhone thật chạy **IClipVault v2.1.5 (Build 9)**:

| Kho lưu | Bàn phím nhanh | Danh mục | Cài đặt | Bảo mật & Phím tắt |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01-vault.png" alt="Màn hình Kho lưu IClipVault hiển thị mục đã ghim, thanh tìm kiếm và bộ lọc" width="180" /> | <img src="docs/screenshots/02-keyboard.png" alt="Bàn phím IClipVault với thanh công cụ gọn, danh sách chèn 1 chạm và hàng phím chuẩn iOS" width="180" /> | <img src="docs/screenshots/03-categories.png" alt="Tab Danh mục với biểu tượng màu và số lượng mục" width="180" /> | <img src="docs/screenshots/04-settings.png" alt="Màn hình Cài đặt hiển thị Shared Keychain, Quyền truy cập đầy đủ và tự lưu clipboard" width="180" /> | <img src="docs/screenshots/05-security-shortcuts.png" alt="Màn hình Bảo mật Face ID, Phím tắt và thông tin quyền riêng tư 100% cục bộ" width="180" /> |

## Tính năng chính

Toàn bộ tính năng bên dưới đã sẵn sàng trong bản phát hành ổn định mới nhất ([`v2.1.5`](https://github.com/phohoccode/IClipVault/releases/latest), build `9` trong [`project.yml`](project.yml)).

### Ứng dụng chính (`IClipVault`)
- **Điều hướng 3 tab chuẩn iOS:** gồm **Kho lưu**, **Danh mục** và **Cài đặt**, hỗ trợ giao diện *Hệ thống / Sáng / Tối*.
- **Phân nhóm theo thời gian:** tự động gom mục chưa ghim theo *Hôm nay*, *Hôm qua*, *7 ngày qua* và *Trước đó*; các mục đã ghim luôn nằm ở đầu danh sách.
- **Chống trùng & phân loại tự động:** nội dung trùng được đẩy lên đầu thay vì nhân bản; tự nhận diện *Văn bản*, *Liên kết*, *SĐT* và gắn cảnh báo nhẹ cho **mã OTP** hoặc **số thẻ hợp lệ theo thuật toán Luhn**.
- **Tên gợi nhớ & Danh mục:** đặt tiêu đề ngắn (ví dụ: STK ngân hàng, địa chỉ nhà) và quản lý danh mục với biểu tượng SF Symbols, màu nhận diện, kéo sắp xếp, đổi tên đồng bộ vào clip và xóa có xác nhận.
- **Giới hạn lưu trữ & tự dọn:** cấu hình tối đa mục chưa ghim (`30 / 50 / 100 / 200`, mặc định `100`), tự xóa mục chưa ghim theo ngày (`Không tự xóa / 7 / 14 / 30 / 90` ngày, mặc định `30`), và tự xóa nhanh OTP chưa ghim (`Tắt / 5 / 10 / 30 / 60` phút, mặc định `10`). Mục đã ghim luôn được giữ lại.
- **Khóa Face ID tùy chọn:** bảo vệ ứng dụng chính bằng Face ID hoặc mật mã máy trong khi bàn phím vẫn sẵn sàng dán nhanh.
- **Sao lưu JSON cục bộ:** xuất và nhập lịch sử kèm cài đặt qua file `.json`.
- **Song ngữ Tiếng Việt / English:** chuyển đổi ngay trong Cài đặt, đồng bộ cả ứng dụng chính và bàn phím.

### Bàn phím mở rộng (`IClipVaultKeyboard`)
- **Chèn 1 chạm:** chạm vào bất kỳ mục nào để chèn thẳng vào ô nhập liệu qua `textDocumentProxy.insertText(_:)`.
- **Lưu clipboard không hiện popup:** dùng `PasteButton` chính chủ của Apple trên thanh công cụ gọn để lưu clipboard mà không lặp lại hộp thoại hỏi quyền dán.
- **Lọc & tìm kiếm ngay trên bàn phím:** lọc theo *Gần đây*, *Đã ghim*, *Danh mục*, hoặc bật thanh tìm kiếm kèm bàn phím lọc nhanh gọn ngay trong extension.
- **Hàng phím chuẩn iOS & thao tác phụ:** đầy đủ phím chuyển bàn phím (Quả cầu), Dấu cách, Xóa lùi (nhấn giữ lặp), Xuống dòng và nhấn giữ dòng để Ghim/Xóa.
- **Tối ưu hiệu năng Extension:** tải dữ liệu bất đồng bộ ngoài main thread và hiển thị phân trang (`30` mục ban đầu + *Xem thêm*).

### App Intents & Phím tắt (Shortcuts)
- **`SaveClipboardIntent`:** lưu clipboard hiện tại (hoặc văn bản truyền từ tác vụ *Lấy bảng nhớ tạm*) qua Chạm mặt sau (Back Tap), Trung tâm điều khiển hoặc AssistiveTouch.
- **`GetLatestClipIntent`:** lấy mục gần nhất hoặc mục đã ghim gần nhất trong tự động hóa Phím tắt.

### Kho chia sẻ & Sideload bằng Apple ID miễn phí
- **Tự động chọn kênh lưu 3 tầng:** ưu tiên **App Group** nếu profile có cấp quyền, tự động chuyển sang **Shared Keychain cục bộ** (`<TEAMID>.*`, nén LZFSE, không đồng bộ iCloud) khi sideload bằng Apple ID miễn phí qua Sideloadly, và dự phòng thư mục cục bộ nếu cả hai đều không khả dụng.
- **Chẩn đoán tích hợp:** hiển thị kênh chia sẻ đang hoạt động, Bundle ID, entitlements trong profile và trạng thái Full Access ghi nhận lần mở bàn phím gần nhất.

## Tương thích & Yêu cầu

| Yêu cầu | Chi tiết |
|---|---|
| **Hệ điều hành** | iOS 17.0+ (iPhone & iPad, `TARGETED_DEVICE_FAMILY: "1,2"`) |
| **Môi trường build** | Xcode 26 (runner GitHub Actions `macos-15` với `Xcode_26*.app`) + [XcodeGen](https://github.com/yonaskolb/XcodeGen) |
| **Ký & Cài đặt** | Xcode (macOS) hoặc [Sideloadly](https://sideloadly.io/) (Windows/macOS) |
| **Thư viện bên ngoài** | Không có (chỉ dùng framework hệ thống của Apple) |

## Cài đặt

### Cách 1: Tải trực tiếp file `.ipa` từ GitHub Releases (Khuyên dùng)

1. Mở [**GitHub Releases**](https://github.com/phohoccode/IClipVault/releases/latest) và tải file **`IClipVault-v2.1.5-unsigned.ipa`** (không cần đăng nhập GitHub).
2. Mở **Sideloadly**, kết nối iPhone qua USB, kéo file `.ipa` vào, đăng nhập Apple ID, giữ nguyên tick **Use automatic bundle ID** rồi bấm **Start**.

### Cách 2: Tự build file `.ipa` mới nhất bằng GitHub Actions (Không cần Mac)

1. Fork/clone repository và chạy **Actions → Build Unsigned IPA → Run workflow** (hoặc đẩy lên `main`).
2. Tải và giải nén artifact `IClipVault-unsigned-ipa` rồi cài qua **Sideloadly**.

### Cách 3: Build từ mã nguồn trên macOS

```bash
brew install xcodegen
xcodegen generate
open IClipVault.xcodeproj
```

Chọn Development Team cho cả hai target `IClipVault` và `IClipVaultKeyboard`, sau đó build và chạy scheme `IClipVault` trên thiết bị iOS.

### Thiết lập lần đầu trên iPhone

1. **Tin cậy chứng chỉ (nếu sideload):** *Cài đặt → Cài đặt chung → Quản lý VPN & Thiết bị → Tin cậy*.
2. **Bật bàn phím & Quyền truy cập đầy đủ:** *Cài đặt → Cài đặt chung → Bàn phím → Bàn phím → Thêm bàn phím mới → IClipVault → Cho phép quyền truy cập đầy đủ*.
3. **Cho phép dán (tùy chọn, giảm popup khi mở app):** *Cài đặt → Ứng dụng → IClipVault → Dán từ ứng dụng khác → Cho phép*.
4. **Phím tắt Chạm mặt sau (tùy chọn):** tạo phím tắt với tác vụ *Lưu Clipboard vào IClipVault*, rồi gán tại *Cài đặt → Trợ năng → Cảm ứng → Chạm vào mặt sau*.

Xem hướng dẫn chi tiết, gia hạn 7 ngày và thiết lập Sideloadly tại [`docs/INSTALLATION.md`](docs/INSTALLATION.md).

## Tổng quan kiến trúc

IClipVault giữ gọn đúng **2 target** (`IClipVault` và `IClipVaultKeyboard` = 2 App ID), dùng chung model, bộ phân loại, đa ngôn ngữ, design system và tầng lưu trữ đồng bộ trong `Shared/`.

```mermaid
flowchart TD
    subgraph Targets["Target iOS (2 App ID)"]
        App["IClipVault (App chính SwiftUI)"]
        Intents["App Intents (SaveClipboard / GetLatestClip)"]
        Keyboard["IClipVaultKeyboard (UIInputViewController)"]
    end

    subgraph SharedCore["Lõi dùng chung Shared/"]
        Store["ClipVaultStore (NSLock + NSFileCoordinator)"]
        Resolver["AppGroupResolver (embedded.mobileprovision + live probe)"]
        Classifier["ClipClassifier (Link / SĐT / OTP / Số thẻ Luhn)"]
    end

    subgraph Storage["Lưu trữ cục bộ 3 tầng"]
        AG["1. App Group Container (Apple Developer trả phí)"]
        KC["2. Shared Keychain + LZFSE (Apple ID miễn phí qua TEAMID.*)"]
        Local["3. Thư mục cục bộ dự phòng"]
    end

    App --> Store
    Intents --> Store
    Keyboard --> Store
    Store --> Classifier
    Store --> Resolver
    Resolver --> AG
    Resolver --> KC
    Resolver --> Local
```

Xem chi tiết kiến trúc tại [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## Tài liệu

| Tài liệu | Nội dung |
|---|---|
| [`docs/INSTALLATION.md`](docs/INSTALLATION.md) | Cài đặt qua Sideloadly, build macOS/Xcode, thiết lập quyền iOS & gia hạn 7 ngày |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Cấu trúc target, kho chia sẻ 3 tầng, schema dữ liệu, tối ưu bàn phím & App Intents |
| [`docs/TROUBLESHOOTING.md`](docs/TROUBLESHOOTING.md) | Xử lý lỗi kho chia sẻ, Full Access, popup hỏi dán và gia hạn chứng chỉ |
| [`CHANGELOG.md`](CHANGELOG.md) | Lịch sử thay đổi đối chiếu theo commit Git |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Quy trình phát triển, quy ước code và gửi Pull Request |
| [`SECURITY.md`](SECURITY.md) | Mô hình bảo mật cục bộ, ranh giới bảo mật và báo cáo lỗ hổng |

## Giới hạn đã biết

- **Không theo dõi clipboard nền 24/7:** iOS chưa jailbreak chặn ứng dụng bên thứ ba đọc bảng nhớ tạm khi chạy nền. Cần lưu qua việc mở app, chạm `PasteButton` trên bàn phím/app, hoặc chạy Phím tắt (ví dụ: Chạm mặt sau).
- **Giới hạn ký bằng Apple ID miễn phí:** chứng chỉ có hạn **7 ngày**, không được cấp quyền `com.apple.security.application-groups` (đã xử lý tự động bằng Shared Keychain), và chịu giới hạn số app / App ID hoạt động của Apple.
- **Chỉ hỗ trợ văn bản & liên kết:** phiên bản hiện tại chưa lưu hình ảnh hoặc tệp đa phương tiện.
- **Hiển thị trạng thái Full Access:** iOS không cung cấp API cho ứng dụng chính đọc trực tiếp `hasFullAccess` của bàn phím; màn hình Cài đặt hiển thị trạng thái thực tế ghi nhận ở lần mở bàn phím gần nhất.
- **Chưa có bộ kiểm thử tự động:** CI hiện xác minh bước sinh project bằng XcodeGen, biên dịch Release `iphoneos` cho cả 2 target và đóng gói `.ipa`; chưa cấu hình `XCTest`.

## Đóng góp & Bảo mật

- Xem hướng dẫn đóng góp tại [`CONTRIBUTING.md`](CONTRIBUTING.md) và quy tắc ứng xử tại [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md).
- Xem chính sách bảo mật & quyền riêng tư tại [`SECURITY.md`](SECURITY.md).

## Giấy phép

**Repository hiện chưa có tệp giấy phép (`LICENSE`).** Cho đến khi chủ sở hữu dự án bổ sung giấy phép chính thức, mọi quyền vẫn thuộc về chủ sở hữu mã nguồn và dự án chưa được cấp phép mã nguồn mở để phân phối lại hoặc sử dụng thương mại.
