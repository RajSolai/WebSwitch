//
//  LinkPresentation.swift
//  WebSwitch
//

import Foundation

enum LinkPresentation {
    static func title(for url: URL) -> String {
        if url.isFileURL {
            let name = url.lastPathComponent
            return name.isEmpty ? "Local file" : name
        }

        if let host = url.host, !host.isEmpty {
            return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
        }

        if let scheme = url.scheme, !scheme.isEmpty {
            return scheme.uppercased()
        }

        return "Link"
    }

    static func detail(for url: URL) -> String {
        if url.isFileURL {
            return url.path
        }
        return url.absoluteString
    }
}

enum BrowserOrdering {
    static func isOwnApp(bundleIdentifier: String, ownBundleIdentifier: String?) -> Bool {
        guard let ownBundleIdentifier, !ownBundleIdentifier.isEmpty else { return false }
        return bundleIdentifier.caseInsensitiveCompare(ownBundleIdentifier) == .orderedSame
    }

    static func shortcutLabel(for index: Int) -> String? {
        guard (0..<9).contains(index) else { return nil }
        return String(index + 1)
    }

    static func preferredIndex(bundleIdentifiers: [String], lastUsed: String?) -> Int {
        guard let lastUsed, !lastUsed.isEmpty else { return 0 }
        return bundleIdentifiers.firstIndex {
            $0.caseInsensitiveCompare(lastUsed) == .orderedSame
        } ?? 0
    }

    static func installationScore(for path: String) -> Int {
        if path.hasPrefix("/Applications/") { return 3 }
        if path.hasPrefix("/System/") || path.contains("/Applications/") { return 2 }
        return 1
    }

    static func nameSortsBefore(_ lhs: String, _ rhs: String) -> Bool {
        let leftSafari = lhs.caseInsensitiveCompare("Safari") == .orderedSame
        let rightSafari = rhs.caseInsensitiveCompare("Safari") == .orderedSame
        if leftSafari != rightSafari { return leftSafari }
        return lhs.localizedCaseInsensitiveCompare(rhs) == .orderedAscending
    }

    static func sortedNames(_ names: [String]) -> [String] {
        names.sorted(by: nameSortsBefore)
    }
}
