# Architecture

This document describes the actual architecture implemented in the IClipVault codebase.

## Targets & Bundle Footprint

To stay well within Apple's free Personal Team App ID quota (10 new App IDs per 7 days, 3 active sideloaded apps), the project is intentionally structured into **two targets** declared in [`project.yml`](../project.yml):

| Target | Product Type | Default Bundle ID | Role |
|---|---|---|---|
| `IClipVault` | Application | `com.phohoccode.iclipvault` | SwiftUI main app + App Intents (`SaveClipboardIntent`, `GetLatestClipIntent`) |
| `IClipVaultKeyboard` | App Extension (`com.apple.keyboard-service`) | `com.phohoccode.iclipvault.keyboard` | Custom `UIInputViewController` hosting SwiftUI keyboard UI (`APPLICATION_EXTENSION_API_ONLY = YES`) |

Both targets compile `Shared/`, which is strictly kept free of main-app-only APIs (such as `UIApplication.shared` and `LocalAuthentication`).

---

## High-Level Data Flow

```mermaid
flowchart LR
    subgraph EntryPoints["Capture & Access Points"]
        MainUI["Main App (Vault / Categories / Settings)"]
        PasteBtn["Native SwiftUI PasteButton"]
        Intents["App Intents (Shortcuts / Back Tap)"]
        KbdUI["IClipVaultKeyboard (UIInputViewController)"]
    end

    subgraph SharedLayer["Shared/ Layer"]
        Classifier["ClipClassifier"]
        Store["ClipVaultStore (NSLock + NSFileCoordinator)"]
        Resolver["AppGroupResolver + SharedKeychainHelper"]
        Design["DesignSystem + L10n"]
    end

    subgraph Persistence["Local Persistence"]
        AppGroup["App Group Container (clips.json / settings.json)"]
        Keychain["Shared Keychain (<TEAMID>.*, LZFSE compressed)"]
        Fallback["Local Application Support Directory"]
    end

    MainUI --> Store
    PasteBtn --> MainUI
    PasteBtn --> KbdUI
    Intents --> Store
    KbdUI --> Store
    MainUI --> Design
    KbdUI --> Design
    Store --> Classifier
    Store --> Resolver
    Resolver --> AppGroup
    Resolver --> Keychain
    Resolver --> Fallback
```

---

## 3-Tier Shared Storage Resolution

Sideloading tools rewrite Bundle IDs and strip App Group entitlements on free Apple IDs. [`AppGroupResolver`](../Shared/Storage/AppGroupResolver.swift) resolves shared storage dynamically at runtime in three deterministic tiers:

1. **Tier 1 — App Group Container (Preferred):**
   - Reads `embedded.mobileprovision` from `Bundle.main` using standard Foundation XML plist parsing to extract exact `com.apple.security.application-groups` values.
   - Also checks `ICVAppGroupID` in `Info.plist`, candidates derived from the live `CFBundleIdentifier` (handling both `.keyboard` suffix and `.keyboard.<TEAMID>` rewriting), and the default `group.com.phohoccode.iclipvault`.
   - Uses the first writable `FileManager.default.containerURL(forSecurityApplicationGroupIdentifier:)`.

2. **Tier 2 — Shared Keychain (`<TEAMID>.*`, Free Apple ID Compatible):**
   - Apple's free Personal Team provisioning profiles omit `application-groups` but grant `keychain-access-groups: ["<TEAMID>.*"]` to both the app and its extensions.
   - `AppGroupResolver` extracts the 10-character Team ID from `embedded.mobileprovision` or the rewritten Bundle ID, builds candidate access groups (`<TEAMID>.com.phohoccode.iclipvault.shared`, provisioned groups, `<TEAMID>.*`), and runs a live write+read probe (`SharedKeychainHelper.probeAccessGroup(_:)`).
   - Payloads are stored locally (`kSecAttrAccessibleAfterFirstUnlock`, non-synchronizable — never uploaded to iCloud Keychain) under service `com.phohoccode.iclipvault.sharedvault` and compressed with `NSData.CompressionAlgorithm.lzfse` when compression saves bytes.
   - On first transition from local fallback to Shared Keychain, `ClipVaultStore` automatically migrates existing local `clips.json` and `settings.json` into the Shared Keychain.

3. **Tier 3 — Local Container Fallback:**
   - Falls back to the target's local Application Support directory so the UI remains usable and reports clear diagnostics in Settings.

All file reads and writes use `NSFileCoordinator` with atomic writes (`Data.WritingOptions.atomic`) guarded by an internal `NSLock`.

---

## Data Model & Backward Compatibility

Defined in [`Shared/Models/ClipItem.swift`](../Shared/Models/ClipItem.swift):

- **`ClipItem`**: `id`, `title?`, `content`, `tags`, `createdAt`, `updatedAt`, `isPinned`, `kind` (`text` | `link` | `phone`), `sensitiveKind?` (`otp` | `cardNumber`), `source` (`app` | `keyboard` | `shortcut` | `manual` | `imported`).
- **`VaultSettings`**: `language` (`vi` | `en`), `appearance` (`system` | `light` | `dark`), `maxUnpinnedItems` (default `100`), `autoDeleteDays?` (default `30`), `autoCaptureOnOpen` (default `true`), `customTags`, `categoryStyles`, `otpAutoDeleteMinutes?` (default `10`), `requireFaceID` (default `false`).
- **`KeyboardHeartbeat`**: `updatedAt`, `hasFullAccess`, `storageMode` — written asynchronously by the keyboard extension whenever opened so the main app can display truthful, non-simulated Full Access observations.
- **`VaultBackupPayload`**: ISO-8601 JSON backup format (`version: 2`, also decodes `version: 1` and plain `[ClipItem]` arrays).

Both `ClipItem` and `VaultSettings` implement custom `init(from decoder: Decoder)` with `decodeIfPresent` defaults so upgrading across versions preserves existing user data.

---

## Classification & Retention Rules

- **Classification ([`ClipClassifier`](../Shared/Models/ClipClassifier.swift)):**
  - **Link:** Detects `http://`, `https://`, `www.`, or `NSDataDetector` URL matches.
  - **Phone:** Detects 9–13 digit phone formats while excluding date patterns (`YYYY-MM-DD`, `DD/MM/YYYY`).
  - **Sensitive — Card Number:** Checks 13–19 digits with common card prefixes passing the **Luhn checksum**.
  - **Sensitive — OTP:** Matches pure 4–8 digit codes (or `NNN NNN` / `NNN-NNN`) and short messages (≤ 220 chars) containing Vietnamese/English OTP keywords alongside a 4–8 digit code.
- **Deduplication & Retention (`ClipVaultStore`):**
  - Saving identical text moves the existing item to the top and updates `updatedAt`, preserving `isPinned`, `title`, and `tags`.
  - Pinned items are never deleted by retention rules.
  - Unpinned OTP items expire after `otpAutoDeleteMinutes` (default 10 min); remaining unpinned items expire after `autoDeleteDays` (default 30 days) and are capped at `maxUnpinnedItems` (default 100).

---

## Keyboard Extension Lifecycle & Performance

```mermaid
sequenceDiagram
    participant Host as Host iOS App
    participant VC as KeyboardViewController
    participant VM as KeyboardViewModel
    participant Store as ClipVaultStore

    Host->>VC: viewWillAppear
    VC->>VM: refreshAsync(hasFullAccess, needsInputModeSwitchKey)
    VM->>Store: Task.detached (resolve, heartbeat, prune, load)
    Store-->>VM: Snapshot (diagnostics, settings, items)
    VM-->>VC: Publish on MainActor (first 30 items rendered lazily)
    Note over VC: User taps clip row
    VC->>Host: textDocumentProxy.insertText(item.content)
```

Key extension constraints handled in code:
- **Async Startup:** Keychain reads, LZFSE decompression, and retention cleanup run on `Task.detached(priority: .userInitiated)` rather than blocking `viewWillAppear`.
- **Windowed Rendering:** `LazyVStack` initially renders up to `30` items (`showMore()` increments by `30`) to keep memory footprint low.
- **Cached Formatters:** `L10n` caches static `RelativeDateTimeFormatter` instances (`vi_VN` and `en_US`) instead of allocating per row.
- **System-Compliant Globe Key:** `GlobeKeyRepresentable` embeds a native `UIButton` wired directly to `UIInputViewController.handleInputModeList(from:with:)` so both tap and long-press keyboard switching behave natively.
- **Zero Auto-Polling:** The keyboard never polls `UIPasteboard.general` on open; clipboard saves happen explicitly via Apple's `PasteButton(payloadType: String.self)`.

---

## App Intents

Defined in [`IClipVault/Intents/VaultAppIntents.swift`](../IClipVault/Intents/VaultAppIntents.swift):

- **`SaveClipboardIntent`**: Runs with `openAppWhenRun = false`. Accepts an optional `text: String?` parameter (for chaining with Apple Shortcuts' *Get Clipboard*), or falls back to reading `UIPasteboard.general.string` on `@MainActor`.
- **`GetLatestClipIntent`**: Returns the latest clip (or latest pinned clip when `pinnedOnly == true`) as a Shortcut output value.
- **`IClipVaultShortcuts`**: `AppShortcutsProvider` exposing both intents in Apple Shortcuts.
