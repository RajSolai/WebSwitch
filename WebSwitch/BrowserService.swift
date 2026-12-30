//
//  BrowserService.swift
//  WebSwitch
//

import AppKit
import Foundation

struct Browser: Identifiable, Equatable {
    let bundleIdentifier: String
    let name: String
    let appURL: URL
    let icon: NSImage

    var id: String { bundleIdentifier }

    static func == (lhs: Browser, rhs: Browser) -> Bool {
        lhs.bundleIdentifier == rhs.bundleIdentifier && lhs.appURL == rhs.appURL
    }
}

enum BrowserService {
    static let probeURL = URL(string: "https://example.com")!

    static func browsers(for url: URL?) -> [Browser] {
        let target = url ?? probeURL
        var found = applications(opening: target)
        if found.isEmpty, target != probeURL {
            found = applications(opening: probeURL)
        }
        return found
    }

    static func open(_ url: URL, in browser: Browser, completion: @escaping (Error?) -> Void) {
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        NSWorkspace.shared.open([url], withApplicationAt: browser.appURL, configuration: configuration) { _, error in
            DispatchQueue.main.async {
                completion(error)
            }
        }
    }

    private static func applications(opening url: URL) -> [Browser] {
        let ownBundleIdentifier = Bundle.main.bundleIdentifier
        var bestByBundle: [String: Browser] = [:]

        for appURL in NSWorkspace.shared.urlsForApplications(toOpen: url) {
            guard let bundle = Bundle(url: appURL),
                  let bundleIdentifier = bundle.bundleIdentifier,
                  !BrowserOrdering.isOwnApp(bundleIdentifier: bundleIdentifier, ownBundleIdentifier: ownBundleIdentifier)
            else { continue }

            let browser = Browser(
                bundleIdentifier: bundleIdentifier,
                name: displayName(for: appURL, bundle: bundle),
                appURL: appURL,
                icon: NSWorkspace.shared.icon(forFile: appURL.path)
            )

            if let existing = bestByBundle[bundleIdentifier] {
                if BrowserOrdering.installationScore(for: appURL.path) > BrowserOrdering.installationScore(for: existing.appURL.path) {
                    bestByBundle[bundleIdentifier] = browser
                }
            } else {
                bestByBundle[bundleIdentifier] = browser
            }
        }

        return bestByBundle.values.sorted { lhs, rhs in
            BrowserOrdering.nameSortsBefore(lhs.name, rhs.name)
        }
    }

    private static func displayName(for appURL: URL, bundle: Bundle) -> String {
        if let name = bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String, !name.isEmpty {
            return name
        }
        if let name = bundle.object(forInfoDictionaryKey: "CFBundleName") as? String, !name.isEmpty {
            return name
        }
        let fileName = FileManager.default.displayName(atPath: appURL.path)
        return fileName.replacingOccurrences(of: ".app", with: "")
    }
}

enum DefaultBrowser {
    static var isWebSwitchDefault: Bool {
        guard let own = Bundle.main.bundleIdentifier?.lowercased(),
              let current = currentBundleIdentifier()?.lowercased()
        else { return false }
        return current == own
    }

    static func currentBundleIdentifier() -> String? {
        guard let appURL = NSWorkspace.shared.urlForApplication(toOpen: BrowserService.probeURL) else {
            return nil
        }
        return Bundle(url: appURL)?.bundleIdentifier
    }

    static func makeWebSwitchDefault() async throws {
        try await setDefault(scheme: "https")
        try? await setDefault(scheme: "http")
        try? await setDefault(scheme: "ftp")
    }

    static func openSystemSettings() {
        let candidates = [
            "x-apple.systempreferences:com.apple.Desktop-Settings.extension?Desktop",
            "x-apple.systempreferences:com.apple.preference.dock"
        ]
        for candidate in candidates {
            if let url = URL(string: candidate), NSWorkspace.shared.open(url) {
                return
            }
        }
    }

    private static func setDefault(scheme: String) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            NSWorkspace.shared.setDefaultApplication(
                at: Bundle.main.bundleURL,
                toOpenURLsWithScheme: scheme
            ) { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }
}
