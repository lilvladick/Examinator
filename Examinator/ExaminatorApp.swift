//
//  ExaminatorApp.swift
//  Examinator
//
//  Created by Владислав Кириллов on 16.12.2025.
//

import SwiftUI

@main
struct ExaminatorApp: App {
    init() {
        _ = PhoneSessionManager.shared  
    }
    
    var body: some Scene {
        WindowGroup {
            //HardQuizView()
            TabBarView()
            //QuizRootView()
            //    .background(.ultraThinMaterial)
        }
    }
}
