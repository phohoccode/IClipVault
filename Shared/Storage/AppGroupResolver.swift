import Foundation

struct AppGroupDiagnostics: Equatable, Sendable {
    let bundleIdentifier: String
    let isUsingSharedAppGroup: Bool
    let activeGroupID: String?
    let storageDirectoryPath: String
    let provisioningGroupIDs: [String]
    let infoPlistGroupID: String?
    let candidateGroupIDs: [String]
}

struct ResolvedVaultContainer {
    let directoryURL: URL
    let diagnostics: AppGroupDiagnostics
}

enum AppGroupResolver {
    static let defaultGroupID = "group.com.phohoccode.iclipvault"
    static let infoPlistKey = "ICVAppGroupID"
    private static let dataFolderName = "IClipVaultData"

    static func resolve(fileManager: FileManager = .default) -> ResolvedVaultContainer {
        let bundleID = Bundle.main.bundleIdentifier ?? "unknown.bundle"
        let provisioningGroups = readProvisioningAppGroups()
        let infoPlistGroup = (Bundle.main.object(forInfoDictionaryKey: infoPlistKey) as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let candidates = buildCandidateGroupIDs(
            bundleID: bundleID,
            provisioningGroups: provisioningGroups,
            infoPlistGroup: infoPlistGroup
        )

        for groupID in candidates {
            if let containerURL = fileManager.containerURL(forSecurityApplicationGroupIdentifier: groupID) {
                let dataDir = containerURL.appendingPathComponent(dataFolderName, isDirectory: true)
                if ensureDirectoryExists(at: dataDir, fileManager: fileManager) {
                    let diagnostics = AppGroupDiagnostics(
                        bundleIdentifier: bundleID,
                        isUsingSharedAppGroup: true,
                        activeGroupID: groupID,
                        storageDirectoryPath: dataDir.path,
                        provisioningGroupIDs: provisioningGroups,
                        infoPlistGroupID: infoPlistGroup,
                        candidateGroupIDs: candidates
                    )
                    return ResolvedVaultContainer(directoryURL: dataDir, diagnostics: diagnostics)
                }
            }
        }

        // Graceful fallback to local container so the UI remains functional and can display diagnostics.
        let fallbackBase = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        let fallbackDir = fallbackBase.appendingPathComponent(dataFolderName, isDirectory: true)
        _ = ensureDirectoryExists(at: fallbackDir, fileManager: fileManager)

        let diagnostics = AppGroupDiagnostics(
            bundleIdentifier: bundleID,
            isUsingSharedAppGroup: false,
            activeGroupID: nil,
            storageDirectoryPath: fallbackDir.path,
            provisioningGroupIDs: provisioningGroups,
            infoPlistGroupID: infoPlistGroup,
            candidateGroupIDs: candidates
        )
        return ResolvedVaultContainer(directoryURL: fallbackDir, diagnostics: diagnostics)
    }

    private static func buildCandidateGroupIDs(
        bundleID: String,
        provisioningGroups: [String],
        infoPlistGroup: String?
    ) -> [String] {
        var ordered: [String] = []
        func appendUnique(_ value: String?) {
            guard let raw = value?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !raw.isEmpty,
                  !ordered.contains(raw) else {
                return
            }
            ordered.append(raw)
        }

        // 1. Provisioning profile entitlements (exact App Group ID even after Sideloadly rewriting).
        for group in provisioningGroups {
            appendUnique(group)
        }

        // 2. Explicit Info.plist value (some signing tools rewrite group.* values inside Info.plist too).
        appendUnique(infoPlistGroup)

        // 3. Derived from live CFBundleIdentifier (handles both main app and .keyboard extension).
        if bundleID != "unknown.bundle" {
            // Case A: com.x.y.TEAMID.keyboard -> com.x.y.TEAMID
            if bundleID.hasSuffix(".keyboard") {
                let stripped = String(bundleID.dropLast(".keyboard".count))
                appendUnique("group.\(stripped)")
            }

            // Case B: com.x.y.keyboard.TEAMID -> com.x.y.TEAMID
            if let range = bundleID.range(of: ".keyboard.") {
                var stripped = bundleID
                stripped.removeSubrange(range.lowerBound..<bundleID.index(before: range.upperBound))
                appendUnique("group.\(stripped)")
            }

            // Case C: Main app bundle ID directly (e.g., com.phohoccode.iclipvault.TEAMID)
            if !bundleID.contains(".keyboard") {
                appendUnique("group.\(bundleID)")
            }
        }

        // 4. Default hardcoded group ID fallback.
        appendUnique(defaultGroupID)

        return ordered
    }

    /// Reads `embedded.mobileprovision` (present in sideloaded/development bundles) and extracts
    /// `Entitlements["com.apple.security.application-groups"]` using standard Foundation XML plist parsing.
    private static func readProvisioningAppGroups() -> [String] {
        guard let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
              let data = try? Data(contentsOf: url) else {
            return []
        }

        let startMarker = Data("<plist".utf8)
        let endMarker = Data("</plist>".utf8)

        guard let startRange = data.range(of: startMarker),
              let endRange = data.range(of: endMarker, options: [], in: startRange.lowerBound..<data.endIndex) else {
            return []
        }

        let plistData = data.subdata(in: startRange.lowerBound..<endRange.upperBound)
        guard let plist = try? PropertyListSerialization.propertyList(from: plistData, options: [], format: nil) as? [String: Any],
              let entitlements = plist["Entitlements"] as? [String: Any],
              let groups = entitlements["com.apple.security.application-groups"] as? [String] else {
            return []
        }

        return groups
    }

    private static func ensureDirectoryExists(at url: URL, fileManager: FileManager) -> Bool {
        if fileManager.fileExists(atPath: url.path) {
            return fileManager.isWritableFile(atPath: url.path)
        }
        do {
            try fileManager.createDirectory(at: url, withIntermediateDirectories: true, attributes: nil)
            return true
        } catch {
            return false
        }
    }
}
