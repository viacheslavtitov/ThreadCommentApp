//
//  ThreadScreen.swift
//  CommentThreadApp
//
//  Created by Viacheslav Titov on 30.10.2025.
//

import Foundation
import SwiftUI


struct ThreadScreen: View {
    
    @ObservedObject var viewModel: ThreadViewModel
    @State private var isAtBottom: Bool = true
    @State private var presentingImage: UIImage? = nil
    @State private var showEditor = false
    @State private var composerHeight: CGFloat = 0
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            DesignTokens.bg.ignoresSafeArea()
            VStack(spacing: 0) {
                ChatTableView(items: viewModel.items, isAtBottom: $isAtBottom) { item in
                    if let name = item.comment.imageFileName,
                       let ui = viewModel.image(for: name) {
                        presentingImage = ui
                    }
                }
                .ignoresSafeArea(.keyboard)
                
                ReadOnlyComposer(viewModel: viewModel, showEditor: $showEditor)
            }
            if !isAtBottom && !viewModel.items.isEmpty {
                Button {
                    isAtBottom = true
                } label: {
                    HStack(spacing: DesignTokens.bodyLineSpacing) {
                        Image(systemName: "arrow.down.circle.fill").imageScale(.medium)
                        Text("New comments").font(DesignTokens.bodyFontSwiftUI())
                    }
                    .padding(.horizontal, DesignTokens.newCommentsIndicatorPadding)
                    .padding(.vertical, DesignTokens.newCommentsIndicatorPadding)
                    .background(.ultraThinMaterial, in: Capsule())
                }
                .padding(.trailing, DesignTokens.cardPadding)
                .padding(.bottom, composerHeight)
                .transition(.move(edge: .trailing).combined(with: .opacity))
                .animation(.spring(response: 0.35, dampingFraction: 0.9), value: isAtBottom)
            }
        }
        .onPreferenceChange(ComposerHeightKey.self) { composerHeight = $0 }
        .sheet(isPresented: $showEditor) {
            CommentInputView(viewModel: viewModel) {
                viewModel.post()
                isAtBottom = true
            }.presentationCornerRadius(DesignTokens.cardComposerCorner)
        }
        .sheet(item: Binding(get: {
            presentingImage.map { IdentifiedImage(image: $0) }
        }, set: { newValue in
            presentingImage = newValue?.image
        })) { wrapper in
            FullscreenImageViewer(image: wrapper.image)
        }
        .navigationTitle("Comments")
        .onAppear { ImageCache.shared.resolver = viewModel.image(for:) }
    }
}

private struct IdentifiedImage: Identifiable { let id = UUID(); let image: UIImage }
