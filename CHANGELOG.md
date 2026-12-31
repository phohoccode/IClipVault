# Changelog

All notable changes to **IClipVault** are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [2.1.5] - 2027-01-01

### Added
- **Main App (`IClipVault`):** SwiftUI clipboard vault with 3-tab Apple HIG navigation (**Vault**, **Categories**, **Settings**), time-grouped history (*Today*, *Yesterday*, *Previous 7 Days*, *Earlier*), Light/Dark/System appearance, auto-capture on open, search, pinning, manual clip editor, JSON backup export/import, and bilingual Vietnamese/English localization (`c98b0b8`, `81e6c87`).
- **Keyboard Extension (`IClipVaultKeyboard`):** Custom `UIInputViewController` keyboard extension with compact toolbar (*Recent · Pinned · Category*), inline quick search, one-tap text insertion, zero-prompt `PasteButton`, optional **Auto-capture on keyboard open**, native key row, and long-press Pin/Delete actions (`c98b0b8`, `81e6c87`, `e89bfca`, `2c4ebad`).
- **App Intents:** `SaveClipboardIntent` (with optional text parameter for Shortcuts chaining), `GetLatestClipIntent`, and `IClipVaultShortcuts`, plus a direct *Open Shortcuts App* shortcut in Settings (`c98b0b8`, `e89bfca`).
- **Shared Keychain Fallback:** Automatic LZFSE-compressed, team-scoped Shared Keychain (`<TEAMID>.*`) storage tier with runtime probing and one-time local fallback migration so free Apple ID sideloaded builds share clips between the main app and keyboard (`063ab1d`).
- **Titles, Categories, OTP Auto-Expiry & Face ID:** Optional clip titles/aliases, dedicated Categories tab (icon, color, drag-to-reorder, rename sync, confirmation-guarded deletion), configurable fast expiration for unpinned OTP clips, and optional Face ID / passcode lock for the main app (`00a7e7c`, `81e6c87`).
- **Automated Release Workflow:** Tag-triggered `release.yml` workflow publishing versioned unsigned `.ipa` files and `.sha256` checksums directly to GitHub Releases.

### Changed
- **Inline Titles & Native Localization:** Aligned tab titles (`Vault`, `Categories`, `Settings`) horizontally with toolbar actions, declared `CFBundleLocalizations` (`vi`, `en`) and `developmentLanguage: vi` so system controls (`PasteButton`, `EditButton`) localize natively, and condensed Settings footers to concise single-line descriptions (`589b191`, `e89bfca`, `2c4ebad`).
- **Clean Vault & Keyboard Toolbars:** Removed duplicate category filters, duplicate pin icons, and empty preview lines in clip rows (`2c4ebad`).
- **CI Optimization:** Switched builds to `macos-15` with automatic latest `Xcode_26*.app` selection, added `paths-ignore` for docs-only commits, and enabled concurrency cancellation (`ca4ec61`, `fce82da`).

### Fixed
- **Deleted Clip Resurrection:** Added cross-process SHA-256 `CaptureState` tracking (`CryptoKit`) in `ClipVaultStore` so deleting a clip (or clearing unpinned clips / expiring OTPs) suppresses automatic re-capture of that same clipboard text across both Main App and Keyboard Extension until new text is copied (`5aad691`).
- **Relative Timestamp Label:** Displayed `"Just now"` / `"Vừa xong"` for clips saved within the last 15 seconds instead of `"in 0 seconds"` (`2c4ebad`).

### Performance
- Moved keyboard extension startup resolution, retention pruning, heartbeat recording, and store reads onto a background `Task.detached` queue (`81e6c87`).
- Added windowed list rendering (`30` clips initially + on-demand expansion) in the keyboard extension (`81e6c87`).
- Cached static `RelativeDateTimeFormatter` instances in `L10n` to eliminate per-row formatter allocations during scrolling (`81e6c87`).
