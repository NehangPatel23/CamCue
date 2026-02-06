//
//  TextMeasurer.swift
//  CamCue
//
//  Created by Nehang Patel on 2/5/26.
//


import AppKit

enum TextMeasurer {
  static func height(
    for text: String,
    width: CGFloat,
    fontSize: CGFloat,
    lineSpacing: CGFloat
  ) -> CGFloat {
    guard width > 0 else { return 0 }

    let paragraph = NSMutableParagraphStyle()
    paragraph.lineSpacing = lineSpacing
    paragraph.lineBreakMode = .byWordWrapping

    let attrs: [NSAttributedString.Key: Any] = [
      .font: NSFont.systemFont(ofSize: fontSize, weight: .semibold),
      .paragraphStyle: paragraph
    ]

    let attr = NSAttributedString(string: text, attributes: attrs)
    let rect = attr.boundingRect(
      with: NSSize(width: width, height: .greatestFiniteMagnitude),
      options: [.usesLineFragmentOrigin, .usesFontLeading]
    )

    // Add a tiny buffer to avoid off-by-one cutoffs
    return ceil(rect.height) + 8
  }
}
