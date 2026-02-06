import SwiftUI
import AppKit

struct ScrollWheelCatcher: NSViewRepresentable {
  var onScroll: (CGFloat) -> Void

  func makeNSView(context: Context) -> NSView {
    let v = ScrollCatcherView()
    v.onScroll = onScroll
    v.wantsLayer = true
    v.layer?.backgroundColor = NSColor.clear.cgColor
    return v
  }

  func updateNSView(_ nsView: NSView, context: Context) {
    (nsView as? ScrollCatcherView)?.onScroll = onScroll
  }
}

final class ScrollCatcherView: NSView {
  var onScroll: ((CGFloat) -> Void)?

  override var acceptsFirstResponder: Bool { true }

  override func scrollWheel(with event: NSEvent) {
    onScroll?(event.scrollingDeltaY)
  }

  // ✅ Let clicks pass through
  override func mouseDown(with event: NSEvent) { }
  override func mouseUp(with event: NSEvent) { }
  override func rightMouseDown(with event: NSEvent) { }
  override func otherMouseDown(with event: NSEvent) { }
}
