//
//  CamCueApp.swift
//  CamCue
//
//  Created by Nehang Patel on 2/5/26.
//

import SwiftUI

@main
struct CamCueApp: App {
  @StateObject private var state = AppState()

  var body: some Scene {
    WindowGroup {
      ContentView()
        .environmentObject(state)
        .onAppear {
          EventTapHotkeyManager.shared.start(state: state)

          DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            WindowManager.shared.showLastMode(state: state)
          }
        }
    }
  }
}

