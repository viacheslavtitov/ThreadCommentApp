//
//  Style.swift
//  CommentThreadApp
//
//  Created by Viacheslav Titov on 30.10.2025.
//

import SwiftUI

enum DesignTokens {
    // Fonts UIKit wrappers
    static func bodyFont() -> UIFont { UIFont(name: "DMSans-Regular", size: 16) ?? .systemFont(ofSize: 16) }
    static func bodyBoldFont() -> UIFont { UIFont(name: "DMSans-Bold", size: 16) ?? .boldSystemFont(ofSize: 16) }

    // Fonts SwiftUI wrappers
    static func bodyFontSwiftUI() -> Font { Font.custom("DMSans-Regular", size: 16, relativeTo: .body) }
    static func bodyBoldSwiftUI() -> Font { Font.custom("DMSans-Bold", size: 16, relativeTo: .body).weight(.bold) }

    // Spacing
    static let bodyLineSpacing: CGFloat = 3
    static let cardPadding: CGFloat = 16
    static let newCommentsIndicatorPadding: CGFloat = 8
    static let cardCorner: CGFloat = 6
    static let cardComposerCorner: CGFloat = 8
    static let smallCorner: CGFloat = 4

    // Colors
    static let bg = Color(hex: 0xF3EEE7)
    static let card = Color.white
    static let author = Color(hex: 0x203E60)
    static let timestamp = Color(hex: 0x7F7F7F)
    static let composerButton = Color(hex: 0xC95454)

    // Shadows
    static let cardShadow = Shadow(opacity: 0.07, radius: 4, x: 0, y: 2)
    static let composerShadow = Shadow(opacity: 0.12, radius: 8, x: 0, y: 2)

    struct Shadow { let opacity: Double; let radius: CGFloat; let x: CGFloat; let y: CGFloat }
}

// Easy way to create a colors
// Example: Color(hex: 0xF3EEE7) or with alpha Color(hex: 0xC95454, alpha: 0.85)
extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
