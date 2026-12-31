import Foundation
import Security

enum SharedStorageMode: String, Equatable, Sendable {
    case appGroup
    case sharedKeychain
    case localFallback

    var isSharedBetweenTargets: Bool {
        switch self {
        case .appGroup, .sharedKeychain:
            return true
        case .localFallback:
            return false
        }
    }
}

struct AppGroupDiagnostics: Equatable, Sendable {
    let bundleIdentifier: String
    let storageMode: SharedStorageMode
    let isUsingSharedAppGroup: Bool
    let activeGroupID: String?
    let activeKeychainGroup: String?
    let storageDirectoryPath: String
    let provisioningGroupIDs: [String]
    let provisioningKeychainGroups: [String]
    let teamIdentifier: String?
    let infoPlistGroupID: String?
    let candidateGroupIDs: [String]

    var isSharedBetweenTargets: Bool {
        storageMode.isSharedBetweenTargets
    }

    var activeSharedIdentifier: String? {
        switch storageMode {
        case .appGroup:
            return activeGroupID
        case .sharedKeychain:
            return activeKeychainGroup
        case .localFallback:
            return nil
        }
    }
}

struct ResolvedVaultContainer {
    let directoryURL: URL
    let keychainAccessGroup: String?
    let diagnostics: AppGroupDiagnostics
}

enum SharedKeychainHelper {
    private static let serviceName = "com.phohoccode.iclipvault.sharedvault"
    private static let probeAccount = "icv.probe.v1"

    static func probeAccessGroup(_ accessGroup: String) -> Bool {
        let probeData = Data("ok".utf8)
        guard write(data: probeData, account: probeAccount, accessGroup: accessGroup) else {
            return false
        }
        guard let readBack = read(account: probeAccount, accessGroup: accessGroup) else {
            return false
        }
        return readBack == probeData
    }

    static func read(account: String, accessGroup: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: account,
            kSecAttrAccessGroup as String: accessGroup,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else {
            return nil
        }
        return decompressIfNeeded(data)
    }

    @discardableResult
    static func write(data: Data, account: String, accessGroup: String) -> Bool {
        let payload = compressIfHelpful(data)

        let baseQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: account,
            kSecAttrAccessGroup as String: accessGroup
        ]

        let attributesToUpdate: [String: Any] = [
            kSecValueData as String: payload,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]

        let updateStatus = SecItemUpdate(baseQuery as CFDictionary, attributesToUpdate as CFDictionary)
        if updateStatus == errSecSuccess {
            return true
        }

        if updateStatus == errSecItemNotFound {
            var addQuery = baseQuery
            addQuery[kSecValueData as String] = payload
            addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
            let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
            return addStatus == errSecSuccess
        }

        return false
    }

    private static let compressedMagic = Data("ICVZ1".utf8)

    private static func compressIfHelpful(_ data: Data) -> Data {
        guard data.count > 256,
              let compressed = try? (data as NSData).compressed(using: .lzfse) as Data,
              compressed.count + compressedMagic.count < data.count else {
            return data
        }
        return compressedMagic + compressed
    }

    private static func decompressIfNeeded(_ data: Data) -> Data {
        guard data.starts(with: compressedMagic) else {
            return data
        }
        let body = data.dropFirst(compressedMagic.count)
        if let decompressed = try? (Data(body) as NSData).decompressed(using: .lzfse) as Data {
            return decompressed
        }
        return data
    }
}

enum AppGroupResolver {
    static let defaultGroupID = "group.com.phohoccode.iclipvault"
    static let infoPlistKey = "ICVAppGroupID"
    private static let sharedKeychainSuffix = "com.phohoccode.iclipvault.shared"
    private static let dataFolderName = "IClipVaultData"

    private struct ProvisioningInfo {
        let appGroups: [String]
        let keychainGroups: [String]
        let teamIdentifier: String?
    }

    static func resolve(fileManager: FileManager = .default) -> ResolvedVaultContainer {
        let bundleID = Bundle.main.bundleIdentifier ?? "unknown.bundle"
        let prov = readProvisioningInfo()
        let infoPlistGroup = (Bundle.main.object(forInfoDictionaryKey: infoPlistKey) as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let candidates = buildCandidateGroupIDs(
            bundleID: bundleID,
            provisioningGroups: prov.appGroups,
            infoPlistGroup: infoPlistGroup
        )

        // 1. Prefer App Group container if provisioned and accessible.
        for groupID in candidates {
            if let containerURL = fileManager.containerURL(forSecurityApplicationGroupIdentifier: groupID) {
                let dataDir = containerURL.appendingPathComponent(dataFolderName, isDirectory: true)
                if ensureDirectoryExists(at: dataDir, fileManager: fileManager) {
                    let diagnostics = AppGroupDiagnostics(
                        bundleIdentifier: bundleID,
                        storageMode: .appGroup,
                        isUsingSharedAppGroup: true,
                        activeGroupID: groupID,
                        activeKeychainGroup: nil,
                        storageDirectoryPath: dataDir.path,
                        provisioningGroupIDs: prov.appGroups,
                        provisioningKeychainGroups: prov.keychainGroups,
                        teamIdentifier: prov.teamIdentifier,
                        infoPlistGroupID: infoPlistGroup,
                        candidateGroupIDs: candidates
                    )
                    return ResolvedVaultContainer(
                        directoryURL: dataDir,
                        keychainAccessGroup: nil,
                        diagnostics: diagnostics
                    )
                }
            }
        }

        // Prepare local directory (used for migration and fallback).
        let fallbackBase = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        let fallbackDir = fallbackBase.appendingPathComponent(dataFolderName, isDirectory: true)
        _ = ensureDirectoryExists(at: fallbackDir, fileManager: fileManager)

        // 2. Fallback to Shared Keychain (works natively on free Apple IDs via TeamID.* entitlement).
        let keychainCandidates = buildCandidateKeychainGroups(
            bundleID: bundleID,
            provisioningKeychainGroups: prov.keychainGroups,
            teamIdentifier: prov.teamIdentifier
        )

        for kcGroup in keychainCandidates {
            if SharedKeychainHelper.probeAccessGroup(kcGroup) {
                let diagnostics = AppGroupDiagnostics(
                    bundleIdentifier: bundleID,
                    storageMode: .sharedKeychain,
                    isUsingSharedAppGroup: false,
                    activeGroupID: nil,
                    activeKeychainGroup: kcGroup,
                    storageDirectoryPath: fallbackDir.path,
                    provisioningGroupIDs: prov.appGroups,
                    provisioningKeychainGroups: prov.keychainGroups,
                    teamIdentifier: prov.teamIdentifier,
                    infoPlistGroupID: infoPlistGroup,
                    candidateGroupIDs: candidates
                )
                return ResolvedVaultContainer(
                    directoryURL: fallbackDir,
                    keychainAccessGroup: kcGroup,
                    diagnostics: diagnostics
                )
            }
        }

        // 3. Last resort: local container only.
        let diagnostics = AppGroupDiagnostics(
            bundleIdentifier: bundleID,
            storageMode: .localFallback,
            isUsingSharedAppGroup: false,
            activeGroupID: nil,
            activeKeychainGroup: nil,
            storageDirectoryPath: fallbackDir.path,
            provisioningGroupIDs: prov.appGroups,
            provisioningKeychainGroups: prov.keychainGroups,
            teamIdentifier: prov.teamIdentifier,
            infoPlistGroupID: infoPlistGroup,
            candidateGroupIDs: candidates
        )
        return ResolvedVaultContainer(
            directoryURL: fallbackDir,
            keychainAccessGroup: nil,
            diagnostics: diagnostics
        )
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

        for group in provisioningGroups {
            appendUnique(group)
        }

        appendUnique(infoPlistGroup)

        if bundleID != "unknown.bundle" {
            if bundleID.hasSuffix(".keyboard") {
                let stripped = String(bundleID.dropLast(".keyboard".count))
                appendUnique("group.\(stripped)")
            }

            if let range = bundleID.range(of: ".keyboard.") {
                var stripped = bundleID
                stripped.removeSubrange(range.lowerBound..<bundleID.index(before: range.upperBound))
                appendUnique("group.\(stripped)")
            }

            if !bundleID.contains(".keyboard") {
                appendUnique("group.\(bundleID)")
            }
        }

        appendUnique(defaultGroupID)
        return ordered
    }

    private static func buildCandidateKeychainGroups(
        bundleID: String,
        provisioningKeychainGroups: [String],
        teamIdentifier: String?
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

        // Determine Team ID from provisioning profile, keychain-access-groups prefix, or Sideloadly bundle suffix.
        var detectedTeamID = teamIdentifier
        if detectedTeamID == nil {
            for group in provisioningKeychainGroups {
                if let prefix = group.split(separator: ".").first, prefix.count == 10 {
                    detectedTeamID = String(prefix)
                    break
                }
            }
        }
        if detectedTeamID == nil {
            // Sideloadly free IDs often append .TEAMID (10 uppercase alphanumeric chars) to the bundle ID.
            let segments = bundleID.split(separator: ".").map(String.init)
            if let candidate = segments.last(where: { $0.count == 10 && $0.allSatisfy({ $0.isUppercase || $0.isNumber }) }) {
                detectedTeamID = candidate
            }
        }

        // 1. Explicit shared group under the team prefix (matches TEAMID.* wildcard in securityd).
        if let team = detectedTeamID {
            appendUnique("\(team).\(sharedKeychainSuffix)")
        }

        // 2. Exact groups declared in provisioning profile (including literal TEAMID.* if signed as-is).
        for group in provisioningKeychainGroups {
            appendUnique(group)
        }

        if let team = detectedTeamID {
            appendUnique("\(team).*")
        }

        return ordered
    }

    /// Reads `embedded.mobileprovision` (present in sideloaded/development bundles) and extracts
    /// App Groups, Keychain Access Groups, and Team Identifier using standard Foundation plist parsing.
    private static func readProvisioningInfo() -> ProvisioningInfo {
        guard let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
              let data = try? Data(contentsOf: url) else {
            return ProvisioningInfo(appGroups: [], keychainGroups: [], teamIdentifier: nil)
        }

        let startMarker = Data("<plist".utf8)
        let endMarker = Data("</plist>".utf8)

        guard let startRange = data.range(of: startMarker),
              let endRange = data.range(of: endMarker, options: [], in: startRange.lowerBound..<data.endIndex) else {
            return ProvisioningInfo(appGroups: [], keychainGroups: [], teamIdentifier: nil)
        }

        let plistData = data.subdata(in: startRange.lowerBound..<endRange.upperBound)
        guard let plist = try? PropertyListSerialization.propertyList(from: plistData, options: [], format: nil) as? [String: Any] else {
            return ProvisioningInfo(appGroups: [], keychainGroups: [], teamIdentifier: nil)
        }

        let entitlements = plist["Entitlements"] as? [String: Any] ?? [:]
        let appGroups = entitlements["com.apple.security.application-groups"] as? [String] ?? []
        let keychainGroups = entitlements["keychain-access-groups"] as? [String] ?? []

        let teamFromEntitlement = entitlements["com.apple.developer.team-identifier"] as? String
        let teamFromPrefix = (plist["ApplicationIdentifierPrefix"] as? [String])?.first
        let teamFromList = (plist["TeamIdentifier"] as? [String])?.first
        let teamID = teamFromEntitlement ?? teamFromPrefix ?? teamFromList

        return ProvisioningInfo(
            appGroups: appGroups,
            keychainGroups: keychainGroups,
            teamIdentifier: teamID
        )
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
