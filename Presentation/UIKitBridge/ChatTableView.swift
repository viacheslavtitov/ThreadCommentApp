//
//  ChatTableView.swift
//  CommentThreadApp
//
//  Created by Viacheslav Titov on 30.10.2025.
//

import Foundation
import SwiftUI

struct ChatTableView: UIViewRepresentable {
    typealias SectionID = Int
    typealias ItemID = UUID
    
    var items: [CommentItem]
    @Binding var isAtBottom: Bool
    let onTapImage: (CommentItem) -> Void
    
    class Coordinator: NSObject, UITableViewDelegate {
        var parent: ChatTableView
        var dataSource: UITableViewDiffableDataSource<SectionID, ItemID>!
        
        init(_ parent: ChatTableView) { self.parent = parent }
        
        func item(for id: ItemID) -> CommentItem? {
            parent.items.first { $0.id == id }
        }
        
        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            let threshold: CGFloat = 30
            let atBottom = scrollView.contentOffset.y + scrollView.bounds.height >= scrollView.contentSize.height - threshold
            if parent.isAtBottom != atBottom { parent.isAtBottom = atBottom }
        }
    }
    
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    
    func makeUIView(context: Context) -> UITableView {
        let table = UITableView(frame: .zero, style: .plain)
        table.register(CommentCell.self, forCellReuseIdentifier: "cell")
        table.separatorStyle = .none
        table.keyboardDismissMode = .interactive
        table.delegate = context.coordinator
        table.backgroundColor = UIColor(DesignTokens.bg)
        table.isOpaque = false
        table.backgroundView = nil
        
        let ds = UITableViewDiffableDataSource<SectionID, ItemID>(
            tableView: table
        ) { (tv: UITableView, indexPath: IndexPath, id: ItemID) -> UITableViewCell? in
            let cell = tv.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! CommentCell
            if let item = context.coordinator.item(for: id) {
                cell.configure(with: item, onTapImage: { self.onTapImage(item) })
            }
            return cell
        }
        context.coordinator.dataSource = ds
        
        var snap = NSDiffableDataSourceSnapshot<SectionID, ItemID>()
        snap.appendSections([0])
        ds.apply(snap, animatingDifferences: false)
        
        return table
    }
    
    func updateUIView(_ uiView: UITableView, context: Context) {
        context.coordinator.parent = self
        uiView.backgroundColor = UIColor(DesignTokens.bg)
        var snap = NSDiffableDataSourceSnapshot<SectionID, ItemID>()
        snap.appendSections([0])
        snap.appendItems(items.map { $0.id })
        context.coordinator.dataSource.apply(snap, animatingDifferences: true) {
            if self.isAtBottom { self.scrollToBottom(uiView, duration: 0.5, curve: .easeInOut) }
        }
    }
    
    private func scrollToBottom(
        _ tableView: UITableView,
        duration: TimeInterval = 0.45,
        curve: UIView.AnimationCurve = .easeInOut
    ) {
        guard tableView.numberOfSections > 0 else { return }
        let rows = tableView.numberOfRows(inSection: 0)
        guard rows > 0 else { return }
        
        let last = IndexPath(row: rows - 1, section: 0)
        //calculate latest offset
        let rect = tableView.rectForRow(at: last)
        let inset = tableView.adjustedContentInset
        let maxY = rect.maxY + inset.bottom
        let targetY = max(maxY - tableView.bounds.height, -inset.top)
        let target = CGPoint(x: 0, y: targetY)
        
        let animator = UIViewPropertyAnimator(duration: duration, curve: curve) {
            tableView.setContentOffset(target, animated: false)
            tableView.layoutIfNeeded()
        }
        animator.startAnimation()
    }
}

// MARK: - UITableViewCell implementation for bubble look
final class CommentCell: UITableViewCell {
    private let cardShadowContainer = UIView()
    private let card = UIView()
    private let headerContainer = UIView()
    private let authorLabel = UILabel()
    private let timeLabel = UILabel()
    private let bodyLabel = UILabel()
    private let mainStack = UIStackView()
    private let imgView = UIImageView()
    private var onTapImage: (() -> Void)?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = UIColor(DesignTokens.bg)
        contentView.backgroundColor = UIColor(DesignTokens.bg)
        
        authorLabel.font = DesignTokens.bodyBoldFont()
        authorLabel.textColor = UIColor(DesignTokens.author)
        authorLabel.numberOfLines = 1
        authorLabel.lineBreakMode = .byTruncatingTail
        authorLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        authorLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
        
        timeLabel.font = DesignTokens.bodyFont()
        timeLabel.textColor = UIColor(DesignTokens.timestamp)
        timeLabel.numberOfLines = 1
        timeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        timeLabel.setContentHuggingPriority(.required, for: .horizontal)
        
        headerContainer.translatesAutoresizingMaskIntoConstraints = false
        authorLabel.translatesAutoresizingMaskIntoConstraints = false
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        
        headerContainer.addSubview(authorLabel)
        headerContainer.addSubview(timeLabel)
        
        let spacing = DesignTokens.bodyLineSpacing
        NSLayoutConstraint.activate([
            authorLabel.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor),
            authorLabel.topAnchor.constraint(equalTo: headerContainer.topAnchor),
            
            timeLabel.leadingAnchor.constraint(equalTo: authorLabel.trailingAnchor, constant: spacing),
            timeLabel.firstBaselineAnchor.constraint(equalTo: authorLabel.firstBaselineAnchor),
            
            authorLabel.bottomAnchor.constraint(equalTo: headerContainer.bottomAnchor),
            timeLabel.trailingAnchor.constraint(lessThanOrEqualTo: headerContainer.trailingAnchor)
        ])
        
        bodyLabel.numberOfLines = 0
        
        imgView.contentMode = .scaleAspectFill
        imgView.clipsToBounds = true
        imgView.layer.cornerRadius = DesignTokens.smallCorner
        imgView.isUserInteractionEnabled = true
        imgView.isHidden = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(imgTapped))
        imgView.addGestureRecognizer(tap)
        
        mainStack.axis = .vertical
        mainStack.spacing = DesignTokens.bodyLineSpacing
        mainStack.addArrangedSubview(headerContainer)
        mainStack.addArrangedSubview(bodyLabel)
        mainStack.addArrangedSubview(imgView)
        
        // Card styling + shadow
        card.backgroundColor = UIColor(DesignTokens.card)
        card.layer.cornerRadius = DesignTokens.cardCorner
        card.layer.cornerCurve = .continuous
        
        cardShadowContainer.layer.shadowColor = UIColor.black.cgColor
        cardShadowContainer.layer.shadowOpacity = Float(DesignTokens.cardShadow.opacity)
        cardShadowContainer.layer.shadowRadius = DesignTokens.cardShadow.radius
        cardShadowContainer.layer.shadowOffset = CGSize(width: DesignTokens.cardShadow.x, height: DesignTokens.cardShadow.y)
        
        contentView.addSubview(cardShadowContainer)
        cardShadowContainer.translatesAutoresizingMaskIntoConstraints = false
        cardShadowContainer.addSubview(card)
        card.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(mainStack)
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        imgView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            cardShadowContainer.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            cardShadowContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            cardShadowContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardShadowContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            card.topAnchor.constraint(equalTo: cardShadowContainer.topAnchor),
            card.leadingAnchor.constraint(equalTo: cardShadowContainer.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: cardShadowContainer.trailingAnchor),
            card.bottomAnchor.constraint(equalTo: cardShadowContainer.bottomAnchor),
            
            mainStack.topAnchor.constraint(equalTo: card.topAnchor, constant: DesignTokens.cardPadding),
            mainStack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: DesignTokens.cardPadding),
            mainStack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -DesignTokens.cardPadding),
            mainStack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -DesignTokens.cardPadding),
            
            imgView.heightAnchor.constraint(equalToConstant: 150),
            imgView.widthAnchor.constraint(equalToConstant: 150)
        ])
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        imgView.image = nil
        imgView.isHidden = true
        onTapImage = nil
        bodyLabel.attributedText = nil
        authorLabel.text = nil
        timeLabel.text = nil
    }
    
    func configure(with item: CommentItem, onTapImage: @escaping () -> Void) {
        authorLabel.text = item.comment.author
        
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = DesignTokens.bodyLineSpacing
        let attrs: [NSAttributedString.Key: Any] = [
            .font: DesignTokens.bodyFont(),
            .paragraphStyle: paragraph,
            .foregroundColor: UIColor.label
        ]
        bodyLabel.attributedText = NSAttributedString(string: item.comment.text, attributes: attrs)
        timeLabel.text = DateFormatter.chatTime.string(from: item.comment.timestamp)
        self.onTapImage = onTapImage
        if let name = item.comment.imageFileName,
           let uiImage = ImageCache.shared.image(named: name) {
            imgView.isHidden = false
            imgView.image = uiImage
        } else {
            imgView.isHidden = true
        }
    }
    
    @objc private func imgTapped() { onTapImage?() }
}
final class ImageCache {
    static let shared = ImageCache()
    private var cache: [String: UIImage] = [:]
    /// Provide a resolver to load the image by filename (e.g., from LocalStore)
    var resolver: ((String) -> UIImage?)?
    private init() {}
    func image(named: String) -> UIImage? {
        if let img = cache[named] { return img }
        if let loaded = resolver?(named) {
            cache[named] = loaded
            return loaded
        }
        return nil
    }
    func set(_ image: UIImage, for name: String) { cache[name] = image }
}
fileprivate extension DateFormatter {
    static let chatTime: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.calendar = Calendar(identifier: .gregorian)
        df.timeZone = .current
        df.dateFormat = "MM/dd/yy h:mm a"
        return df
    }()
}
