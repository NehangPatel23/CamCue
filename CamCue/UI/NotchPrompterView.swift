//
//  NotchPrompterView.swift
//  CamCue
//
//  Created by Nehang Patel on 2/5/26.
//

import SwiftUI
import AppKit

struct NotchPrompterView: View {
  @EnvironmentObject var state: AppState

  var body: some View {
    ZStack {
      RoundedRectangle(cornerRadius: 22, style: .continuous)
        .fill(.black.opacity(0.90))
        .overlay(
          RoundedRectangle(cornerRadius: 22, style: .continuous)
            .stroke(.white.opacity(0.12), lineWidth: 1)
        )

      VStack(spacing: 10) {

        // Top bar controls
        HStack(spacing: 10) {
          Text("CamCue")
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .foregroundStyle(.white.opacity(0.85))

          Spacer()

          Button {
            togglePlay()
          } label: {
            HStack(spacing: 8) {
              Image(systemName: state.prompter.isRunning ? "pause.fill" : "play.fill")
                .font(.system(size: 12, weight: .bold))
              Text(state.prompter.isRunning ? "Pause" : "Play")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
          }
          .buttonStyle(.plain)
          .background(.white.opacity(0.14))
          .foregroundStyle(.white.opacity(0.92))
          .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
          .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
              .stroke(.white.opacity(0.12), lineWidth: 1)
          )

          Button {
            state.prompter.reset()
          } label: {
            Image(systemName: "arrow.counterclockwise")
              .font(.system(size: 12, weight: .bold))
              .padding(.horizontal, 10)
              .padding(.vertical, 7)
          }
          .buttonStyle(.plain)
          .background(.white.opacity(0.10))
          .foregroundStyle(.white.opacity(0.85))
          .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
          .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
              .stroke(.white.opacity(0.10), lineWidth: 1)
          )
        }

        // Scrolling viewport (containerized + scroll wheel scrub)
        PrompterViewport(
          text: state.script.text.isEmpty ? "Paste your script in the main window…" : state.script.text,
          fontSize: state.settings.fontSize,
          lineSpacing: state.settings.lineSpacing,
          followMode: state.settings.followMode,
          guideYRatio: state.settings.guideYRatio,
          position: Binding(
            get: { state.prompter.position },
            set: { state.prompter.setPosition($0) }
          ),
          setMaxPosition: { maxPos in
            state.prompter.setMaxPosition(maxPos)
          }
        )
        .frame(height: 86)

          // Bottom controls (3 clusters)
          HStack(spacing: 0) {

            // ───────────── Speed cluster ─────────────
            HStack(spacing: 10) {
                Text("Speed")
                  .lineLimit(1)
                  .fixedSize(horizontal: true, vertical: false)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.7))

              Slider(value: $state.settings.speedPxPerSec, in: 1...200, step: 1)
                .frame(width: 170)
                .onChange(of: state.settings.speedPxPerSec) { _, newVal in
                  state.prompter.updateSpeed(newVal)
                }

              Text("\(Int(state.settings.speedPxPerSec))")
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundStyle(.white.opacity(0.85))
                .frame(width: 36, alignment: .trailing)
            }

            Spacer(minLength: 18)

            // ───────────── Font cluster ─────────────
            HStack(spacing: 10) {
              Text("Font")
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.7))

              Slider(value: $state.settings.fontSize, in: 14...44, step: 1)
                .frame(width: 150)

              Text("\(Int(state.settings.fontSize))")
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundStyle(.white.opacity(0.85))
                .frame(width: 36, alignment: .trailing)
            }

            Spacer(minLength: 18)

            // ───────────── Follow cluster ─────────────
            Toggle(isOn: $state.settings.followMode) {
              Text("Follow")
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.75))
                .lineLimit(1)
            }
            .toggleStyle(GreenSwitchToggleStyle())
          }

      }
      .padding(.horizontal, 16)
      .padding(.vertical, 12)
    }
    .padding(10)
  }

    
    private struct GreenSwitchToggleStyle: ToggleStyle {
      func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 10) {
          configuration.label

          ZStack {
            Capsule()
              .fill(configuration.isOn ? Color.green.opacity(0.85) : Color.white.opacity(0.18))
              .frame(width: 42, height: 22)

            Circle()
              .fill(Color.white.opacity(0.92))
              .frame(width: 18, height: 18)
              .offset(x: configuration.isOn ? 10 : -10)
              .animation(.easeOut(duration: 0.12), value: configuration.isOn)
          }
          .contentShape(Rectangle())
          .onTapGesture { configuration.isOn.toggle() }
          .accessibilityLabel("Follow")
          .accessibilityValue(configuration.isOn ? "On" : "Off")
        }
      }
    }


    
  private func togglePlay() {
    if state.prompter.isRunning {
      state.prompter.stop()
    } else {
      state.prompter.start(speedPxPerSec: state.settings.speedPxPerSec)
    }
  }
}

// MARK: - Containerized viewport that hard-clips prompter text + follow guide + scroll wheel scrubbing
private struct PrompterViewport: View {
  let text: String
  let fontSize: Double
  let lineSpacing: Double
  let followMode: Bool
  let guideYRatio: Double

  @Binding var position: CGFloat
  let setMaxPosition: (CGFloat) -> Void

  @State private var cachedWidth: CGFloat = 0
  @State private var cachedContentHeight: CGFloat = 0

  var body: some View {
    GeometryReader { geo in
      let innerWidth = Swift.max(0, geo.size.width - 24)
      let viewportHeight = geo.size.height
      let guideY = CGFloat(guideYRatio) * viewportHeight
      let topPad: CGFloat = 10

      // ✅ Use cached height when valid; otherwise compute a fallback so scrolling works immediately
      let cacheValid = cachedContentHeight > 0 && abs(innerWidth - cachedWidth) <= 1
      let contentHeight: CGFloat = cacheValid
        ? cachedContentHeight
        : TextMeasurer.height(
            for: text,
            width: innerWidth,
            fontSize: CGFloat(fontSize),
            lineSpacing: CGFloat(lineSpacing)
          )

      let effectiveTop = followMode ? (guideY + topPad) : topPad
      let maxPos = Swift.max(0, contentHeight + effectiveTop - viewportHeight)

      let displayedOffset: CGFloat = followMode
        ? (guideY - topPad - position)
        : (-position)

      ZStack {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
          .fill(.white.opacity(0.06))
          .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
              .stroke(.white.opacity(0.10), lineWidth: 1)
          )
          .overlay(alignment: .topLeading) {
            if followMode {
              Rectangle()
                .fill(.white.opacity(0.22))
                .frame(height: 1)
                .padding(.top, guideY)
                .padding(.horizontal, 10)
                .allowsHitTesting(false)
            }
          }

        ZStack(alignment: .topLeading) {
          Text(text)
            .font(.system(size: fontSize, weight: .semibold, design: .rounded))
            .foregroundStyle(.white)
            .lineSpacing(lineSpacing)
            .multilineTextAlignment(.leading)
            .lineLimit(nil)
            .fixedSize(horizontal: false, vertical: true)
            .frame(width: innerWidth, alignment: .leading)
            .offset(y: displayedOffset)
            .padding(.horizontal, 12)
            .padding(.top, topPad)
        }
        .transaction { $0.animation = nil }
        .drawingGroup() // smoother motion
        .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        .clipped()

        VStack {
          LinearGradient(colors: [.black.opacity(0.60), .black.opacity(0.0)],
                         startPoint: .top, endPoint: .bottom)
            .frame(height: 16)
          Spacer()
          LinearGradient(colors: [.black.opacity(0.0), .black.opacity(0.60)],
                         startPoint: .top, endPoint: .bottom)
            .frame(height: 16)
        }
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .allowsHitTesting(false)
      }
      .overlay(
        ScrollWheelCatcher { deltaY in
          let scale: CGFloat = 1.2
          let next = position - (deltaY * scale)
          let clamped = Swift.max(0, Swift.min(next, maxPos))
          position = floor(clamped)
        }
        .contentShape(Rectangle())
      )
      .onAppear { setMaxPosition(maxPos) }
      .onChange(of: maxPos) { _, newVal in setMaxPosition(newVal) }

      // ✅ Cache height only when inputs change (not every frame)
      .task(id: cacheKey(width: innerWidth)) {
        guard innerWidth > 0 else { return }
        cachedWidth = innerWidth
        cachedContentHeight = TextMeasurer.height(
          for: text,
          width: innerWidth,
          fontSize: CGFloat(fontSize),
          lineSpacing: CGFloat(lineSpacing)
        )
      }
    }
  }

  private func cacheKey(width: CGFloat) -> String {
    // Width + text + typography changes trigger a recalculation
    "\(Int(width))|\(text.hashValue)|\(Int(fontSize))|\(Int(lineSpacing))|\(followMode)"
  }
}

