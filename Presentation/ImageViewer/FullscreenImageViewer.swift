//
//  FullscreenImageViewer.swift
//  CommentThreadApp
//
//  Created by Viacheslav Titov on 30.10.2025.
//

import Foundation
import SwiftUI


struct FullscreenImageViewer: View {
    let image: UIImage
    @Environment(\.dismiss) private var dismiss
    
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .ignoresSafeArea()
            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .imageScale(.large)
                    .foregroundStyle(.white)
                    .padding(16)
            }
        }
    }
}
