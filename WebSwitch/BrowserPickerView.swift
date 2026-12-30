//
//  BrowserPickerView.swift
//  WebSwitch
//

import AppKit
import SwiftUI

struct BrowserPickerView: View {
    @EnvironmentObject private var session: AppSession
    let url: URL

    @State private var selectedIndex = 0
    @State private var hoveredIndex: Int?
    @State private var isOpening = false
    @FocusState private var pickerFocused: Bool

    private var browsers: [Browser] { session.browsers }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            if browsers.isEmpty {
                emptyState
            } else {
                browserRow
            }
            footer
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .frame(width: pickerWidth)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
        .padding(10)
        .background(WindowChrome(mode: .picker))
        .focusable()
        .focused($pickerFocused)
        .focusEffectDisabled()
        .onAppear(perform: prepare)
        .onExitCommand(perform: cancel)
        .onMoveCommand(perform: move)
        .onKeyPress(.return) {
            openSelected()
            return .handled
        }
        .onKeyPress(characters: CharacterSet(charactersIn: "123456789")) { press in
            guard let number = Int(press.characters), browsers.indices.contains(number - 1) else {
                return .ignored
            }
            selectedIndex = number - 1
            openSelected()
            return .handled
        }
        .accessibilityIdentifier("browser-picker")
    }

    private var pickerWidth: CGFloat {
        let visible = CGFloat(min(max(browsers.count, 1), 6))
        return max(440, visible * 108 + 48)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Open in")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.5)

            Text(LinkPresentation.title(for: url))
                .font(.system(size: 20, weight: .semibold))
                .lineLimit(1)

            Text(LinkPresentation.detail(for: url))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.middle)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var browserRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(browsers.enumerated()), id: \.element.id) { index, browser in
                    browserButton(browser, index: index)
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var emptyState: some View {
        Text("No browser is available to open this link.")
            .font(.system(size: 13))
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 18)
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let openError = session.openError {
                Text(openError)
                    .font(.system(size: 12))
                    .foregroundStyle(.red)
            }

            Text(browsers.isEmpty ? "Esc to close" : "1–\(min(browsers.count, 9)) or arrows to choose  ·  Return to open  ·  Esc to cancel")
                .font(.system(size: 11))
                .foregroundStyle(.tertiary)
        }
    }

    private func browserButton(_ browser: Browser, index: Int) -> some View {
        let isSelected = index == selectedIndex
        let isHovered = index == hoveredIndex

        return Button {
            selectedIndex = index
            open(browser)
        } label: {
            VStack(spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    Image(nsImage: browser.icon)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: 48, height: 48)
                        .shadow(color: .black.opacity(0.12), radius: 6, y: 2)

                    if let shortcut = BrowserOrdering.shortcutLabel(for: index) {
                        Text(shortcut)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.secondary)
                            .frame(width: 16, height: 16)
                            .background(.ultraThinMaterial, in: Circle())
                            .offset(x: 6, y: -6)
                    }
                }

                Text(browser.name)
                    .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .frame(width: 84)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isSelected ? Color.accentColor.opacity(0.16) : (isHovered ? Color.primary.opacity(0.06) : Color.clear))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isSelected ? Color.accentColor.opacity(0.8) : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .disabled(isOpening)
        .onHover { hovering in
            hoveredIndex = hovering ? index : (hoveredIndex == index ? nil : hoveredIndex)
            if hovering { selectedIndex = index }
        }
        .accessibilityLabel(browser.name)
        .accessibilityHint("Opens the link in \(browser.name)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func prepare() {
        session.browsers = BrowserService.browsers(for: url)
        selectedIndex = BrowserOrdering.preferredIndex(
            bundleIdentifiers: session.browsers.map(\.bundleIdentifier),
            lastUsed: AppPreferences.lastBrowserBundleID
        )
        pickerFocused = true
    }

    private func move(_ direction: MoveCommandDirection) {
        guard !browsers.isEmpty else { return }
        switch direction {
        case .left, .up:
            selectedIndex = (selectedIndex - 1 + browsers.count) % browsers.count
        case .right, .down:
            selectedIndex = (selectedIndex + 1) % browsers.count
        default:
            break
        }
    }

    private func openSelected() {
        guard browsers.indices.contains(selectedIndex) else { return }
        open(browsers[selectedIndex])
    }

    private func open(_ browser: Browser) {
        guard !isOpening else { return }
        isOpening = true
        session.openError = nil
        BrowserService.open(url, in: browser) { error in
            if let error {
                isOpening = false
                session.openError = "Couldn’t open \(browser.name). \(error.localizedDescription)"
                return
            }
            session.rememberBrowser(browser)
            NSApp.terminate(nil)
        }
    }

    private func cancel() {
        NSApp.terminate(nil)
    }
}
