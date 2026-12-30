//
//  SetupView.swift
//  WebSwitch
//

import AppKit
import SwiftUI

struct SetupView: View {
    @EnvironmentObject private var session: AppSession
    @State private var isSettingDefault = false
    @State private var statusMessage: String?

    private var isOnboarding: Bool { !session.hasCompletedOnboarding }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            if isOnboarding {
                steps
                    .padding(.top, 28)
            } else {
                readyCopy
                    .padding(.top, 22)
            }

            browserStrip
                .padding(.top, 26)

            statusCard
                .padding(.top, 22)

            actions
                .padding(.top, 22)

            footer
                .padding(.top, 16)
        }
        .padding(.horizontal, 32)
        .padding(.top, 36)
        .padding(.bottom, 28)
        .frame(width: 480)
        .background(WindowChrome(mode: .setup))
        .accessibilityIdentifier("setup")
        .onAppear {
            session.refreshDefaultBrowserStatus()
            session.browsers = BrowserService.browsers(for: nil)
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            session.refreshDefaultBrowserStatus()
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 16) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: Bundle.main.bundlePath))
                .resizable()
                .interpolation(.high)
                .frame(width: 64, height: 64)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text("WebSwitch")
                    .font(.system(size: 28, weight: .semibold))
                Text(isOnboarding ? "Choose a browser every time you open a link." : "WebSwitch is ready.")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 14) {
            step(number: "1", title: "Set WebSwitch as your default browser", detail: "macOS will ask you to confirm the change.")
            step(number: "2", title: "Open a link from any app", detail: "Mail, Messages, and other apps will hand the link to WebSwitch.")
            step(number: "3", title: "Pick the browser you want", detail: "The link opens there, and WebSwitch gets out of the way.")
        }
    }

    private var readyCopy: some View {
        Text("Open a link and WebSwitch will ask which browser should take it.")
            .font(.system(size: 14))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var browserStrip: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(session.browsers.isEmpty ? "No other browsers found" : "Browsers on this Mac")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.4)

            if session.browsers.isEmpty {
                Text("Install Safari, Chrome, or another browser, then open WebSwitch again.")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            } else {
                HStack(spacing: 14) {
                    ForEach(session.browsers.prefix(6)) { browser in
                        VStack(spacing: 6) {
                            Image(nsImage: browser.icon)
                                .resizable()
                                .interpolation(.high)
                                .frame(width: 36, height: 36)
                            Text(browser.name)
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                                .multilineTextAlignment(.center)
                                .frame(width: 84)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(browser.name)
                    }
                    if session.browsers.count > 6 {
                        Text("+\(session.browsers.count - 6)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
            }
        }
    }

    private var statusCard: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: session.isDefaultBrowser ? "checkmark.circle.fill" : "circle.dashed")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(session.isDefaultBrowser ? Color.green : Color.secondary)
                .padding(.top, 1)

            VStack(alignment: .leading, spacing: 3) {
                Text(session.isDefaultBrowser ? "WebSwitch is your default browser" : "WebSwitch is not the default browser yet")
                    .font(.system(size: 13, weight: .medium))
                Text(statusMessage ?? (session.isDefaultBrowser
                    ? "Links will open here so you can choose where they go."
                    : "Set it as the default so every link can ask which browser to use."))
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.primary.opacity(0.04))
        )
    }

    private var actions: some View {
        VStack(spacing: 10) {
            if session.isDefaultBrowser {
                Button {
                    finish()
                } label: {
                    Text(isOnboarding ? "Continue" : "Done")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .keyboardShortcut(.defaultAction)
            } else {
                Button {
                    Task { await setAsDefault() }
                } label: {
                    if isSettingDefault {
                        ProgressView()
                            .controlSize(.small)
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Set as Default Browser")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .keyboardShortcut(.defaultAction)
                .disabled(isSettingDefault)

                Button(isOnboarding ? "I’ll set this up later" : "Open System Settings") {
                    if isOnboarding {
                        finish()
                    } else {
                        DefaultBrowser.openSystemSettings()
                    }
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
            }
        }
    }

    private var footer: some View {
        Text("You can change this later in System Settings.")
            .font(.system(size: 11))
            .foregroundStyle(.tertiary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func step(number: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color.accentColor)
                .frame(width: 24, height: 24)
                .background(Color.accentColor.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                Text(detail)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func finish() {
        if session.hasCompletedOnboarding {
            NSApp.terminate(nil)
            return
        }
        session.completeOnboarding()
    }

    private func setAsDefault() async {
        isSettingDefault = true
        statusMessage = nil
        defer { isSettingDefault = false }

        do {
            try await DefaultBrowser.makeWebSwitchDefault()
            session.refreshDefaultBrowserStatus()
            if session.isDefaultBrowser {
                statusMessage = "Links will open here so you can choose where they go."
            } else {
                statusMessage = "macOS is still using another browser. Confirm the prompt, or set WebSwitch in System Settings."
            }
        } catch {
            session.refreshDefaultBrowserStatus()
            statusMessage = "The default browser did not change. You can set WebSwitch in System Settings → Desktop & Dock."
        }
    }
}
