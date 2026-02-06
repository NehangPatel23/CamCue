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
  @Published var script: ScriptDoc = ScriptDoc(text: "Paste your script here…")
  @Published var settings: PrompterSettings = PrompterSettings()

  @Published var isNotchVisible: Bool = false
  @Published var isFloatingVisible: Bool = false

  // ✅ Remember last mode
  @Published var lastMode: PrompterMode = .notch

  let prompter = PrompterEngine()

  private var cancellables = Set<AnyCancellable>()

  init() {
    // Forward nested engine updates so SwiftUI refreshes properly
    prompter.objectWillChange
      .sink { [weak self] _ in self?.objectWillChange.send() }
      .store(in: &cancellables)
  }
}

enum PrompterMode: String, Codable {
  case notch
  case floating
}
