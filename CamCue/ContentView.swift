//
//  ContentView.swift
//  CamCue
//
//  Created by Nehang Patel on 2/5/26.
//

import SwiftUI

struct ContentView: View {
  @EnvironmentObject var state: AppState
  @State private var showingHelp: Bool = false

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {

        HStack(spacing: 12) {
          Button("Show Notch") { WindowManager.shared.showNotch(state: state) }
          Button("Show Floating") { WindowManager.shared.showFloating(state: state) }
          Button("Hide All") { WindowManager.shared.hideAll(state: state) }

          Spacer()

          Button {
            showingHelp.toggle()
          } label: {
            Image(systemName: "questionmark.circle")
              .font(.system(size: 16, weight: .semibold))
          }
          .buttonStyle(.plain)
          .foregroundStyle(.secondary)
          .popover(isPresented: $showingHelp, arrowEdge: .top) {
            HelpPopoverView()
          }

          Toggle("Discreet Mode", isOn: $state.settings.discreetMode)
            .toggleStyle(.switch)
            .frame(width: 180)
        }


        PromptTextView(
          text: $state.script.text,
          placeholder: "Paste your script here…",
          font: .systemFont(ofSize: 15, weight: .regular),
          selectAllOnFirstFocus: true,
          onCmdEnter: {
            let visible = state.isNotchVisible || state.isFloatingVisible
            if visible {
              if state.prompter.isRunning {
                state.prompter.stop()
              } else {
                state.prompter.start(speedPxPerSec: state.settings.speedPxPerSec)
              }
            } else {
              WindowManager.shared.showLastMode(state: state)
              state.prompter.start(speedPxPerSec: state.settings.speedPxPerSec)
            }
          },
          onCmdShiftEnter: {
            let visible = state.isNotchVisible || state.isFloatingVisible
            if !visible {
              WindowManager.shared.showLastMode(state: state)
            }
            state.prompter.reset()
            state.prompter.start(speedPxPerSec: state.settings.speedPxPerSec)
          }
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(.gray.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    .padding()
  }
}
