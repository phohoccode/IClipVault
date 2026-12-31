import AppIntents
import Foundation
import UIKit

struct SaveClipboardIntent: AppIntent {
    static var title: LocalizedStringResource = "Lưu Clipboard vào IClipVault"
    static var description = IntentDescription("Đọc Clipboard hiện tại (hoặc văn bản đầu vào) và lưu vào IClipVault.")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Văn bản (tùy chọn)")
    var text: String?

    init() {}

    init(text: String?) {
        self.text = text
    }

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let store = ClipVaultStore.shared
        let lang = store.loadSettings().language

        let candidateText: String?
        if let provided = text, !provided.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            candidateText = provided
        } else {
            candidateText = await MainActor.run {
                UIPasteboard.general.string
            }
        }

        guard let rawText = candidateText,
              !rawText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            let emptyMsg = L10n.toastClipboardEmpty(lang)
            return .result(dialog: IntentDialog("\(emptyMsg)"))
        }

        let saveResult = store.saveText(rawText, source: .shortcut)
        switch saveResult {
        case .added:
            let msg = L10n.toastSavedNew(lang)
            return .result(dialog: IntentDialog("\(msg)"))
        case .movedToTop:
            let msg = L10n.toastMovedToTop(lang)
            return .result(dialog: IntentDialog("\(msg)"))
        case .ignoredEmpty:
            let msg = L10n.toastClipboardEmpty(lang)
            return .result(dialog: IntentDialog("\(msg)"))
        }
    }
}

struct GetLatestClipIntent: AppIntent {
    static var title: LocalizedStringResource = "Lấy mục gần nhất từ IClipVault"
    static var description = IntentDescription("Trả về nội dung mục mới nhất hoặc mục đã ghim gần nhất trong IClipVault.")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Chỉ lấy mục đã ghim", default: false)
    var pinnedOnly: Bool

    init() {}

    init(pinnedOnly: Bool) {
        self.pinnedOnly = pinnedOnly
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> & ProvidesDialog {
        let store = ClipVaultStore.shared
        let lang = store.loadSettings().language
        let items = store.loadItems()

        let matched = pinnedOnly ? items.first(where: \.isPinned) : items.first
        guard let item = matched else {
            let msg = lang == .vi ? "Không có mục nào trong IClipVault." : "No clips found in IClipVault."
            return .result(value: "", dialog: IntentDialog("\(msg)"))
        }

        let msg = lang == .vi ? "Đã lấy mục từ IClipVault." : "Fetched clip from IClipVault."
        return .result(value: item.content, dialog: IntentDialog("\(msg)"))
    }
}

struct IClipVaultShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: SaveClipboardIntent(),
            phrases: [
                "Lưu Clipboard vào \(.applicationName)",
                "Save Clipboard to \(.applicationName)"
            ],
            shortTitle: "Lưu Clipboard",
            systemImageName: "doc.on.clipboard.fill"
        )

        AppShortcut(
            intent: GetLatestClipIntent(),
            phrases: [
                "Lấy mục gần nhất từ \(.applicationName)",
                "Get latest clip from \(.applicationName)"
            ],
            shortTitle: "Lấy mục gần nhất",
            systemImageName: "arrow.down.doc"
        )
    }
}
