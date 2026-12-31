# Security Policy

## Privacy & Data Handling Model

IClipVault is designed as a **local-only** iOS utility:

- **No network requests or telemetry:** The app does not send clipboard contents, analytics, or crash telemetry to any external server.
- **Local persistence:**
  - When provisioned with an App Group, data is stored inside the app's local App Group container (`clips.json`, `settings.json`).
  - When sideloaded with a free Apple ID, data is stored in a team-scoped **Shared Keychain** item (`kSecAttrAccessibleAfterFirstUnlock`) without `kSecAttrSynchronizable` enabled, keeping it off iCloud Keychain.
- **Sensitive content handling:**
  - `ClipClassifier` flags likely OTP codes and Luhn-valid payment card numbers with visual warnings.
  - Unpinned OTP clips automatically expire after a configurable window (default: 10 minutes).
  - Optional **Face ID / device passcode** lock protects access to the main app (`LocalAuthentication`).

## Security Boundaries & Known Trade-offs

- **Keyboard Extension access:** By design, optional Face ID lock protects the main app while leaving `IClipVaultKeyboard` available for fast pasting when the device is unlocked.
- **Allow Full Access:** iOS requires **Allow Full Access** for custom keyboards to access shared storage and read the pasteboard. IClipVault uses Full Access solely for local vault synchronization and user-triggered paste capture.
- **Shared Keychain team scope:** On free Apple ID sideloaded builds, Apple's provisioning profile grants `keychain-access-groups: ["<TEAMID>.*"]`. Other apps signed under the exact same personal Apple ID Team ID could theoretically query the same wildcard keychain access group if they know the service/account identifiers.
- **JSON Backup files:** Exported `.json` backups are stored in plaintext JSON wherever you choose to save them in the iOS Files app. Store or delete exported backups carefully if they contain sensitive snippets.

## Supported Versions

No formal versioned releases or tags have been published yet. Security fixes apply to the latest commit on the `main` branch.

## Reporting a Vulnerability

Please **do not** disclose suspected security vulnerabilities or sensitive personal data in public issues.

- If **GitHub Private Vulnerability Reporting** is enabled on this repository, use the **Security → Advisories → Report a vulnerability** flow on GitHub.
- If Private Vulnerability Reporting is not enabled yet, open a minimal issue requesting a private contact channel from the maintainer **without including exploit details, secrets, or sensitive data**.

*(Maintainer note: no dedicated security email address or response SLA has been configured yet.)*
