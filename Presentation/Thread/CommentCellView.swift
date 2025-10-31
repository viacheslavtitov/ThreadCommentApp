//
//  CommentCellView.swift
//  CommentThreadApp
//
//  Created by Viacheslav Titov on 30.10.2025.
//

import Foundation
import SwiftUI

struct CommentInputView: View {
    @ObservedObject var viewModel: ThreadViewModel
    @FocusState private var focused: Bool
    var onSubmit: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: DesignTokens.bodyLineSpacing) {
                HStack() {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "multiply")
                            .imageScale(.large)
                            .symbolRenderingMode(.monochrome)
                            .foregroundStyle(.black)
                    }
                    .buttonStyle(.plain)
                    .labelStyle(.iconOnly)
                    Spacer(minLength: 0)
                    Button {
                        onSubmit()
                        dismiss()
                    } label: {
                        Image(systemName: "arrow.up.circle.fill").imageScale(.large).symbolRenderingMode(.monochrome).foregroundStyle(DesignTokens.composerButton)
                    }
                    .buttonStyle(.plain)
                    .labelStyle(.iconOnly)
                    .disabled(viewModel.draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                TextEditor(text: Binding(
                    get: { viewModel.draftText },
                    set: { viewModel.draftText = $0; viewModel.persistDraft() }
                ))
                .placeholder(when: viewModel.draftText.isEmpty, alignment: .topLeading) {
                    Text(String(localized: "shareComment"))
                        .font(DesignTokens.bodyFontSwiftUI())
                        .foregroundStyle(.secondary)
                        .padding(DesignTokens.cardComposerCorner)
                }
                .font(DesignTokens.bodyFontSwiftUI())
                .padding(DesignTokens.cardPadding)
                .frame(minHeight: 120)
                .background(Color.white, in: RoundedRectangle(cornerRadius: DesignTokens.cardCorner, style: .continuous))
                .focused($focused)
            }
            .padding(.all, DesignTokens.cardPadding)
            .background(DesignTokens.card.ignoresSafeArea())
            .task { focused = true }
        }
    }
}
