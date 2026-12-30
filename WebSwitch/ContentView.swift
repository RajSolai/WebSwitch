//
//  ContentView.swift
//  WebSwitch
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var session: AppSession

    var body: some View {
        Group {
            if let url = session.incomingURL {
                BrowserPickerView(url: url)
            } else if session.launchSettled {
                SetupView()
            } else {
                Color.clear
                    .frame(width: 480, height: 240)
                    .background(WindowChrome(mode: .setup))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                            session.settleLaunchIfNeeded()
                        }
                    }
            }
        }
        .onAppear {
            session.prepareLaunch()
            if session.incomingURL != nil {
                session.launchSettled = true
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppSession.shared)
}
