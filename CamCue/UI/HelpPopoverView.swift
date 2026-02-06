//
//  HelpPopoverView.swift
//  CamCue
//
//  Created by Nehang Patel on 2/6/26.
//


import SwiftUI

struct HelpPopoverView: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 14) {

      HStack(spacing: 10) {
        Image(systemName: "questionmark.circle.fill")
          .font(.system(size: 18, weight: .semibold))
        Text("CamCue Help")
          .font(.system(size: 16, weight: .semibold, design: .rounded))
      }
      .foregroundStyle(.primary)

      Divider()

      Group {
        Text("Quick Start")
          .font(.headline)

        VStack(alignment: .leading, spacing: 8) {
          Text("1. Paste your script into the editor.")
          Text("2. Press Space (when hidden) or Cmd+Enter (in the editor) to show the prompter and start.")
          Text("3. Adjust Speed / Font Size in the prompter UI.")
          Text("4. Scroll (trackpad/wheel) to scrub while playing or paused.")
        }
        .foregroundStyle(.secondary)
      }

      Divider()

      Group {
        Text("Hotkeys")
          .font(.headline)

        HotkeyRow(keys: "Space", action: "Show prompter + start (when hidden) / Play–Pause (when visible)")
        HotkeyRow(keys: "Esc", action: "Hide prompter")
        HotkeyRow(keys: "R", action: "Reset to top (when visible)")
        HotkeyRow(keys: "← / →", action: "Font size − / + (when visible)")
        HotkeyRow(keys: "↑ / ↓", action: "Speed − / + (when visible)")
        HotkeyRow(keys: "Cmd + Enter", action: "Show + start / Play–Pause (from editor)")
        HotkeyRow(keys: "Cmd + Shift + Enter", action: "Show + reset + start (from editor)")
      }

      Divider()

      Group {
        Text("Modes")
          .font(.headline)

        VStack(alignment: .leading, spacing: 8) {
          Text("• Notch: compact prompter near the notch area.")
          Text("• Floating: movable window for flexible placement.")
        }
        .foregroundStyle(.secondary)
      }
        
        Divider()
        Text("CamCue remembers your last mode and settings.")

      Spacer(minLength: 0)
    }
    .padding(14)
    .frame(width: 420)
  }
}

private struct HotkeyRow: View {
  let keys: String
  let action: String

  var body: some View {
    HStack(alignment: .top, spacing: 10) {
      Text(keys)
        .font(.system(size: 12, weight: .semibold, design: .monospaced))
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .background(.gray.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

      Text(action)
        .font(.system(size: 13, design: .rounded))
        .foregroundStyle(.secondary)

      Spacer(minLength: 0)
    }
  }
}
