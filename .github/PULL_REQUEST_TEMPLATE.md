## Summary

<!-- Briefly describe what this pull request changes and why. -->

## Type of Change

- [ ] Bug fix
- [ ] New feature
- [ ] UI / UX improvement
- [ ] Documentation update
- [ ] Refactoring / maintenance

## Verification

- [ ] `xcodegen generate` succeeds without errors (or verified via GitHub Actions)
- [ ] Both `IClipVault` and `IClipVaultKeyboard` build cleanly
- [ ] No main-app-only APIs (`UIApplication.shared`, `LocalAuthentication`) added to `Shared/` or `IClipVaultKeyboard/`
- [ ] Existing stored data (`ClipItem` / `VaultSettings`) remains backward-compatible
- [ ] User-facing strings updated in both Vietnamese and English (`Shared/Localization/L10n.swift`)
- [ ] No personal secrets, Apple IDs, or device identifiers committed
