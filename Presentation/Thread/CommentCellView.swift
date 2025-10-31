//
//  CommentCellView.swift
//  CommentThreadApp
//
//  Created by Viacheslav Titov on 30.10.2025.
//

import Foundation
import SwiftUI
import PhotosUI

struct CommentInputView: View {
    @ObservedObject var viewModel: ThreadViewModel
    @FocusState private var focused: Bool
    var onSubmit: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var pickerItem: PhotosPickerItem? = nil
    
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
                    if(viewModel.draftImage == nil) {
                        PhotosPicker(selection: $pickerItem, matching: .images) {
                            Image(systemName: "photo.on.rectangle")
                                .imageScale(.large)
                        }
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Attach photo")
                    }
                    Button {
                        onSubmit()
                        viewModel.clearDraft()
                        dismiss()
                    } label: {
                        Image(systemName: "arrow.up.circle.fill").imageScale(.large).symbolRenderingMode(.monochrome).foregroundStyle(DesignTokens.composerButton)
                    }
                    .buttonStyle(.plain)
                    .labelStyle(.iconOnly)
                    .disabled(viewModel.draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                if let img = viewModel.draftImage {
                    ZStack(alignment: .topTrailing) {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 150, height: 150)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: DesignTokens.smallCorner, style: .continuous))
                        Button {
                            viewModel.removeAttachment()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .imageScale(.large)
                                .symbolRenderingMode(.monochrome)
                                .foregroundStyle(.primary)
                        }
                        .accessibilityLabel("Remove image")
                    }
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
            .onChange(of: pickerItem) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let ui = UIImage(data: data) {
                        await MainActor.run {
                            viewModel.attach(image: ui)
                        }
                    }
                }
            }
        }
    }
}
