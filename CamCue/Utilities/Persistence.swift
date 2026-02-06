//
//  Persistence.swift
//  CamCue
//
//  Created by Nehang Patel on 2/6/26.
//


import Foundation

enum Persistence {
  private static let settingsKey = "camcue.settings.v1"
  private static let lastModeKey = "camcue.lastMode.v1"

  static func saveSettings(_ settings: PrompterSettings) {
    do {
      let data = try JSONEncoder().encode(settings)
      UserDefaults.standard.set(data, forKey: settingsKey)
    } catch {
      print("Failed to save settings:", error)
    }
  }

  static func loadSettings() -> PrompterSettings? {
    guard let data = UserDefaults.standard.data(forKey: settingsKey) else {
      return nil
    }
    do {
      return try JSONDecoder().decode(PrompterSettings.self, from: data)
    } catch {
      print("Failed to load settings:", error)
      return nil
    }
  }

  static func saveLastMode(_ mode: PrompterMode) {
    UserDefaults.standard.set(mode.rawValue, forKey: lastModeKey)
  }

  static func loadLastMode() -> PrompterMode? {
    guard let raw = UserDefaults.standard.string(forKey: lastModeKey) else {
      return nil
    }
    return PrompterMode(rawValue: raw)
  }
}
