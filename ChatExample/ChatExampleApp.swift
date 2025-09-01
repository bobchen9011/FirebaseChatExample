//
//  ChatExampleApp.swift
//  ChatExample
//
//  Created by BBOB on 2025/9/1.
//

import SwiftUI
import Firebase
import GoogleSignIn

@main
struct ChatExampleApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    
    init() {
        // Configure Firebase
        FirebaseApp.configure()

        

    }
    
    var body: some Scene {
        WindowGroup {
            Group {
                if authViewModel.isAuthenticated {
                    MainTabView()
                        .environmentObject(authViewModel)
                } else {
                    OnBoardingView()
                        .environmentObject(authViewModel)
                }
            }
        }
    }
}
