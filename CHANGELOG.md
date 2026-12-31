# Changelog

All notable changes to **IClipVault** are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). No Git tags or formal GitHub Releases have been published yet; all history below reflects commits on `main` (current `project.yml` metadata: `MARKETING_VERSION: 2.1.0`, `CURRENT_PROJECT_VERSION: 4`).

## [Unreleased]

### Added
- **Main App (`IClipVault`):** SwiftUI clipboard vault with auto-capture on open, search, filtering, pinning, manual clip editor, JSON backup export/import, and bilingual Vietnamese/English localization (`c98b0b8`).
- **Keyboard Extension (`IClipVaultKeyboard`):** Custom `UIInputViewController` keyboard extension for one-tap text insertion, input-mode switching (Globe key), Space, repeating Backspace, and Return (`c98b0b8`).
- **App Intents:** `SaveClipboardIntent` (with optional text parameter for Shortcuts chaining), `GetLatestClipIntent`, and `IClipVaultShortcuts` (`c98b0b8`).
- **Shared Keychain Fallback:** Automatic LZFSE-compressed, team-scoped Shared Keychain (`<TEAMID>.*`) storage tier with runtime probing and one-time local fallback migration so free Apple ID sideloaded builds share clips between the main app and keyboard (`063ab1d`).
- **Labels, Categories, OTP Auto-Expiry & Face ID:** Optional clip titles/aliases, custom categories with icons and colors, configurable fast expiration for unpinned OTP clips, and optional Face ID / passcode app lock (`00a7e7c`, `81e6c87`).
- **Dedicated Categories Tab:** Create, rename (propagated to clips), reorder, drill down into category clips, and delete categories with confirmation (`81e6c87`).
- **Appearance Selection:** Light, Dark, and System appearance preference in Settings (`81e6c87`).
- **Keyboard Inline Search & Heartbeat:** Toggleable inline quick-search bar + mini keypad inside the keyboard extension and truthful last-observed Full Access status reporting (`81e6c87`).
- **CI Workflow:** GitHub Actions workflow (`build-ipa.yml`) using XcodeGen on `macos-26` to produce `IClipVault-unsigned.ipa` artifacts (`c98b0b8`, `00a7e7c`).

### Changed
- **Apple HIG UI/UX Redesign (`81e6c87`):**
  - Reorganized main navigation into **Vault**, **Categories**, and **Settings** (moving Setup Guide into Settings).
  - Grouped unpinned vault clips into time buckets (*Today*, *Yesterday*, *Previous 7 Days*, *Earlier*) and added *Move to Category* in context menus.
  - Replaced duplicate clipboard save buttons with a single thumb-reachable `PasteButton` (and a single primary CTA in the empty state).
  - Replaced pill-heavy rows and keyboard cards with Apple Notes/Reminders-inspired compact rows, flat toolbar filters, and native keyboard action key styling.
- **Zero-Prompt Clipboard Capture (`00a7e7c`, `81e6c87`):** Adopted Apple's native SwiftUI `PasteButton` in the main app, editor, and keyboard toolbar to avoid repeated iOS paste permission alerts.
- **Xcode 26 Build Environment (`00a7e7c`):** Switched GitHub Actions runner from `macos-15` to `macos-26` so builds target the iOS 26 SDK while maintaining an iOS 17.0 deployment target.

### Performance
- Moved keyboard extension startup resolution, retention pruning, heartbeat recording, and store reads onto a background `Task.detached` queue (`81e6c87`).
- Added windowed list rendering (`30` clips initially + on-demand expansion) in the keyboard extension (`81e6c87`).
- Cached static `RelativeDateTimeFormatter` instances in `L10n` to eliminate per-row formatter allocations during scrolling (`81e6c87`).
