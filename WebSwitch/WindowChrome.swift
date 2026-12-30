//
//  WindowChrome.swift
//  WebSwitch
//

import AppKit
import SwiftUI

enum WindowMode: Equatable {
    case setup
    case picker
}

struct WindowChrome: NSViewRepresentable {
    var mode: WindowMode

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            configure(view.window, coordinator: context.coordinator)
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async {
            configure(nsView.window, coordinator: context.coordinator)
        }
    }

    private func configure(_ window: NSWindow?, coordinator: Coordinator) {
        guard let window else { return }

        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.isReleasedWhenClosed = false

        switch mode {
        case .setup:
            window.level = .normal
            window.styleMask.insert([.titled, .closable, .miniaturizable])
            window.styleMask.remove(.resizable)
            window.standardWindowButton(.closeButton)?.isHidden = false
            window.standardWindowButton(.miniaturizeButton)?.isHidden = false
            window.standardWindowButton(.zoomButton)?.isHidden = true
            window.backgroundColor = .windowBackgroundColor
            window.isOpaque = true
            window.hasShadow = true
            window.collectionBehavior = [.moveToActiveSpace]
        case .picker:
            window.level = .floating
            window.styleMask.insert(.fullSizeContentView)
            window.styleMask.remove(.resizable)
            window.standardWindowButton(.closeButton)?.isHidden = true
            window.standardWindowButton(.miniaturizeButton)?.isHidden = true
            window.standardWindowButton(.zoomButton)?.isHidden = true
            window.backgroundColor = .clear
            window.isOpaque = false
            window.hasShadow = true
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        }

        if coordinator.lastMode != mode {
            coordinator.lastMode = mode
            center(window, preferMouseScreen: mode == .picker)
            NSApp.activate(ignoringOtherApps: true)
            window.makeKeyAndOrderFront(nil)
        }
    }

    private func center(_ window: NSWindow, preferMouseScreen: Bool) {
        let screen: NSScreen?
        if preferMouseScreen {
            let mouse = NSEvent.mouseLocation
            screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) } ?? NSScreen.main
        } else {
            screen = NSScreen.main
        }
        guard let screen else {
            window.center()
            return
        }

        let visible = screen.visibleFrame
        let size = window.frame.size
        let origin = NSPoint(
            x: visible.midX - size.width / 2,
            y: visible.midY - size.height / 2 + (preferMouseScreen ? 36 : 0)
        )
        window.setFrameOrigin(origin)
    }

    final class Coordinator {
        var lastMode: WindowMode?
    }
}
