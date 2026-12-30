//
//  WebSwitchTests.swift
//  WebSwitchTests
//

import Foundation
import Testing
@testable import WebSwitch

struct WebSwitchTests {
    @Test func linkTitleUsesHostWithoutWWW() {
        let url = URL(string: "https://www.github.com/RajSolai/WebSwitch")!
        #expect(LinkPresentation.title(for: url) == "github.com")
        #expect(LinkPresentation.detail(for: url) == url.absoluteString)
    }

    @Test func linkTitleUsesFileName() {
        let url = URL(fileURLWithPath: "/tmp/notes.html")
        #expect(LinkPresentation.title(for: url) == "notes.html")
        #expect(LinkPresentation.detail(for: url) == "/tmp/notes.html")
    }

    @Test func ownAppIsExcludedRegardlessOfCase() {
        #expect(BrowserOrdering.isOwnApp(
            bundleIdentifier: "io.github.RajSolai.WebSwitch",
            ownBundleIdentifier: "io.github.rajsolai.webswitch"
        ))
        #expect(!BrowserOrdering.isOwnApp(
            bundleIdentifier: "com.apple.Safari",
            ownBundleIdentifier: "io.github.RajSolai.WebSwitch"
        ))
    }

    @Test func safariSortsFirstThenAlphabetical() {
        let names = BrowserOrdering.sortedNames(["Google Chrome", "Safari", "Brave Browser"])
        #expect(names == ["Safari", "Brave Browser", "Google Chrome"])
    }

    @Test func shortcutLabelsCoverTheFirstNineBrowsers() {
        #expect(BrowserOrdering.shortcutLabel(for: 0) == "1")
        #expect(BrowserOrdering.shortcutLabel(for: 8) == "9")
        #expect(BrowserOrdering.shortcutLabel(for: 9) == nil)
    }

    @Test func lastUsedBrowserIsPreselected() {
        let identifiers = ["com.apple.Safari", "com.google.Chrome", "com.brave.Browser"]
        #expect(BrowserOrdering.preferredIndex(bundleIdentifiers: identifiers, lastUsed: "com.google.Chrome") == 1)
        #expect(BrowserOrdering.preferredIndex(bundleIdentifiers: identifiers, lastUsed: "missing") == 0)
        #expect(BrowserOrdering.preferredIndex(bundleIdentifiers: identifiers, lastUsed: nil) == 0)
    }

    @Test func applicationsFolderWinsOverOtherCopies() {
        #expect(BrowserOrdering.installationScore(for: "/Applications/Google Chrome.app") == 3)
        #expect(BrowserOrdering.installationScore(for: "/System/Applications/Safari.app") == 2)
        #expect(BrowserOrdering.installationScore(for: "/Users/me/Downloads/Chrome.app") == 1)
    }
}
