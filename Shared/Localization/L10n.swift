import Foundation

enum L10n {
    // Cached formatters to avoid per-row heap allocations while scrolling
    private static let viRelativeFormatter: RelativeDateTimeFormatter = {
        let f = RelativeDateTimeFormatter()
        f.locale = Locale(identifier: "vi_VN")
        f.unitsStyle = .abbreviated
        return f
    }()

    private static let enRelativeFormatter: RelativeDateTimeFormatter = {
        let f = RelativeDateTimeFormatter()
        f.locale = Locale(identifier: "en_US")
        f.unitsStyle = .abbreviated
        return f
    }()

    // MARK: - Navigation Tabs
    static func tabVault(_ lang: AppLanguage) -> String {
        lang == .vi ? "Kho lưu" : "Vault"
    }

    static func tabCategories(_ lang: AppLanguage) -> String {
        lang == .vi ? "Danh mục" : "Categories"
    }

    static func tabSettings(_ lang: AppLanguage) -> String {
        lang == .vi ? "Cài đặt" : "Settings"
    }

    static func setupGuideTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Hướng dẫn thiết lập" : "Setup Guide"
    }

    // MARK: - Filters & Sections
    static func filterAll(_ lang: AppLanguage) -> String {
        lang == .vi ? "Gần đây" : "Recent"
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

    static func timeBucketTitle(_ bucket: ClipTimeBucket, _ lang: AppLanguage) -> String {
        switch bucket {
        case .today: return lang == .vi ? "Hôm nay" : "Today"
        case .yesterday: return lang == .vi ? "Hôm qua" : "Yesterday"
        case .last7Days: return lang == .vi ? "7 ngày qua" : "Previous 7 Days"
        case .earlier: return lang == .vi ? "Trước đó" : "Earlier"
        }
    }

    static func allCategories(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tất cả danh mục" : "All Categories"
    }

    static func categoryFilterLabel(_ lang: AppLanguage) -> String {
        lang == .vi ? "Danh mục" : "Category"
    }

    static func uncategorized(_ lang: AppLanguage) -> String {
        lang == .vi ? "Không danh mục" : "Uncategorized"
    }

    // MARK: - Vault Actions & States
    static func searchPlaceholder(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tìm kiếm nội dung" : "Search clips"
    }

    static func saveFromClipboard(_ lang: AppLanguage) -> String {
        lang == .vi ? "Lưu từ clipboard" : "Save from Clipboard"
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

    static func moveToCategoryAction(_ lang: AppLanguage) -> String {
        lang == .vi ? "Chuyển danh mục" : "Move to Category"
    }

    static func removeCategoryAction(_ lang: AppLanguage) -> String {
        lang == .vi ? "Bỏ danh mục" : "Remove Category"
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

    static func doneAction(_ lang: AppLanguage) -> String {
        lang == .vi ? "Xong" : "Done"
    }

    static func moreOptions(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tùy chọn khác" : "More Options"
    }

    static func refreshAction(_ lang: AppLanguage) -> String {
        lang == .vi ? "Làm mới" : "Refresh"
    }

    static func emptyVaultTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Chưa có nội dung" : "No Clips Yet"
    }

    static func emptyVaultSubtitle(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Lưu văn bản đã sao chép để sử dụng lại bất cứ lúc nào."
            : "Save copied text to reuse it anytime across your apps."
    }

    static func emptySearchTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Không tìm thấy kết quả" : "No Results"
    }

    static func emptySearchSubtitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Thử từ khóa hoặc bộ lọc khác." : "Try another keyword or filter."
    }

    // MARK: - Categories Screen
    static func newCategoryTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Danh mục mới" : "New Category"
    }

    static func editCategoryTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Sửa danh mục" : "Edit Category"
    }

    static func categoryNameLabel(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tên danh mục" : "Category Name"
    }

    static func categoryNamePlaceholder(_ lang: AppLanguage) -> String {
        lang == .vi ? "VD: STK, Địa chỉ, Công việc..." : "e.g. Banking, Address, Work..."
    }

    static func categoryIconLabel(_ lang: AppLanguage) -> String {
        lang == .vi ? "Biểu tượng" : "Icon"
    }

    static func categoryColorLabel(_ lang: AppLanguage) -> String {
        lang == .vi ? "Màu nhận diện" : "Color"
    }

    static func categoryDeleteConfirmTitle(_ name: String, _ lang: AppLanguage) -> String {
        lang == .vi ? "Xóa danh mục \"\(name)\"?" : "Delete \"\(name)\"?"
    }

    static func categoryDeleteConfirmMessage(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Các mục clipboard bên trong vẫn được giữ lại, chỉ gỡ nhãn danh mục này."
            : "Clips inside will be kept; only this category label will be removed."
    }

    static func categoryEmptyTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Chưa có danh mục" : "No Categories"
    }

    static func categoryEmptySubtitle(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Tạo danh mục để nhóm số tài khoản, địa chỉ hoặc câu mẫu hay dùng."
            : "Create categories to organize accounts, addresses, or snippets."
    }

    static func categoryItemCount(_ count: Int, _ lang: AppLanguage) -> String {
        if lang == .vi {
            return "\(count) mục"
        }
        return count == 1 ? "1 clip" : "\(count) clips"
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
        case .otp: return lang == .vi ? "OTP" : "OTP"
        case .cardNumber: return lang == .vi ? "Số thẻ" : "Card"
        }
    }

    static func charactersCount(_ count: Int, _ lang: AppLanguage) -> String {
        lang == .vi ? "\(count) ký tự" : "\(count) chars"
    }

    // MARK: - Feedback
    static func toastCopied(_ lang: AppLanguage) -> String {
        lang == .vi ? "Đã sao chép" : "Copied"
    }

    static func toastSavedNew(_ lang: AppLanguage) -> String {
        lang == .vi ? "Đã lưu vào kho" : "Saved to Vault"
    }

    static func toastMovedToTop(_ lang: AppLanguage) -> String {
        lang == .vi ? "Đã có — đẩy lên đầu" : "Moved to top"
    }

    static func toastClipboardEmpty(_ lang: AppLanguage) -> String {
        lang == .vi ? "Clipboard trống" : "Clipboard is empty"
    }

    static func toastInserted(_ lang: AppLanguage) -> String {
        lang == .vi ? "Đã chèn" : "Inserted"
    }

    static func toastPinned(_ isPinned: Bool, _ lang: AppLanguage) -> String {
        if isPinned {
            return lang == .vi ? "Đã ghim" : "Pinned"
        }
        return lang == .vi ? "Đã bỏ ghim" : "Unpinned"
    }

    static func toastDeleted(_ lang: AppLanguage) -> String {
        lang == .vi ? "Đã xóa" : "Deleted"
    }

    static func toastMovedCategory(_ name: String?, _ lang: AppLanguage) -> String {
        if let name {
            return lang == .vi ? "Đã chuyển sang \(name)" : "Moved to \(name)"
        }
        return lang == .vi ? "Đã bỏ danh mục" : "Category removed"
    }

    static func toastClearedUnpinned(_ count: Int, _ lang: AppLanguage) -> String {
        lang == .vi ? "Đã xóa \(count) mục chưa ghim" : "Cleared \(count) unpinned clips"
    }

    static func toastExportSuccess(_ lang: AppLanguage) -> String {
        lang == .vi ? "Đã xuất sao lưu JSON" : "Exported JSON backup"
    }

    static func toastImportResult(_ summary: ImportSummary, _ lang: AppLanguage) -> String {
        lang == .vi
            ? "Đã nhập +\(summary.addedCount) mới, \(summary.updatedCount) cập nhật"
            : "Imported +\(summary.addedCount) new, \(summary.updatedCount) updated"
    }

    static func toastErrorPrefix(_ lang: AppLanguage) -> String {
        lang == .vi ? "Lỗi: " : "Error: "
    }

    // MARK: - Editor
    static func editorTitleLabel(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tên gợi nhớ (tùy chọn)" : "Title (optional)"
    }

    static func editorTitlePlaceholder(_ lang: AppLanguage) -> String {
        lang == .vi ? "VD: STK Vietcombank, Địa chỉ nhà..." : "e.g. Bank Account, Home Address..."
    }

    static func editorTagsSection(_ lang: AppLanguage) -> String {
        lang == .vi ? "Danh mục" : "Categories"
    }

    static func editorNewTagPlaceholder(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tạo danh mục mới" : "New category"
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

    // MARK: - Settings Sections (Apple Settings Style)
    static func settingsKeyboardSection(_ lang: AppLanguage) -> String {
        lang == .vi ? "Bàn phím" : "Keyboard"
    }

    static func settingsKeyboardExtensionStatus(_ lang: AppLanguage) -> String {
        lang == .vi ? "Kho chia sẻ" : "Shared Vault"
    }

    static func settingsKeyboardFullAccessLabel(_ lang: AppLanguage) -> String {
        lang == .vi ? "Quyền truy cập đầy đủ" : "Full Access"
    }

    static func settingsKeyboardFullAccessValue(_ heartbeat: KeyboardHeartbeat?, _ lang: AppLanguage) -> String {
        guard let heartbeat else {
            return lang == .vi ? "Chưa ghi nhận (mở bàn phím để kiểm tra)" : "Not yet observed (open keyboard)"
        }
        let state = heartbeat.hasFullAccess
            ? (lang == .vi ? "Đã bật" : "Enabled")
            : (lang == .vi ? "Chưa bật" : "Disabled")
        return "\(state) · \(relativeTime(from: heartbeat.updatedAt, language: lang))"
    }

    static func settingsKeyboardFooter(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "iOS không cho app chính đọc trực tiếp trạng thái Full Access; giá trị trên được cập nhật tự động mỗi khi bạn mở bàn phím IClipVault."
            : "iOS does not let the main app read Full Access directly; this updates automatically whenever you open the IClipVault keyboard."
    }

    static func settingsClipboardSection(_ lang: AppLanguage) -> String {
        lang == .vi ? "Clipboard" : "Clipboard"
    }

    static func settingsAutoCapture(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tự lưu khi mở app" : "Auto-capture on open"
    }

    static func settingsMaxUnpinned(_ lang: AppLanguage) -> String {
        lang == .vi ? "Giới hạn mục chưa ghim" : "Max unpinned clips"
    }

    static func settingsAutoDelete(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tự xóa mục chưa ghim sau" : "Auto-delete unpinned after"
    }

    static func settingsOTPAutoDelete(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tự xóa mã OTP chưa ghim sau" : "Auto-delete unpinned OTP after"
    }

    static func retentionOption(_ days: Int?, _ lang: AppLanguage) -> String {
        guard let days else {
            return lang == .vi ? "Không tự xóa" : "Never"
        }
        return lang == .vi ? "\(days) ngày" : "\(days) days"
    }

    static func otpRetentionOption(_ minutes: Int?, _ lang: AppLanguage) -> String {
        guard let minutes else {
            return lang == .vi ? "Tắt" : "Off"
        }
        return lang == .vi ? "\(minutes) phút" : "\(minutes) min"
    }

    static func maxItemsOption(_ limit: Int, _ lang: AppLanguage) -> String {
        lang == .vi ? "\(limit) mục" : "\(limit) clips"
    }

    static func settingsPinnedNote(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Các mục đã ghim luôn được giữ lại. Dữ liệu lưu 100% cục bộ trên iPhone."
            : "Pinned clips are always kept. All data stays 100% local on your iPhone."
    }

    static func settingsExportJSON(_ lang: AppLanguage) -> String {
        lang == .vi ? "Xuất sao lưu (.json)" : "Export Backup (.json)"
    }

    static func settingsImportJSON(_ lang: AppLanguage) -> String {
        lang == .vi ? "Nhập sao lưu (.json)" : "Import Backup (.json)"
    }

    static func settingsClearUnpinned(_ lang: AppLanguage) -> String {
        lang == .vi ? "Xóa mục chưa ghim" : "Clear Unpinned Clips"
    }

    static func settingsClearUnpinnedConfirmTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Xóa toàn bộ mục chưa ghim?" : "Clear all unpinned clips?"
    }

    static func settingsClearUnpinnedConfirmMessage(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Các mục đã ghim vẫn được giữ nguyên. Hành động này không thể hoàn tác."
            : "Pinned clips will be kept. This action cannot be undone."
    }

    static func settingsAppearanceSection(_ lang: AppLanguage) -> String {
        lang == .vi ? "Giao diện" : "Appearance"
    }

    static func settingsThemeLabel(_ lang: AppLanguage) -> String {
        lang == .vi ? "Chế độ hiển thị" : "Theme"
    }

    static func appearanceName(_ appearance: AppAppearance, _ lang: AppLanguage) -> String {
        switch appearance {
        case .system: return lang == .vi ? "Hệ thống" : "System"
        case .light: return lang == .vi ? "Sáng" : "Light"
        case .dark: return lang == .vi ? "Tối" : "Dark"
        }
    }

    static func settingsLanguage(_ lang: AppLanguage) -> String {
        lang == .vi ? "Ngôn ngữ" : "Language"
    }

    static func settingsSecuritySection(_ lang: AppLanguage) -> String {
        lang == .vi ? "Bảo mật" : "Security"
    }

    static func settingsFaceIDToggle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Khóa app bằng Face ID" : "Lock App with Face ID"
    }

    static func settingsFaceIDFooter(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Yêu cầu Face ID hoặc mật mã máy khi mở IClipVault. Bàn phím vẫn dán nhanh bình thường."
            : "Require Face ID or passcode when opening IClipVault. The keyboard remains ready for quick pasting."
    }

    static func lockScreenTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "IClipVault đang khóa" : "IClipVault is Locked"
    }

    static func lockScreenSubtitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Xác thực bằng Face ID hoặc mật mã để tiếp tục." : "Authenticate with Face ID or passcode to continue."
    }

    static func lockScreenUnlockButton(_ lang: AppLanguage) -> String {
        lang == .vi ? "Mở khóa" : "Unlock"
    }

    static func faceIDReason(_ lang: AppLanguage) -> String {
        lang == .vi ? "Mở khóa kho clipboard IClipVault" : "Unlock your IClipVault clipboard"
    }

    static func settingsShortcutsSection(_ lang: AppLanguage) -> String {
        lang == .vi ? "Phím tắt (Shortcuts)" : "Shortcuts"
    }

    static func settingsShortcutsGuideTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Hướng dẫn Shortcuts & Chạm mặt lưng" : "Shortcuts & Back Tap Guide"
    }

    static func settingsShortcutsSummary(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Gán tác vụ \"Lưu Clipboard vào IClipVault\" vào Chạm mặt sau (Back Tap) hoặc Trung tâm điều khiển để lưu nhanh không cần mở app."
            : "Bind \"Save Clipboard to IClipVault\" to Back Tap or Control Center to capture clips without opening the app."
    }

    static func settingsAboutSection(_ lang: AppLanguage) -> String {
        lang == .vi ? "Thông tin" : "About"
    }

    static func settingsVersionLabel(_ lang: AppLanguage) -> String {
        lang == .vi ? "Phiên bản" : "Version"
    }

    static func settingsGitHubLabel(_ lang: AppLanguage) -> String {
        lang == .vi ? "Mã nguồn GitHub" : "GitHub Repository"
    }

    static func settingsPrivacyLabel(_ lang: AppLanguage) -> String {
        lang == .vi ? "Quyền riêng tư" : "Privacy"
    }

    static func settingsPrivacyValue(_ lang: AppLanguage) -> String {
        lang == .vi ? "100% cục bộ" : "100% Local"
    }

    // MARK: - Diagnostics & Setup Guide
    static func diagnosticsSection(_ lang: AppLanguage) -> String {
        lang == .vi ? "Chẩn đoán kho dùng chung" : "Shared Storage Diagnostics"
    }

    static func diagnosticsStatus(for mode: SharedStorageMode, _ lang: AppLanguage) -> String {
        switch mode {
        case .appGroup:
            return lang == .vi ? "Đang chia sẻ qua App Group" : "Shared via App Group"
        case .sharedKeychain:
            return lang == .vi ? "Đang chia sẻ qua Shared Keychain" : "Shared via Shared Keychain"
        case .localFallback:
            return lang == .vi ? "Chưa kết nối kho dùng chung" : "Shared storage unavailable"
        }
    }

    static func diagnosticsShortStatus(for mode: SharedStorageMode, _ lang: AppLanguage) -> String {
        switch mode {
        case .appGroup: return "App Group"
        case .sharedKeychain: return "Shared Keychain"
        case .localFallback: return lang == .vi ? "Cục bộ" : "Local Only"
        }
    }

    static func diagnosticsFallbackExplain(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "App đang lưu cục bộ nên bàn phím chưa thể đọc cùng kho dữ liệu. Kiểm tra lại bước ký trên Sideloadly và bật Quyền truy cập đầy đủ."
            : "The app is using local fallback storage, so the keyboard cannot share clips yet. Check Sideloadly signing and enable Full Access."
    }

    static func diagnosticsActiveChannel(_ lang: AppLanguage) -> String {
        lang == .vi ? "Kênh đang dùng" : "Active Channel"
    }

    static func diagnosticsBundleID(_ lang: AppLanguage) -> String {
        lang == .vi ? "Bundle ID" : "Bundle ID"
    }

    static func diagnosticsProvisionedGroups(_ lang: AppLanguage) -> String {
        lang == .vi ? "Entitlements trong Profile" : "Profile Entitlements"
    }

    static func diagnosticsRecheck(_ lang: AppLanguage) -> String {
        lang == .vi ? "Kiểm tra lại kết nối" : "Re-check Connection"
    }

    static func openIOSSettings(_ lang: AppLanguage) -> String {
        lang == .vi ? "Mở Cài đặt iPhone" : "Open iOS Settings"
    }

    static func guideHeaderSubtitle(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Thiết lập một lần để dán nhanh từ mọi ứng dụng."
            : "One-time setup for fast pasting across your apps."
    }

    static func guideStep1Title(_ lang: AppLanguage) -> String {
        lang == .vi ? "1. Bật bàn phím IClipVault & Full Access" : "1. Enable IClipVault Keyboard & Full Access"
    }

    static func guideStep1Body(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Cài đặt → Cài đặt chung → Bàn phím → Bàn phím → Thêm bàn phím mới → IClipVault → bật \"Cho phép quyền truy cập đầy đủ\"."
            : "Settings → General → Keyboard → Keyboards → Add New Keyboard → IClipVault → enable \"Allow Full Access\"."
    }

    static func guideStep2Title(_ lang: AppLanguage) -> String {
        lang == .vi ? "2. Cho phép Dán từ ứng dụng khác" : "2. Allow Paste from Other Apps"
    }

    static func guideStep2Body(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Cài đặt → Ứng dụng → IClipVault → Dán từ ứng dụng khác → chọn \"Cho phép\" để giảm hộp thoại xác nhận khi mở app."
            : "Settings → Apps → IClipVault → Paste from Other Apps → select \"Allow\" to reduce prompts when opening the app."
    }

    static func guideStep3Title(_ lang: AppLanguage) -> String {
        lang == .vi ? "3. Gán Shortcut vào Chạm mặt sau" : "3. Bind Shortcut to Back Tap"
    }

    static func guideStep3Body(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Mở Phím tắt → tạo phím tắt với tác vụ \"Lưu Clipboard vào IClipVault\" → vào Cài đặt → Trợ năng → Cảm ứng → Chạm vào mặt sau và chọn phím tắt."
            : "Open Shortcuts → create a shortcut with \"Save Clipboard to IClipVault\" → go to Settings → Accessibility → Touch → Back Tap and select it."
    }

    static func guideSideloadNoteTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Gia hạn 7 ngày trên Apple ID miễn phí" : "7-Day Free Apple ID Renewal"
    }

    static func guideSideloadNoteBody(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Ký đè lại bằng đúng Apple ID cũ và giữ nguyên \"Use automatic bundle ID\" trong Sideloadly — dữ liệu trong Shared Keychain vẫn giữ nguyên."
            : "Re-sign with the same Apple ID and keep \"Use automatic bundle ID\" checked in Sideloadly — your Shared Keychain data stays intact."
    }

    // MARK: - Keyboard Specific
    static func keyboardNoFullAccessTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Cần bật Quyền truy cập đầy đủ" : "Full Access Required"
    }

    static func keyboardNoFullAccessBody(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Cài đặt → Bàn phím → IClipVault → bật \"Cho phép quyền truy cập đầy đủ\"."
            : "Settings → Keyboard → IClipVault → enable \"Allow Full Access\"."
    }

    static func keyboardNoSharedBanner(_ lang: AppLanguage) -> String {
        lang == .vi
            ? "Chưa kết nối kho chung — chỉ hiện mục lưu tại bàn phím."
            : "Shared vault unavailable — showing keyboard-local clips only."
    }

    static func keyboardEmptyTitle(_ lang: AppLanguage) -> String {
        lang == .vi ? "Chưa có nội dung" : "No Clips Yet"
    }

    static func keyboardEmptyHint(_ lang: AppLanguage) -> String {
        lang == .vi ? "Chạm nút Dán ở thanh trên để lưu từ clipboard." : "Tap Paste above to save from clipboard."
    }

    static func keyboardSearchPlaceholder(_ lang: AppLanguage) -> String {
        lang == .vi ? "Lọc nhanh..." : "Quick filter..."
    }

    static func keyboardShowMore(_ remaining: Int, _ lang: AppLanguage) -> String {
        lang == .vi ? "Xem thêm \(remaining) mục" : "Show \(remaining) more"
    }

    static func keyboardSpace(_ lang: AppLanguage) -> String {
        lang == .vi ? "dấu cách" : "space"
    }

    static func keyboardReturn(_ lang: AppLanguage) -> String {
        lang == .vi ? "xuống dòng" : "return"
    }

    static func keyboardDeleteA11y(_ lang: AppLanguage) -> String {
        lang == .vi ? "Xóa ký tự" : "Delete backward"
    }

    static func keyboardGlobeA11y(_ lang: AppLanguage) -> String {
        lang == .vi ? "Chuyển bàn phím" : "Switch keyboard"
    }

    static func keyboardSearchA11y(_ lang: AppLanguage) -> String {
        lang == .vi ? "Tìm kiếm nội dung" : "Search clips"
    }

    // MARK: - Formatting
    static func relativeTime(from date: Date, language: AppLanguage) -> String {
        let formatter = language == .vi ? viRelativeFormatter : enRelativeFormatter
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
