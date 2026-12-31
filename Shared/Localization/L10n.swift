import Foundation

enum L10n {
    // MARK: - Tabs
    static func tabVault(_ lang: AppLanguage) -> String {
        lang == .vi ? "Kho lưu" : "Vault"
    }

    static func tabSettings(_ lang: AppLanguage) -> String {
        lang == .vi ? "Cài đặt" : "Settings"
    }

    static func tabGuide(_ lang: AppLanguage) -> String {
        lang == .vi ? "Hướng dẫn" : "Setup"
    }

    // MARK: - Filters & Sections
    static func filterAll(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tất cả" : "All"
    }

    static func filterPinned(_ lang: AppLanguage) -> String {
        lang == .vi ? "Đã ghim" : "Pinned"
    }

    static func filterLinks(_ lang: AppLanguage) -> String {
        lang == .vi ? "Liên kết" : "Links"
    }

    static func filterRecent(_ lang: AppLanguage) -> String {
        lang == .vi ? "Gần đây" : "Recent"
    }

    static func sectionPinned(_ lang: AppLanguage) -> String {
        lang == .vi ? "Đã ghim" : "Pinned"
    }

    static func sectionRecent(_ lang: AppLanguage) -> String {
        lang == .vi ? "Gần đây" : "Recent"
    }

    // MARK: - Vault Actions & States
    static func searchPlaceholder(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tìm kiếm nội dung..." : "Search clips..."
    }

    static func saveClipboardButton(_ lang: AppLanguage) -> String {
        lang == .vi ? "+ Lưu" : "+ Save"
    }

    static func captureClipboard(_ lang: AppLanguage) -> String {
        lang == .vi ? "Lưu Clipboard" : "Save Clipboard"
    }

    static func addManualClip(_ lang: AppLanguage) -> String {
        lang == .vi ? "Thêm mục mới" : "New Clip"
    }

    static func editClip(_ lang: AppLanguage) -> String {
        lang == .vi ? "Sửa mục" : "Edit Clip"
    }

    static func copyAction(_ lang: AppLanguage) -> String {
        lang == .vi ? "Sao chép" : "Copy"
    }

    static func openLinkAction(_ lang: AppLanguage) -> String {
        lang == .vi ? "Mở liên kết" : "Open Link"
    }

    static func pinAction(_ lang: AppLanguage) -> String {
        lang == .vi ? "Ghim" : "Pin"
    }

    static func unpinAction(_ lang: AppLanguage) -> String {
        lang == .vi ? "Bỏ ghim" : "Unpin"
    }

    static func editAction(_ lang: AppLanguage) -> String {
        lang == .vi ? "Sửa" : "Edit"
    }

    static func deleteAction(_ lang: AppLanguage) -> String {
        lang == .vi ? "Xóa" : "Delete"
    }

    static func saveAction(_ lang: AppLanguage) -> String {
        lang == .vi ? "Lưu" : "Save"
    }

    static func cancelAction(_ lang: AppLanguage) -> String {
        lang == .vi ? "Hủy" : "Cancel"
    }

    static func emptyVaultTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Kho clipboard đang trống" : "Your vault is empty"
    }

    static func emptyVaultSubtitle(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Sao chép bất kỳ văn bản nào rồi mở lại IClipVault, bấm + Lưu trên bàn phím, hoặc chạy Shortcut để lưu."
            : "Copy any text and return to IClipVault, tap + Save on the keyboard, or run the Shortcut to store it."
    }

    static func emptySearchTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Không tìm thấy mục phù hợp" : "No matching clips"
    }

    static func emptySearchSubtitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Thử đổi từ khóa tìm kiếm hoặc bộ lọc." : "Try a different keyword or filter."
    }

    // MARK: - Badges & Metadata
    static func kindLabel(_ kind: ClipKind, _ lang: AppLanguage) -> String {
        switch kind {
        case .link: return lang == .vi ? "Liên kết" : "Link"
        case .phone: return lang == .vi ? "SĐT" : "Phone"
        case .text: return lang == .vi ? "Văn bản" : "Text"
        }
    }

    static func sensitiveBadge(_ kind: SensitiveKind, _ lang: AppLanguage) -> String {
        switch kind {
        case .otp:
            return lang == .vi ? "Cảnh báo OTP" : "OTP Warning"
        case .cardNumber:
            return lang == .vi ? "Cảnh báo Số thẻ" : "Card Warning"
        }
    }

    static func charactersCount(_ count: Int, _ lang: AppLanguage) -> String {
        lang == .vi ? "\(count) ký tự" : "\(count) chars"
    }

    // MARK: - Toasts
    static func toastCopied(_ lang: AppLanguage) -> String {
        lang == .vi ? "Đã sao chép vào Clipboard" : "Copied to Clipboard"
    }

    static func toastSavedNew(_ lang: AppLanguage) -> String {
        lang == .vi ? "Đã lưu mục mới từ Clipboard" : "Saved new clip"
    }

    static func toastMovedToTop(_ lang: AppLanguage) -> String {
        lang == .vi ? "Mục đã có — đẩy lên đầu" : "Already saved — moved to top"
    }

    static func toastClipboardEmpty(_ lang: AppLanguage) -> String {
        lang == .vi ? "Clipboard hiện không có văn bản" : "No text found in Clipboard"
    }

    static func toastInserted(_ lang: AppLanguage) -> String {
        lang == .vi ? "Đã dán" : "Inserted"
    }

    static func toastClearedUnpinned(_ count: Int, _ lang: AppLanguage) -> String {
        lang == .vi ? "Đã xóa \(count) mục chưa ghim" : "Removed \(count) unpinned clips"
    }

    static func toastExportSuccess(_ lang: AppLanguage) -> String {
        lang == .vi ? "Đã xuất file sao lưu JSON" : "Backup JSON exported"
    }

    static func toastImportResult(_ summary: ImportSummary, _ lang: AppLanguage) -> String {
        lang == .vi
            ? "Đã nhập: +\(summary.addedCount) mới, \(summary.updatedCount) cập nhật"
            : "Imported: +\(summary.addedCount) new, \(summary.updatedCount) updated"
    }

    static func toastErrorPrefix(_ lang: AppLanguage) -> String {
        lang == .vi ? "Lỗi: " : "Error: "
    }

    // MARK: - Editor
    static func editorTitleLabel(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tên gợi nhớ (tùy chọn)" : "Label / Title (optional)"
    }

    static func editorTitlePlaceholder(_ lang: AppLanguage) -> String {
        lang == .vi ? "VD: STK VCB, Địa chỉ nhà, Email..." : "e.g. Bank Account, Home Address..."
    }

    static func editorTagsSection(_ lang: AppLanguage) -> String {
        lang == .vi ? "Nhóm / Tag" : "Groups / Tags"
    }

    static func editorNewTagPlaceholder(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tạo tag mới..." : "Create new tag..."
    }

    static func editorAddTag(_ lang: AppLanguage) -> String {
        lang == .vi ? "Thêm" : "Add"
    }

    static func editorContentLabel(_ lang: AppLanguage) -> String {
        lang == .vi ? "Nội dung" : "Content"
    }

    static func editorPinToggle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Ghim lên đầu" : "Pin to top"
    }

    static func editorPasteButton(_ lang: AppLanguage) -> String {
        lang == .vi ? "Dán từ Clipboard" : "Paste from Clipboard"
    }

    // MARK: - Settings
    static func settingsGeneralSection(_ lang: AppLanguage) -> String {
        lang == .vi ? "Chung" : "General"
    }

    static func settingsLanguage(_ lang: AppLanguage) -> String {
        lang == .vi ? "Ngôn ngữ / Language" : "Language / Ngôn ngữ"
    }

    static func settingsAutoCapture(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tự lưu clipboard khi mở app" : "Auto-capture clipboard on open"
    }

    static func settingsSecuritySection(_ lang: AppLanguage) -> String {
        lang == .vi ? "Bảo mật" : "Security"
    }

    static func settingsFaceIDToggle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Khóa app chính bằng Face ID" : "Lock main app with Face ID"
    }

    static func settingsFaceIDFooter(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Yêu cầu Face ID hoặc mật mã máy khi mở app IClipVault. Bàn phím IClipVault vẫn dán nhanh bình thường."
            : "Require Face ID or device passcode when opening IClipVault. The keyboard remains available for quick pasting."
    }

    static func lockScreenTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "IClipVault đang khóa" : "IClipVault is Locked"
    }

    static func lockScreenSubtitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Xác thực bằng Face ID hoặc mật mã để xem kho clipboard." : "Authenticate with Face ID or passcode to access your clips."
    }

    static func lockScreenUnlockButton(_ lang: AppLanguage) -> String {
        lang == .vi ? "Mở khóa bằng Face ID" : "Unlock with Face ID"
    }

    static func faceIDReason(_ lang: AppLanguage) -> String {
        lang == .vi ? "Mở khóa kho clipboard IClipVault" : "Unlock your IClipVault clipboard"
    }

    static func settingsTagsSection(_ lang: AppLanguage) -> String {
        lang == .vi ? "Quản lý Nhóm / Tag" : "Manage Groups / Tags"
    }

    static func settingsOTPAutoDelete(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tự xóa mã OTP chưa ghim sau" : "Auto-delete unpinned OTP after"
    }

    static func otpRetentionOption(_ minutes: Int?, _ lang: AppLanguage) -> String {
        guard let minutes else {
            return lang == .vi ? "Tắt" : "Off"
        }
        return lang == .vi ? "\(minutes) phút" : "\(minutes) min"
    }

    static func allTagsFilter(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tất cả tag" : "All tags"
    }

    static func toastPinned(_ isPinned: Bool, _ lang: AppLanguage) -> String {
        if isPinned {
            return lang == .vi ? "Đã ghim mục" : "Pinned clip"
        }
        return lang == .vi ? "Đã bỏ ghim" : "Unpinned clip"
    }

    static func toastDeleted(_ lang: AppLanguage) -> String {
        lang == .vi ? "Đã xóa mục" : "Deleted clip"
    }

    static func settingsStorageSection(_ lang: AppLanguage) -> String {
        lang == .vi ? "Lưu trữ & Tự dọn" : "Storage & Cleanup"
    }

    static func settingsMaxUnpinned(_ lang: AppLanguage) -> String {
        lang == .vi ? "Giới hạn mục chưa ghim" : "Max unpinned clips"
    }

    static func settingsAutoDelete(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tự xóa mục chưa ghim sau" : "Auto-delete unpinned after"
    }

    static func retentionOption(_ days: Int?, _ lang: AppLanguage) -> String {
        guard let days else {
            return lang == .vi ? "Không tự xóa" : "Never"
        }
        return lang == .vi ? "\(days) ngày" : "\(days) days"
    }

    static func maxItemsOption(_ limit: Int, _ lang: AppLanguage) -> String {
        lang == .vi ? "\(limit) mục" : "\(limit) clips"
    }

    static func settingsPinnedNote(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Các mục đã ghim luôn được giữ lại và không bị ảnh hưởng bởi giới hạn hay tự động xóa."
            : "Pinned clips are always preserved and never removed by limits or auto-cleanup."
    }

    static func settingsBackupSection(_ lang: AppLanguage) -> String {
        lang == .vi ? "Sao lưu & Dữ liệu cục bộ" : "Backup & Local Data"
    }

    static func settingsExportJSON(_ lang: AppLanguage) -> String {
        lang == .vi ? "Xuất sao lưu (.json)" : "Export Backup (.json)"
    }

    static func settingsImportJSON(_ lang: AppLanguage) -> String {
        lang == .vi ? "Nhập từ file sao lưu (.json)" : "Import Backup (.json)"
    }

    static func settingsClearUnpinned(_ lang: AppLanguage) -> String {
        lang == .vi ? "Xóa tất cả mục chưa ghim" : "Clear All Unpinned"
    }

    static func settingsClearUnpinnedConfirmTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Xóa toàn bộ mục chưa ghim?" : "Clear all unpinned clips?"
    }

    static func settingsClearUnpinnedConfirmMessage(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Các mục đã ghim vẫn được giữ nguyên. Hành động này không thể hoàn tác."
            : "Pinned clips will be kept. This action cannot be undone."
    }

    static func settingsPrivacyNote(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "100% dữ liệu được lưu cục bộ trên iPhone, không gửi lên máy chủ hay internet."
            : "100% of your data stays locally on your iPhone and is never sent over the internet."
    }

    // MARK: - Diagnostics & Setup Guide
    static func diagnosticsSection(_ lang: AppLanguage) -> String {
        lang == .vi ? "Chẩn đoán kho dùng chung" : "Shared Storage Diagnostics"
    }

    static func diagnosticsStatus(for mode: SharedStorageMode, _ lang: AppLanguage) -> String {
        switch mode {
        case .appGroup:
            return lang == .vi ? "Đang chia sẻ tốt qua App Group" : "Shared via App Group"
        case .sharedKeychain:
            return lang == .vi ? "Đang chia sẻ tốt qua Shared Keychain (Apple ID miễn phí)" : "Shared via Shared Keychain (Free Apple ID)"
        case .localFallback:
            return lang == .vi ? "Chưa kết nối được kho dùng chung" : "Shared storage unavailable"
        }
    }

    static func diagnosticsStatusOK(_ lang: AppLanguage) -> String {
        lang == .vi ? "Đang chia sẻ tốt giữa App & Bàn phím" : "Shared between App & Keyboard"
    }

    static func diagnosticsStatusFallback(_ lang: AppLanguage) -> String {
        lang == .vi ? "Chưa kết nối được kho dùng chung" : "Shared storage unavailable"
    }

    static func diagnosticsFallbackExplain(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "App đang dùng thư mục cục bộ dự phòng nên bàn phím sẽ không thấy dữ liệu của app chính. Hãy kiểm tra lại quyền ký trên Sideloadly và bật Allow Full Access cho bàn phím."
            : "The app fell back to local storage, so the keyboard cannot see clips saved in the main app. Verify signing entitlements in Sideloadly and enable Allow Full Access for the keyboard."
    }

    static func diagnosticsActiveChannel(_ lang: AppLanguage) -> String {
        lang == .vi ? "Kênh chia sẻ đang dùng" : "Active Shared Channel"
    }

    static func diagnosticsActiveGroup(_ lang: AppLanguage) -> String {
        lang == .vi ? "Group ID đang dùng" : "Active Group ID"
    }

    static func diagnosticsBundleID(_ lang: AppLanguage) -> String {
        lang == .vi ? "Bundle ID hiện tại" : "Current Bundle ID"
    }

    static func diagnosticsProvisionedGroups(_ lang: AppLanguage) -> String {
        lang == .vi ? "App Group / Keychain trong Profile" : "Profile App / Keychain Groups"
    }

    static func diagnosticsRecheck(_ lang: AppLanguage) -> String {
        lang == .vi ? "Kiểm tra lại kết nối kho chung" : "Re-check Shared Storage"
    }

    static func openIOSSettings(_ lang: AppLanguage) -> String {
        lang == .vi ? "Mở Cài đặt iPhone" : "Open iOS Settings"
    }

    static func guideHeaderSubtitle(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Hoàn tất 3 bước nhanh bên dưới để dán mượt và không bị hỏi quyền liên tục trên iOS."
            : "Complete these 3 quick steps for fast pasting and minimal permission prompts on iOS."
    }

    static func guideStep1Title(_ lang: AppLanguage) -> String {
        lang == .vi ? "1. Bật bàn phím IClipVault & Quyền đầy đủ" : "1. Enable IClipVault Keyboard & Full Access"
    }

    static func guideStep1Body(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Cài đặt → Cài đặt chung → Bàn phím → Bàn phím → Thêm bàn phím mới → IClipVault → chạm vào IClipVault và bật \"Cho phép quyền truy cập đầy đủ\" (Allow Full Access) để đọc Clipboard & kho chung."
            : "Settings → General → Keyboard → Keyboards → Add New Keyboard → IClipVault → tap IClipVault and turn on \"Allow Full Access\" so it can read the Clipboard and shared vault."
    }

    static func guideStep2Title(_ lang: AppLanguage) -> String {
        lang == .vi ? "2. Cho phép Dán từ ứng dụng khác" : "2. Allow Paste from Other Apps"
    }

    static func guideStep2Body(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Cài đặt → Ứng dụng → IClipVault → Dán từ ứng dụng khác → chọn \"Cho phép\" để app tự bắt clipboard mà không hiện popup xác nhận mỗi lần mở."
            : "Settings → Apps → IClipVault → Paste from Other Apps → select \"Allow\" so IClipVault captures clipboard items without showing a prompt every time."
    }

    static func guideStep3Title(_ lang: AppLanguage) -> String {
        lang == .vi ? "3. Gán Shortcut vào Chạm mặt lưng (Back Tap)" : "3. Bind Shortcut to Back Tap"
    }

    static func guideStep3Body(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Mở app Phím tắt (Shortcuts) → tạo phím tắt mới dùng tác vụ \"Lưu Clipboard vào IClipVault\" (hoặc kết hợp Lấy Bảng nhớ tạm → Lưu Clipboard vào IClipVault). Sau đó vào Cài đặt → Trợ năng → Cảm ứng → Chạm vào mặt sau → chọn phím tắt vừa tạo."
            : "Open Apple Shortcuts → create a shortcut with \"Save Clipboard to IClipVault\" (or chain Get Clipboard → Save Clipboard to IClipVault). Then go to Settings → Accessibility → Touch → Back Tap → assign your shortcut."
    }

    static func guideSideloadNoteTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Lưu ý gia hạn Sideloadly (7 ngày)" : "Sideloadly 7-Day Renewal Tip"
    }

    static func guideSideloadNoteBody(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Với Apple ID miễn phí, cứ mỗi 7 ngày chỉ cần cắm cáp ký đè lại file .ipa bằng đúng Apple ID và Bundle ID cũ — toàn bộ lịch sử và mục đã ghim sẽ được giữ nguyên."
            : "With a free Apple ID, re-sign the .ipa every 7 days using the same Apple ID and Bundle ID — all clips and pinned items remain intact."
    }

    // MARK: - Keyboard Specific
    static func keyboardNoFullAccessTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Cần bật Quyền truy cập đầy đủ" : "Full Access Required"
    }

    static func keyboardNoFullAccessBody(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Vào Cài đặt → Bàn phím → IClipVault → bật \"Cho phép quyền truy cập đầy đủ\" để đọc kho chung và dùng nút + Lưu."
            : "Go to Settings → Keyboard → IClipVault → turn on \"Allow Full Access\" to access your shared vault and + Save."
    }

    static func keyboardNoAppGroupBanner(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Chưa kết nối kho chung App Group (chỉ thấy mục lưu từ bàn phím)."
            : "Shared App Group unavailable (showing keyboard-local clips only)."
    }

    static func keyboardEmpty(_ lang: AppLanguage) -> String {
        lang == .vi ? "Chưa có mục nào. Copy rồi bấm + Lưu." : "No clips yet. Copy text and tap + Save."
    }

    static func keyboardSpace(_ lang: AppLanguage) -> String {
        lang == .vi ? "Dấu cách" : "Space"
    }

    static func keyboardReturn(_ lang: AppLanguage) -> String {
        lang == .vi ? "Xuống dòng" : "Return"
    }

    // MARK: - Formatting
    static func relativeTime(from date: Date, language: AppLanguage) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: language.localeIdentifier)
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
