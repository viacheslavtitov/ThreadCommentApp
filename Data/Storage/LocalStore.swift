//
//  LocalStore.swift
//  CommentThreadApp
//
//  Created by Viacheslav Titov on 30.10.2025.
//

import Foundation
import UIKit

final class LocalStore {
    private let threadId: String
    private let fileManager = FileManager.default

    init(threadId: String) {
        self.threadId = threadId
    }

    private var baseDir: URL {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let dir = appSupport.appendingPathComponent("CommentThread_\(threadId)", isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    private var commentsURL: URL { baseDir.appendingPathComponent("comments.json") }

    func loadComments() -> [Comment] {
        guard let data = try? Data(contentsOf: commentsURL) else { return [] }
        do { return try JSONDecoder().decode([Comment].self, from: data) }
        catch { return [] }
    }

    func saveComments(_ comments: [Comment]) {
        do {
            let data = try JSONEncoder().encode(comments)
            try data.write(to: commentsURL, options: .atomic)
        } catch {
            print("Save comments error: \(error)")
        }
    }

    func saveImage(_ image: UIImage) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.9) else { return nil }
        let name = "\(UUID().uuidString).jpg"
        let url = baseDir.appendingPathComponent(name)
        print("Trying to save image: \(url.absoluteString)")
        do {
            try data.write(to: url, options: .atomic)
            return name
        } catch {
            print("Save image error: \(error)")
            return nil
        }
    }

    func loadImage(fileName: String) -> UIImage? {
        print("Trying to load image: \(fileName)")
        let url = baseDir.appendingPathComponent(fileName)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    func deleteImage(fileName: String) {
        print("Delete image: \(fileName)")
        let url = baseDir.appendingPathComponent(fileName)
        try? fileManager.removeItem(at: url)
    }
}
