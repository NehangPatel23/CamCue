//
//  PromptTextView.swift
//  CamCue
//
//  Created by Nehang Patel on 2/6/26.
//

import SwiftUI
import AppKit

struct PromptTextView: NSViewRepresentable {
  @Binding var text: String
  let placeholder: String
  let font: NSFont

  var selectAllOnFirstFocus: Bool = true
  var onCmdEnter: (() -> Void)? = nil
  var onCmdShiftEnter: (() -> Void)? = nil

  func makeNSView(context: Context) -> NSScrollView {
    let scrollView = NSScrollView()
    scrollView.drawsBackground = false
    scrollView.hasVerticalScroller = true
    scrollView.hasHorizontalScroller = false
    scrollView.autohidesScrollers = true
    scrollView.borderType = .noBorder

    let textView = InterceptingTextView()
    textView.isRichText = false
    textView.allowsUndo = true
    textView.isEditable = true
    textView.isSelectable = true
    textView.importsGraphics = false
    textView.isAutomaticQuoteSubstitutionEnabled = false
    textView.isAutomaticDashSubstitutionEnabled = false
    textView.isAutomaticSpellingCorrectionEnabled = false
    textView.isAutomaticTextCompletionEnabled = false
    textView.font = font

    textView.textContainer?.widthTracksTextView = true
    textView.textContainer?.heightTracksTextView = false
    textView.isHorizontallyResizable = false
    textView.isVerticallyResizable = true
    textView.autoresizingMask = [.width]
    textView.drawsBackground = false

    textView.delegate = context.coordinator
    textView.string = text

    // Wire key handlers (no ding)
    textView.onCmdEnter = { [weak coordinator = context.coordinator] in
      coordinator?.handleCmdEnter()
    }
    textView.onCmdShiftEnter = { [weak coordinator = context.coordinator] in
      coordinator?.handleCmdShiftEnter()
    }

    // Placeholder label inside NSTextView (perfect alignment)
    let placeholderField = NSTextField(labelWithString: placeholder)
    placeholderField.textColor = NSColor.secondaryLabelColor
    placeholderField.font = font
    placeholderField.backgroundColor = .clear
    placeholderField.isBordered = false
    placeholderField.isEditable = false
    placeholderField.isSelectable = false
    placeholderField.maximumNumberOfLines = 1
    placeholderField.lineBreakMode = .byTruncatingTail

    textView.addSubview(placeholderField)
    placeholderField.translatesAutoresizingMaskIntoConstraints = false

    let inset = textView.textContainerInset
    let pad = textView.textContainer?.lineFragmentPadding ?? 0

    NSLayoutConstraint.activate([
      placeholderField.leadingAnchor.constraint(equalTo: textView.leadingAnchor, constant: inset.width + pad),
      placeholderField.topAnchor.constraint(equalTo: textView.topAnchor, constant: inset.height),
      placeholderField.trailingAnchor.constraint(lessThanOrEqualTo: textView.trailingAnchor, constant: -12)
    ])

    context.coordinator.textView = textView
    context.coordinator.placeholderField = placeholderField

    // Push initial config into coordinator
    context.coordinator.selectAllOnFirstFocus = selectAllOnFirstFocus
    context.coordinator.onCmdEnter = onCmdEnter
    context.coordinator.onCmdShiftEnter = onCmdShiftEnter
    context.coordinator.updatePlaceholderVisibility(currentText: text)

    scrollView.documentView = textView
    return scrollView
  }

  func updateNSView(_ nsView: NSScrollView, context: Context) {
    guard let textView = context.coordinator.textView else { return }

    // Sync SwiftUI -> NSTextView text
    if textView.string != text {
      textView.string = text
    }

    // Sync font
    textView.font = font
    context.coordinator.placeholderField?.font = font

    // ✅ Sync config + callbacks (important!)
    context.coordinator.selectAllOnFirstFocus = selectAllOnFirstFocus
    context.coordinator.onCmdEnter = onCmdEnter
    context.coordinator.onCmdShiftEnter = onCmdShiftEnter

    // Also update the NSTextView’s closures so they match the latest SwiftUI closures
    textView.onCmdEnter = { [weak coordinator = context.coordinator] in
      coordinator?.handleCmdEnter()
    }
    textView.onCmdShiftEnter = { [weak coordinator = context.coordinator] in
      coordinator?.handleCmdShiftEnter()
    }

    context.coordinator.updatePlaceholderVisibility(currentText: text)
  }

  func makeCoordinator() -> Coordinator {
    Coordinator(self)
  }

  // MARK: - Coordinator

  final class Coordinator: NSObject, NSTextViewDelegate {
    var parent: PromptTextView

    weak var textView: InterceptingTextView?
    weak var placeholderField: NSTextField?

    var selectAllOnFirstFocus: Bool
    var onCmdEnter: (() -> Void)?
    var onCmdShiftEnter: (() -> Void)?
    private var didSelectAllOnce: Bool = false

    init(_ parent: PromptTextView) {
      self.parent = parent
      self.selectAllOnFirstFocus = parent.selectAllOnFirstFocus
      self.onCmdEnter = parent.onCmdEnter
      self.onCmdShiftEnter = parent.onCmdShiftEnter
    }

    func textDidChange(_ notification: Notification) {
      guard let tv = notification.object as? NSTextView else { return }
      parent.text = tv.string
      updatePlaceholderVisibility(currentText: tv.string)
    }

    func textDidBeginEditing(_ notification: Notification) {
      guard selectAllOnFirstFocus, !didSelectAllOnce else { return }
      guard let tv = textView else { return }

      // ✅ Only select-all if there is real content (avoid weird behavior on empty)
      let hasContent = !tv.string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      guard hasContent else { return }

      tv.selectAll(nil)
      didSelectAllOnce = true
    }

    func updatePlaceholderVisibility(currentText: String) {
      let empty = currentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      placeholderField?.isHidden = !empty
    }

    func handleCmdEnter() { onCmdEnter?() }
    func handleCmdShiftEnter() { onCmdShiftEnter?() }
  }
}

// MARK: - NSTextView subclass that intercepts Cmd+Enter / Cmd+Shift+Enter

final class InterceptingTextView: NSTextView {
  var onCmdEnter: (() -> Void)?
  var onCmdShiftEnter: (() -> Void)?

  override func performKeyEquivalent(with event: NSEvent) -> Bool {
    let flags = event.modifierFlags
    let isCmd = flags.contains(.command)
    let isShift = flags.contains(.shift)
    let keyCode = event.keyCode
    let isEnter = (keyCode == 36 || keyCode == 76) // Return / Keypad Enter

    guard isCmd && isEnter else {
      return super.performKeyEquivalent(with: event)
    }

    if isShift {
      onCmdShiftEnter?()
    } else {
      onCmdEnter?()
    }
    return true // ✅ swallow -> no ding
  }
}
