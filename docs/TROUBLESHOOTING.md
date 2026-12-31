# Troubleshooting

## 1. Main App and Keyboard Do Not Share Clips

**Symptom:** Clips saved in the main app do not appear in `IClipVaultKeyboard`, or **Settings → Setup Guide** shows a warning icon (`Shared storage unavailable` / `Local Only`).

**Checks:**
1. Open **IClipVault → Settings → Setup Guide** and inspect **Shared Storage Diagnostics**:
   - **Shared via App Group:** Active on paid Apple Developer profiles with App Groups configured.
   - **Shared via Shared Keychain:** Expected on free Apple IDs signed via Sideloadly (active channel typically `<TEAMID>.*`).
   - **Local Only:** Neither App Group nor Shared Keychain was accessible.
2. Confirm **Allow Full Access** is enabled in **Settings → General → Keyboard → Keyboards → IClipVault**.
3. Open `IClipVaultKeyboard` once in any text field (such as Notes), then return to **IClipVault → Settings → Setup Guide** and tap **Re-check Connection**.
4. In Sideloadly **Advanced Options**, confirm **Remove App Extensions (PlugIns)** shows **`Dropping 0 of 1 plug-ins`** and **Use automatic bundle ID** is enabled.

---

## 2. Keyboard Does Not Appear in iOS Settings

**Symptom:** `IClipVault` is missing under **Settings → General → Keyboard → Keyboards → Add New Keyboard**.

**Cause:** Sideloadly stripped app extensions during signing, or the installation did not embed `IClipVaultKeyboard.appex`.

**Fix:**
1. Verify you downloaded the latest `IClipVault-unsigned-ipa` artifact from GitHub Actions.
2. In Sideloadly **Advanced Options**, ensure extensions are **not** dropped (`Dropping 0 of 1 plug-ins`).
3. Re-sign and reinstall over USB, then restart the iOS Settings app.

---

## 3. Repeated "IClipVault Would Like to Paste From…" Prompts

**Cause:** iOS defaults **Paste from Other Apps** to **Ask** for newly installed apps.

**Fix:**
- **Inside the app and keyboard:** Use the native **Paste** button (`PasteButton`) — Apple trusts this system control directly and never shows a paste permission dialog.
- **When opening the main app (Auto-capture on open):** Go to **Settings → Apps → IClipVault → Paste from Other Apps** and switch from **Ask** to **Allow**. *(This menu item appears in iOS Settings after the app attempts its first clipboard read.)*
- Alternatively, turn off **Auto-capture on open** in **IClipVault → Settings → Clipboard** and save manually via `PasteButton` or Back Tap Shortcuts.

---

## 4. App Stops Opening After 7 Days (Free Apple ID)

**Cause:** Free Personal Team provisioning profiles have a 7-day `TimeToLive`.

**Fix:**
1. Re-install `IClipVault-unsigned.ipa` using **Sideloadly** with the **same Apple ID** and **Use automatic bundle ID** still checked.
2. Do **not** uninstall IClipVault beforehand if you want to retain local fallback files; Shared Keychain data also persists across re-signs for the same Team ID.
3. Optional: enable Sideloadly's **Auto-refresh** and iPhone Wi-Fi sync so Sideloadly Daemon renews automatically before expiration.

---

## 5. Free Apple ID App ID Limit Reached

**Symptom:** Sideloadly reports no App IDs remaining.

**Context:** Apple limits free Apple IDs to **10 new App IDs per 7 days** and **3 active sideloaded apps**. IClipVault uses **2 App IDs** (`IClipVault` + `IClipVaultKeyboard`). Re-signing IClipVault with the same Bundle ID reuses existing App IDs and does not consume new slots. Wait for older unused App IDs to roll off after 7 days.

---

## 6. Face ID Lock Troubleshooting

- If Face ID fails or is unavailable, `LAContext` uses `.deviceOwnerAuthentication`, allowing fallback to your iPhone passcode.
- Face ID only locks the **main app**; `IClipVaultKeyboard` remains available for quick pasting by design.

---

## 7. Back Tap Shortcut Captures Empty Text

**Cause:** Reading `UIPasteboard.general` purely in the background can occasionally return `nil` on some iOS versions if *Paste from Other Apps* is restricted.

**Fix:**
1. Set **Settings → Apps → IClipVault → Paste from Other Apps → Allow**.
2. In Apple Shortcuts, use a 2-step shortcut:
   1. **Get Clipboard**
   2. **Save Clipboard to IClipVault** (pass the Clipboard output into the optional `text` parameter).
