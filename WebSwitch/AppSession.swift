//
//  AppSession.swift
//  WebSwitch
//

import AppKit
import Combine
import Foundation

enum AppPreferences {
    private static let onboardingKey = "hasCompletedOnboarding"
    private static let lastBrowserKey = "lastBrowserBundleID"

    static var resetRequested: Bool {
        ProcessInfo.processInfo.arguments.contains("--reset-onboarding")
    }

    static var previewURL: URL? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "--preview-url"),
              arguments.indices.contains(index + 1)
        else { return nil }
        return URL(string: arguments[index + 1])
    }

    static var hasCompletedOnboarding: Bool {
        get { UserDefaults.standard.bool(forKey: onboardingKey) }
        set { UserDefaults.standard.set(newValue, forKey: onboardingKey) }
    }

    static var lastBrowserBundleID: String? {
        get { UserDefaults.standard.string(forKey: lastBrowserKey) }
        set { UserDefaults.standard.set(newValue, forKey: lastBrowserKey) }
    }

    static func resetOnboarding() {
        UserDefaults.standard.removeObject(forKey: onboardingKey)
    }
}

@MainActor
final class AppSession: ObservableObject {
    static let shared = AppSession()

    @Published var incomingURL: URL?
    @Published var browsers: [Browser] = []
    @Published var hasCompletedOnboarding: Bool
    @Published var isDefaultBrowser: Bool
    @Published var launchSettled = false
    @Published var openError: String?

    private init() {
        hasCompletedOnboarding = AppPreferences.hasCompletedOnboarding
        isDefaultBrowser = DefaultBrowser.isWebSwitchDefault
        browsers = BrowserService.browsers(for: nil)
    }

    var showsPicker: Bool { incomingURL != nil }

    func prepareLaunch() {
        if AppPreferences.resetRequested {
            AppPreferences.resetOnboarding()
            hasCompletedOnboarding = false
        }
        if let previewURL = AppPreferences.previewURL {
            receive(previewURL)
        }
        refreshDefaultBrowserStatus()
        browsers = BrowserService.browsers(for: incomingURL)
    }

    func receive(_ url: URL) {
        incomingURL = url
        openError = nil
        browsers = BrowserService.browsers(for: url)
        launchSettled = true
    }

    func settleLaunchIfNeeded() {
        guard !launchSettled else { return }
        launchSettled = true
        refreshDefaultBrowserStatus()
        if browsers.isEmpty {
            browsers = BrowserService.browsers(for: nil)
        }
    }

    func completeOnboarding() {
        AppPreferences.hasCompletedOnboarding = true
        hasCompletedOnboarding = true
        refreshDefaultBrowserStatus()
    }

    func refreshDefaultBrowserStatus() {
        isDefaultBrowser = DefaultBrowser.isWebSwitchDefault
    }

    func rememberBrowser(_ browser: Browser) {
        AppPreferences.lastBrowserBundleID = browser.bundleIdentifier
    }
}
