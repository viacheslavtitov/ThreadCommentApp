//
//  ComposerView.swift
//  CommentThreadApp
//
//  Created by Viacheslav Titov on 30.10.2025.
//

import Foundation
import SwiftUI

// Read-only composer: one-line preview; opens sheet editor on tap.
struct ReadOnlyComposer: View {
    @ObservedObject var viewModel: ThreadViewModel
    @Binding var showEditor: Bool
    
    var body: some View {
        HStack(spacing: DesignTokens.bodyLineSpacing) {
            if let img = viewModel.draftImage {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150, height: 150)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: DesignTokens.smallCorner, style: .continuous))
            } else {
                Image(systemName: "photo.on.rectangle").imageScale(.large)
                    .foregroundStyle(.secondary)
            }
            Text(viewModel.draftText.isEmpty ? String(localized: "shareComment") : viewModel.draftText)
                .font(DesignTokens.bodyFontSwiftUI())
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)
            Image(systemName: "arrow.up.circle.fill").imageScale(.large).symbolRenderingMode(.monochrome).foregroundStyle(DesignTokens.composerButton).disabled(true)
        }
        .padding(.all, DesignTokens.cardPadding)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.cardComposerCorner, style: .continuous)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(DesignTokens.composerShadow.opacity), radius: DesignTokens.composerShadow.radius, x: DesignTokens.composerShadow.x, y: DesignTokens.composerShadow.y)
        )
        .padding(.all, DesignTokens.cardPadding)
        .onTapGesture { showEditor = true }
        .background(
            GeometryReader { geo in
                Color.clear
                    .preference(key: ComposerHeightKey.self, value: geo.size.height)
            }
        )
    }
}

struct ComposerHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
