# Installation & Setup Guide

This guide covers installing **IClipVault** via GitHub Actions + Sideloadly (without a Mac) or building directly from source on macOS with Xcode.

## Prerequisites

- **iOS Device:** iPhone or iPad running **iOS 17.0 or later** with **Developer Mode** enabled (*Settings → Privacy & Security → Developer Mode*).
- **Signing Account:** An Apple ID (free Personal Team or paid Apple Developer Program membership).
- **For Windows / non-Mac users:** [Sideloadly](https://sideloadly.io/) installed on your computer and a USB cable.
- **For macOS builders:** Xcode (Xcode 26 recommended for iOS 26+ native UI; Xcode 16+ also supports the iOS 17 deployment target) and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

---

## Method 1: GitHub Actions Unsigned `.ipa` + Sideloadly (Windows / macOS)

IClipVault includes a workflow ([`.github/workflows/build-ipa.yml`](../.github/workflows/build-ipa.yml)) that generates the Xcode project with XcodeGen on `macos-26` and compiles an unsigned Release `.ipa` containing both `IClipVault.app` and `PlugIns/IClipVaultKeyboard.appex`.

### Step 1: Obtain the Unsigned `.ipa`

1. Open **Actions → Build Unsigned IPA** in GitHub.
2. Select a completed run on `main` (or trigger a new run via **Run workflow**).
3. Download the **`IClipVault-unsigned-ipa`** artifact and extract `IClipVault-unsigned.ipa`.

### Step 2: Sign & Install with Sideloadly

1. Connect your iOS device via USB and unlock it.
2. Open **Sideloadly** and confirm your device appears under **iDevice**.
3. Drag `IClipVault-unsigned.ipa` onto the IPA drop zone.
4. Enter your Apple ID.
5. Open **Advanced Options** and verify:
   - **Use automatic bundle ID** is **checked** (recommended for free Apple IDs; keep this checked on every renewal so your data persists).
   - **Remove App Extensions (PlugIns)** shows **`Dropping 0 of 1 plug-ins`** so `IClipVaultKeyboard` is included.
6. Click **Start** and complete Apple ID authentication if prompted.

### Free Apple ID 7-Day Renewal

Free Personal Team provisioning profiles expire after **7 days**:

- **Manual renewal:** Re-install `IClipVault-unsigned.ipa` with Sideloadly using the **same Apple ID** and keeping **Use automatic bundle ID** checked. Your clips and settings are stored in the team-scoped Shared Keychain and remain intact.
- **Automatic renewal (optional):** Enable Sideloadly's refresh toggle before installing and enable Wi-Fi sync for your iPhone in iTunes / Apple Devices so Sideloadly Daemon can refresh the app automatically when both devices share Wi-Fi.

---

## Method 2: Build from Source on macOS

> **Note:** Local macOS build commands below mirror [`.github/workflows/build-ipa.yml`](../.github/workflows/build-ipa.yml) and [`project.yml`](../project.yml); they have been verified in GitHub Actions `macos-26` CI runs rather than interactively on a local Mac.

1. Clone the repository:

   ```bash
   git clone https://github.com/phohoccode/IClipVault.git
   cd IClipVault
   ```

2. Install XcodeGen and generate the Xcode project:

   ```bash
   brew install xcodegen
   xcodegen generate
   ```

3. Open `IClipVault.xcodeproj` in Xcode:

   ```bash
   open IClipVault.xcodeproj
   ```

4. In **Signing & Capabilities** for both **`IClipVault`** and **`IClipVaultKeyboard`**:
   - Select your Development Team.
   - If you have a paid Apple Developer account, ensure both targets share the same App Group identifier (default: `group.com.phohoccode.iclipvault`, also referenced by `ICVAppGroupID` in `Info.plist`).
   - If you use a free Personal Team account, Xcode may omit the App Group capability; IClipVault automatically falls back to its team-scoped Shared Keychain channel (`<TEAMID>.*`).
5. Select your connected iOS device and run the **`IClipVault`** scheme.

---

## First-Time iOS Configuration

After installing IClipVault on your iPhone, complete these steps once:

### 1. Trust Developer Certificate (Sideloaded Builds)
Go to **Settings → General → VPN & Device Management**, select your Apple ID profile, and tap **Trust**.

### 2. Enable Keyboard Extension & Full Access
1. Go to **Settings → General → Keyboard → Keyboards → Add New Keyboard…**
2. Select **IClipVault**.
3. Tap **IClipVault** in your keyboard list and turn on **Allow Full Access**.

Full Access is required so the keyboard extension can access the shared storage channel and read the clipboard when you tap the native Paste button.

### 3. Verify Shared Storage in Diagnostics
1. Open **IClipVault → Settings → Setup Guide**.
2. Check **Shared Storage Diagnostics**:
   - **Shared via App Group** (paid Apple Developer / provisioned App Group) or **Shared via Shared Keychain** (free Apple ID) indicates the main app, keyboard, and Shortcuts share the same vault.
3. Open any text field (such as Apple Notes), switch to **IClipVault** using the Globe key, and confirm your clips appear.

### 4. Reduce Paste Prompts on App Launch (Optional)
Go to **Settings → Apps → IClipVault → Paste from Other Apps** and select **Allow**.

*(iOS only displays this setting after the app has attempted to read the clipboard at least once. Note that tapping the native `PasteButton` inside the app or keyboard never triggers a system permission prompt regardless of this setting.)*

### 5. Set Up Back Tap Shortcut (Optional)
1. Open the Apple **Shortcuts** app and create a new shortcut.
2. Add **Save Clipboard to IClipVault** (or chain **Get Clipboard** → **Save Clipboard to IClipVault** passing the clipboard text into the optional `text` parameter).
3. Go to **Settings → Accessibility → Touch → Back Tap** (Double Tap or Triple Tap) and assign your shortcut.
