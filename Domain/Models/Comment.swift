//
//  Comment.swift
//  CommentThreadApp
//
//  Created by Viacheslav Titov on 30.10.2025.
//

import Foundation

struct Comment: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    let author: String
    let text: String
    let imageFileName: String?
    let timestamp: Date

    init(id: UUID = UUID(), author: String, text: String, imageFileName: String? = nil, timestamp: Date = .init()) {
        self.id = id
        self.author = author
        self.text = text
        self.imageFileName = imageFileName
        self.timestamp = timestamp
    }
}

struct CommentItem: Identifiable, Hashable, Sendable {
    let id: UUID
    let comment: Comment
    let isMine: Bool
}
