<div align="center">
  <img src="IClipVault/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png" alt="IClipVault app icon" width="96" height="96" />
  <h1>IClipVault</h1>
  <p><strong>Local-first multi-item clipboard manager and custom keyboard for iOS.</strong></p>
  <p>
    Capture, organize, search, pin, and paste multiple clipboard items across apps using native SwiftUI, a dedicated Keyboard Extension, and Apple Shortcuts — with zero cloud dependency.
  </p>

  <p>
    <a href="https://github.com/phohoccode/IClipVault/releases/latest">
      <img src="https://img.shields.io/github/v/release/phohoccode/IClipVault?color=007AFF" alt="Latest Release" />
    </a>
    <a href="https://github.com/phohoccode/IClipVault/actions/workflows/build-ipa.yml">
      <img src="https://github.com/phohoccode/IClipVault/actions/workflows/build-ipa.yml/badge.svg" alt="Build Unsigned IPA" />
    </a>
    <img src="https://img.shields.io/badge/platform-iOS%2017.0%2B-007AFF" alt="Platform: iOS 17.0+" />
    <img src="https://img.shields.io/badge/Swift-5%20%2F%20SwiftUI-F05138" alt="Swift 5 / SwiftUI" />
    <img src="https://img.shields.io/badge/license-Unspecified-lightgrey" alt="License: Unspecified" />
  </p>

  <p>
    <strong>English</strong> | <a href="README.vi.md">Tiếng Việt</a>
  </p>

  <p>
    <a href="https://github.com/phohoccode/IClipVault/releases/latest">Download IPA</a> ·
    <a href="#screenshots">Screenshots</a> ·
    <a href="#key-features">Features</a> ·
    <a href="#installation">Installation</a> ·
    <a href="#architecture-overview">Architecture</a> ·
    <a href="docs/INSTALLATION.md">Setup Guide</a> ·
    <a href="docs/TROUBLESHOOTING.md">Troubleshooting</a>
  </p>
</div>

---

## Overview

iOS stores only the single most recently copied item in the system pasteboard. **IClipVault** extends iOS with a local-only clipboard history manager built entirely with Apple system frameworks (`SwiftUI`, `UIKit`, `AppIntents`, `Security`, and `LocalAuthentication`) and zero third-party runtime dependencies.

It is designed for personal iOS users and sideloaders—including users on Windows without a Mac—who want fast, one-tap pasting from any app while keeping all clipboard contents strictly on-device.

## Screenshots

Captured on a physical iPhone running **IClipVault v2.1.5 (Build 9)**:

| Vault | Keyboard Extension | Categories | Settings | Security & Shortcuts |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01-vault.png" alt="IClipVault Vault screen showing pinned clips, search bar, and filter controls" width="180" /> | <img src="docs/screenshots/02-keyboard.png" alt="IClipVault Keyboard Extension showing compact toolbar, one-tap clip list, and native key row" width="180" /> | <img src="docs/screenshots/03-categories.png" alt="IClipVault Categories tab with custom colored icons and clip counts" width="180" /> | <img src="docs/screenshots/04-settings.png" alt="IClipVault Settings showing Shared Keychain diagnostics, Full Access status, and auto-capture toggles" width="180" /> | <img src="docs/screenshots/05-security-shortcuts.png" alt="IClipVault Settings showing Face ID lock, Shortcuts integration, and local privacy summary" width="180" /> |

## Key Features

All features below are available in the latest stable release ([`v2.1.5`](https://github.com/phohoccode/IClipVault/releases/latest), build `9` in [`project.yml`](project.yml)).

### Main App (`IClipVault`)
- **Native 3-Tab Layout:** Organized into **Vault**, **Categories**, and **Settings** with Light, Dark, and System appearance support.
- **Time-Grouped History:** Automatically groups unpinned clips into *Today*, *Yesterday*, *Previous 7 Days*, and *Earlier*, with pinned clips anchored at the top.
- **Smart Deduplication & Classification:** Duplicate copies move the existing entry to the top instead of creating duplicates; clips are automatically classified as *Text*, *Link*, or *Phone*, with subtle warnings for likely **OTP codes** and **Luhn-valid card numbers**.
- **Titles & Categories:** Assign memorable labels (for example, bank accounts or addresses) and custom categories with SF Symbol icons, semantic colors, drag-to-reorder, rename synchronization, and confirmation-guarded deletion.
- **Retention & Auto-Cleanup:** Configurable unpinned item limit (`30 / 50 / 100 / 200`, default `100`), unpinned expiration (`Never / 7 / 14 / 30 / 90` days, default `30`), and fast auto-expiry for unpinned OTP clips (`Off / 5 / 10 / 30 / 60` minutes, default `10`). Pinned items are always preserved.
- **Optional Face ID Lock:** Lock the main app with Face ID or device passcode while keeping the keyboard available for fast pasting.
- **Local JSON Backup:** Export and import vault history and settings as `.json` files via the iOS Files picker.
- **Bilingual UI:** Switch between **Vietnamese** and **English** in Settings, synchronized across both the main app and the keyboard.

### Keyboard Extension (`IClipVaultKeyboard`)
- **One-Tap Insertion:** Tap any saved clip to insert it directly into the active text field via `textDocumentProxy.insertText(_:)`.
- **Zero-Prompt Clipboard Save:** Uses Apple's native `PasteButton` on the compact toolbar to capture clipboard text without triggering repeated iOS paste permission alerts.
- **Fast Filtering & Inline Search:** Filter by *Recent*, *Pinned*, or *Category*, or toggle a lightweight built-in search bar and mini keypad to filter clips without leaving the keyboard.
- **Native Key Row & Context Actions:** Includes system-compliant input-mode switching (Globe key), Space, repeating Backspace, Return, and long-press Pin/Delete context actions.
- **Extension-Safe Performance:** Loads shared vault data asynchronously off the main thread and renders incrementally (`30` items initially with on-demand expansion).

### App Intents & Shortcuts
- **`SaveClipboardIntent`:** Capture the current clipboard (or passed text input from Apple Shortcuts' *Get Clipboard*) via Back Tap, Control Center, or AssistiveTouch.
- **`GetLatestClipIntent`:** Retrieve the latest clip or latest pinned clip inside Shortcuts automations.

### Shared Storage & Free Apple ID Sideloading
- **Automatic 3-Tier Storage Resolution:** Uses an **App Group** container when provisioned (for example, paid Apple Developer signing), automatically falls back to a **local Shared Keychain access group** (`<TEAMID>.*`, LZFSE-compressed, non-synchronizable) for free Apple ID sideloading via Sideloadly, and falls back to local app storage if neither is available.
- **Built-in Diagnostics:** Displays the active storage channel, bundle identifier, provisioned entitlements, and last-observed keyboard Full Access status in Settings.

## Compatibility & Requirements

| Requirement | Details |
|---|---|
| **Supported OS** | iOS 17.0+ (iPhone and iPad, `TARGETED_DEVICE_FAMILY: "1,2"`) |
| **Build Toolchain** | Xcode 26 (`macos-15` GitHub Actions runner with `Xcode_26*.app`) + [XcodeGen](https://github.com/yonaskolb/XcodeGen) |
| **Signing & Sideloading** | Xcode (macOS) or [Sideloadly](https://sideloadly.io/) (Windows/macOS) |
| **External Dependencies** | None (Apple system frameworks only) |

## Installation

### Option 1: Download Pre-built `.ipa` from GitHub Releases (Recommended)

1. Go to [**GitHub Releases**](https://github.com/phohoccode/IClipVault/releases/latest) and download **`IClipVault-v2.1.5-unsigned.ipa`** (no GitHub account required).
2. Open **Sideloadly**, connect your iPhone via USB, drag the `.ipa` into Sideloadly, sign in with your Apple ID, keep **Use automatic bundle ID** enabled, and click **Start**.

### Option 2: Build Latest Unsigned `.ipa` via GitHub Actions (No Mac Required)

1. Fork or clone this repository and run **Actions → Build Unsigned IPA → Run workflow** (or push to `main`).
2. Download and unzip the `IClipVault-unsigned-ipa` artifact and install via **Sideloadly**.

### Option 3: Build from Source on macOS

```bash
brew install xcodegen
xcodegen generate
open IClipVault.xcodeproj
```

Select your development team for both `IClipVault` and `IClipVaultKeyboard`, then build and run the `IClipVault` scheme on your iOS device.

### First-Time iOS Setup

1. **Trust Certificate (sideloaded builds):** *Settings → General → VPN & Device Management → Trust*.
2. **Enable Keyboard & Full Access:** *Settings → General → Keyboard → Keyboards → Add New Keyboard → IClipVault → Allow Full Access*.
3. **Allow Paste (optional, reduces prompts on app launch):** *Settings → Apps → IClipVault → Paste from Other Apps → Allow*.
4. **Back Tap Shortcut (optional):** Create a Shortcut using *Save Clipboard to IClipVault*, then assign it in *Settings → Accessibility → Touch → Back Tap*.

For detailed instructions, free Apple ID 7-day renewal tips, and Sideloadly configuration, see [`docs/INSTALLATION.md`](docs/INSTALLATION.md).

## Architecture Overview

IClipVault keeps its App ID footprint to **2 targets** (`IClipVault` and `IClipVaultKeyboard`), sharing models, classification, localization, design tokens, and coordinated persistence through `Shared/`.

```mermaid
flowchart TD
    subgraph Targets["iOS Targets (2 App IDs)"]
        App["IClipVault (SwiftUI Main App)"]
        Intents["App Intents (SaveClipboard / GetLatestClip)"]
        Keyboard["IClipVaultKeyboard (UIInputViewController)"]
    end

    subgraph SharedCore["Shared/ Core"]
        Store["ClipVaultStore (NSLock + NSFileCoordinator)"]
        Resolver["AppGroupResolver (embedded.mobileprovision + live probe)"]
        Classifier["ClipClassifier (Link / Phone / OTP / Card Luhn)"]
    end

    subgraph Storage["3-Tier Local Storage"]
        AG["1. App Group Container (Paid Dev / Provisioned)"]
        KC["2. Shared Keychain + LZFSE (Free Apple ID via TEAMID.*)"]
        Local["3. Local App Container (Fallback)"]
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

See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for data models, storage coordination, keyboard lifecycle, and design system details.

## Project Structure

```text
IClipVault/
├── .github/
│   ├── ISSUE_TEMPLATE/         # Bug report & feature request forms
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── workflows/
│       └── build-ipa.yml       # macos-26 XcodeGen + unsigned IPA CI build
├── docs/                       # Installation, architecture & troubleshooting guides
├── IClipVault/                 # Main SwiftUI app & App Intents target
│   ├── App/                    # App entry, AppViewModel, FaceIDLockManager, backup doc
│   ├── Assets.xcassets/        # App icon & iOS System Blue accent color
│   ├── Intents/                # SaveClipboardIntent, GetLatestClipIntent
│   ├── Views/                  # Vault, Categories, Settings, Editor, Setup Guide
│   ├── IClipVault.entitlements
│   └── Info.plist
├── IClipVaultKeyboard/         # Keyboard Extension target
│   ├── KeyboardViewController.swift
│   ├── KeyboardViewModel.swift
│   ├── KeyboardRootView.swift
│   ├── IClipVaultKeyboard.entitlements
│   └── Info.plist
├── Shared/                     # Code compiled into both targets
│   ├── Localization/           # Bilingual EN/VI strings & cached formatters
│   ├── Models/                 # ClipItem, VaultSettings, ClipClassifier
│   ├── Storage/                # AppGroupResolver, SharedKeychainHelper, ClipVaultStore
│   └── UI/                     # DesignSystem tokens & reusable icons
├── project.yml                 # XcodeGen specification
└── README.md
```

## Documentation

| Document | Purpose |
|---|---|
| [`docs/INSTALLATION.md`](docs/INSTALLATION.md) | Sideloading with Sideloadly, local macOS Xcode builds, iOS permissions & 7-day renewal |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Target design, 3-tier shared storage, data schema, keyboard performance & App Intents |
| [`docs/TROUBLESHOOTING.md`](docs/TROUBLESHOOTING.md) | Diagnosing shared storage, keyboard Full Access, paste prompts & renewal issues |
| [`CHANGELOG.md`](CHANGELOG.md) | Unreleased change history aligned with Git commits |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Development workflow, coding standards & pull request guidelines |
| [`SECURITY.md`](SECURITY.md) | Local privacy model, security boundaries & vulnerability reporting |

## Known Limitations

- **No 24/7 background clipboard monitoring:** Unjailbroken iOS prevents third-party apps from reading the pasteboard in the background. Capturing requires opening the app, tapping `PasteButton` on the keyboard/app, or triggering the Shortcut (for example, via Back Tap).
- **Free Apple ID signing constraints:** Free Personal Team provisioning profiles expire every **7 days**, do not grant `com.apple.security.application-groups` (handled automatically via Shared Keychain), and are subject to Apple's active app / App ID limits.
- **Text & links only (current scope):** Images and media clipboard items are not currently stored.
- **Full Access status visibility:** iOS does not expose a main-app API to query a keyboard extension's `hasFullAccess` directly; Settings displays the state last recorded when the keyboard was opened.
- **No automated test suite yet:** CI verifies XcodeGen generation, Release `iphoneos` compilation for both targets, and `.ipa` packaging, but no `XCTest` target is configured yet.

## Contributing & Security

- Contributions are welcome—see [`CONTRIBUTING.md`](CONTRIBUTING.md) and [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md).
- To review the privacy model or report a security concern, see [`SECURITY.md`](SECURITY.md).

## License

**No license file (`LICENSE`) is currently included in this repository.** Until the repository owner adds an explicit license, all rights remain reserved by the copyright holder and this repository should not be treated as open-source licensed for redistribution or commercial use.
