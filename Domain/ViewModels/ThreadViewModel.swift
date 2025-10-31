//
//  ThreadViewModel.swift
//  CommentThreadApp
//
//  Created by Viacheslav Titov on 30.10.2025.
//

import Foundation
import Combine
import UIKit

@MainActor
final class ThreadViewModel: ObservableObject {
    @Published private(set) var items: [CommentItem] = []
    @Published var draftText: String = "" // autosaved via UserDefaults
    @Published var draftImage: UIImage? = nil
    
    private let threadId: String
    private let store: LocalStore
    
    private let draftTextKey: String
    
    init(threadId: String) {
        self.threadId = threadId
        self.store = LocalStore(threadId: threadId)
        self.draftTextKey = "draft_\(threadId)"
        self.draftText = UserDefaults.standard.string(forKey: draftTextKey) ?? ""
    }
    
    func loadInitial() {
        // Seed with a few comments if empty
        var comments = store.loadComments()
        if comments.isEmpty {
            comments = [
                Comment(author: "Alex", text: "Hey man! How are you?"),
                Comment(author: "Sarah", text: "How did you spend your weekend?"),
                Comment(author: "You", text: "I'm doing well, thanks! Just finished a long run.")
            ]
            store.saveComments(comments)
        }
        self.items = comments.map { CommentItem(id: $0.id, comment: $0, isMine: $0.author == "You") }
    }
    func persistDraft() {
        UserDefaults.standard.set(draftText, forKey: draftTextKey)
    }
    
    func clearDraft() {
        draftText = ""
        UserDefaults.standard.removeObject(forKey: draftTextKey)
        draftImage = nil
    }
    
    func attach(image: UIImage) {
        self.draftImage = image
    }
    
    func removeAttachment() { self.draftImage = nil }
    
    func post() {
        let trimmed = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        var imageFileName: String? = nil
        if let img = draftImage {
            imageFileName = store.saveImage(img)
        }
        
        let new = Comment(author: "You", text: trimmed, imageFileName: imageFileName)
        var comments = store.loadComments()
        comments.append(new)
        store.saveComments(comments)
        
        self.items = comments.map { CommentItem(id: $0.id, comment: $0, isMine: $0.author == "You") }
        clearDraft()
    }
    
    func deleteAttachmentFileIfNeeded(for fileName: String?) {
        guard let name = fileName else { return }
        store.deleteImage(fileName: name)
    }
    
    func image(for fileName: String) -> UIImage? { store.loadImage(fileName: fileName) }
}
