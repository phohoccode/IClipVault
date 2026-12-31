# Contributing to IClipVault

Thank you for considering contributing to **IClipVault**.

## Development Requirements

- **macOS (local Xcode development):** Xcode (Xcode 26 recommended for iOS 26 SDK parity with CI) and [XcodeGen](https://github.com/yonaskolb/XcodeGen).
- **Windows / Linux (code & docs editing):** Git and any editor; compilation and unsigned `.ipa` packaging can be verified through GitHub Actions (`.github/workflows/build-ipa.yml`).

## Setting Up Locally

```bash
git clone https://github.com/phohoccode/IClipVault.git
cd IClipVault

# On macOS: generate IClipVault.xcodeproj from project.yml
brew install xcodegen
xcodegen generate
open IClipVault.xcodeproj
```

Do **not** commit generated `*.xcodeproj` files (they are ignored in [`.gitignore`](.gitignore) because [`project.yml`](project.yml) is the single source of truth).

## Coding & Architecture Guidelines

1. **Preserve the 2-Target Footprint:** Keep the project limited to `IClipVault` and `IClipVaultKeyboard` (2 App IDs) so free Apple ID sideloaders stay within Apple's quota.
2. **Keep `Shared/` Extension-Safe:** Both targets compile `Shared/`. Never import `LocalAuthentication` or call `UIApplication.shared` inside `Shared/` or `IClipVaultKeyboard/` (`APPLICATION_EXTENSION_API_ONLY = YES`).
3. **Preserve Backward-Compatible Persistence:** Any new fields on `ClipItem` or `VaultSettings` must use `decodeIfPresent` with safe defaults in `init(from decoder: Decoder)` so existing users do not lose data across updates.
4. **Update Both Languages (`vi` and `en`):** Every user-facing string belongs in [`Shared/Localization/L10n.swift`](Shared/Localization/L10n.swift). Avoid hardcoded UI strings or mixing English and Vietnamese on the same screen.
5. **Respect iOS Privacy & HIG Constraints:**
   - Do not add network calls, telemetry, or third-party tracking SDKs.
   - Prefer Apple's `PasteButton` over polling `UIPasteboard.general` to avoid permission prompts.
   - Support Light Mode, Dark Mode, Dynamic Type, VoiceOver labels, and Reduce Motion.
   - Do not change default Bundle IDs (`com.phohoccode.iclipvault`, `com.phohoccode.iclipvault.keyboard`) or entitlements unless explicitly required.

## Testing & Verification

- No automated `XCTest` target is currently configured in `project.yml`.
- Before opening a pull request, verify:
  - `xcodegen generate` succeeds without errors.
  - Both `IClipVault` and `IClipVaultKeyboard` build cleanly for Release `iphoneos` (or verify via the **Build Unsigned IPA** GitHub Actions workflow).
  - Real-device manual checks (when available) cover main app, keyboard extension, shared storage diagnostics, Light/Dark modes, and Vietnamese/English switching.

## Commit & Pull Request Workflow

1. Create a focused branch from `main` (for example, `feat/...`, `fix/...`, or `docs/...`).
2. Use concise [Conventional Commits](https://www.conventionalcommits.org/) messages (matching existing repository history such as `feat:`, `fix:`, `refactor(ui):`, `docs:`).
3. Open a Pull Request describing the motivation, changes made, and verification performed.

## Reporting Bugs & Requesting Features

- Use the provided GitHub issue forms for bug reports and feature requests.
- **Never** paste personal clipboard entries, OTP codes, payment card numbers, Apple IDs, or device UDIDs into public issues.
