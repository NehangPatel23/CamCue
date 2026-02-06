//
//  AppState.swift
//  CamCue
//
//  Created by Nehang Patel on 2/5/26.
//


import SwiftUI
import Combine

@MainActor
final class AppState: ObservableObject {
  @Published var script: ScriptDoc = ScriptDoc()

  @Published var settings: PrompterSettings
  @Published var lastMode: PrompterMode

  @Published var isNotchVisible: Bool = false
  @Published var isFloatingVisible: Bool = false

  let prompter = PrompterEngine()

  private var cancellables = Set<AnyCancellable>()

  init() {
    // Load persisted state
    self.settings = Persistence.loadSettings() ?? PrompterSettings()
    self.lastMode = Persistence.loadLastMode() ?? .notch

    // Forward nested engine updates so SwiftUI refreshes properly
    prompter.objectWillChange
      .sink { [weak self] _ in self?.objectWillChange.send() }
      .store(in: &cancellables)

    // Auto-save settings when they change
    $settings
      .removeDuplicates()
      .debounce(for: .milliseconds(200), scheduler: RunLoop.main)
      .sink { settings in
        Persistence.saveSettings(settings)
      }
      .store(in: &cancellables)

    // Auto-save last mode when it changes
    $lastMode
      .removeDuplicates()
      .sink { mode in
        Persistence.saveLastMode(mode)
      }
      .store(in: &cancellables)
  }
}
