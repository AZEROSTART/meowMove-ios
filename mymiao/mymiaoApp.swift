//
//  mymiaoApp.swift
//  mymiao
//

import SwiftUI

@main
struct mymiaoApp: App {
    @StateObject private var authManager = AuthManager.shared

    init() {
        // Wire token provider so APIClient can attach Bearer header without a circular dependency
        APIClient.shared.tokenProvider = { AuthManager.shared.accessToken }
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if authManager.isLoggedIn {
                    MainTabView()
                        .environmentObject(authManager)
                } else {
                    LoginView()
                        .environmentObject(authManager)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: authManager.isLoggedIn)
        }
    }
}
