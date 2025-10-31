//
//  CommentThreadAppApp.swift
//  CommentThreadApp
//
//  Created by Viacheslav Titov on 30.10.2025.
//

import SwiftUI

@main
struct CommentThreadAppApp: App {
    @StateObject private var viewModel = ThreadViewModel(threadId: "demo-thread")
    var body: some Scene {
        WindowGroup {
            ThreadScreen(viewModel: viewModel)
                .onAppear { viewModel.loadInitial() }
        }
    }
}
