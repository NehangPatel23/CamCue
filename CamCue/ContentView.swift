//
//  ContentView.swift
//  CamCue
//
//  Created by Nehang Patel on 2/5/26.
//

import SwiftUI

struct ContentView: View {
  @EnvironmentObject var state: AppState

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {

        HStack(spacing: 12) {
          Button("Show Notch") {
            WindowManager.shared.showNotch(state: state)
          }

          Button("Show Floating") {
            WindowManager.shared.showFloating(state: state)
          }

          Button("Hide All") {
            WindowManager.shared.hideAll(state: state)
          }

          Spacer()

          Toggle("Discreet Mode", isOn: $state.settings.discreetMode)
            .toggleStyle(.switch)
            .frame(width: 180)
        }

      TextEditor(text: $state.script.text)
        .font(.system(size: 15, design: .rounded))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(8)
        .background(.gray.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    .padding()
  }
}
