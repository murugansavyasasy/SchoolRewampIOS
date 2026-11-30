//
//  OneViewReportEmptyStateView.swift
//  School Chimes
//
//  Whole-page empty state, centred on the screen (no card): indigo icon tile, title and message.
//  Used as the table's background view when a page has nothing else to show
//  (Transport, Hostel, Certificates, Well-being, Profile, Exam). Tapping it runs `onTap` when set (retry after an error).
//  Layout: OneViewReportEmptyStateView.xib
//

import UIKit

final class OneViewReportEmptyStateView: UIView {

    @IBOutlet weak var iconContainer: UIView!
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!

    /// Called when the view is tapped (e.g. reload after an error); nil = not tappable.
    var onTap: (() -> Void)? {
        didSet { accessibilityTraits = onTap == nil ? .staticText : .button }
    }

    static func make() -> OneViewReportEmptyStateView {
        // The XIB's only top-level object is this view.
        UINib(nibName: "OneViewReportEmptyStateView", bundle: nil)
            .instantiate(withOwner: nil, options: nil).first as! OneViewReportEmptyStateView
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .clear
        iconContainer.backgroundColor = UIColor(feeHex: "EEF0FE")
        iconContainer.layer.cornerRadius = 20
        iconView.tintColor = UIColor(feeHex: "4658D6")
        iconView.image = UIImage(systemName: "tray", withConfiguration: UIImage.SymbolConfiguration(pointSize: 26, weight: .medium))
        titleLabel.textColor = OneViewReportExamColor.ink
        messageLabel.textColor = UIColor(feeHex: "475569")
        isAccessibilityElement = true
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped)))
    }

    func configure(title: String, message: String) {
        titleLabel.text = title
        titleLabel.isHidden = title.isEmpty
        iconView.image = OneViewReportEmptyIcon.image(for: title, pointSize: 26)
        messageLabel.text = message
        accessibilityLabel = [title, message].filter { !$0.isEmpty }.joined(separator: ". ")
    }

    @objc private func tapped() {
        onTap?()
    }
}

/// Icon of an empty / error state, picked from its title ("Online payments" → credit card).
/// Each entry lists SF Symbols from newest to oldest; the first one available on the device is used.
enum OneViewReportEmptyIcon {
    private static let symbols: [String: [String]] = [
        "Profile": ["person.text.rectangle", "person.crop.circle"],
        "Profile & family": ["person.2"],
        "Family": ["person.2"],
        "Attendance": ["calendar.badge.checkmark", "calendar"],
        "Attendance & well-being": ["calendar.badge.checkmark", "calendar"],
        "Leave requests": ["calendar.badge.minus", "calendar"],
        "Exam": ["list.clipboard", "doc.text"],
        "Exam & certificates": ["list.clipboard", "doc.text"],
        "Subjects": ["books.vertical", "book"],
        "Certificates": ["rosette"],
        "Transport": ["bus"],
        "Hostel": ["bed.double", "house"],
        "Well-being": ["heart"],
        "Accomplishments": ["trophy", "star"],
        "Incidents": ["exclamationmark.bubble"],
        "Fee": ["indianrupeesign.circle"],
        "Fee details": ["indianrupeesign.circle"],
        "Discounts": ["tag"],
        "Receipts": ["doc.text"],
        "Online payments": ["creditcard"]
    ]

    static func image(for title: String, pointSize: CGFloat) -> UIImage? {
        let config = UIImage.SymbolConfiguration(pointSize: pointSize, weight: .medium)
        // Titles arrive translated, so compare against the translated keys.
        let names = symbols.first { $0.key.translated() == title }?.value ?? []
        for name in names + ["tray"] {
            if let image = UIImage(systemName: name, withConfiguration: config) { return image }
        }
        return nil
    }
}

extension UITableView {
    /// Shows a centred whole-page empty state behind the (empty) list, or removes it with `nil`.
    func setOneViewReportEmptyState(title: String?, message: String = "", onTap: (() -> Void)? = nil) {
        guard let title = title else {
            backgroundView = nil
            return
        }
        let emptyView = (backgroundView as? OneViewReportEmptyStateView) ?? OneViewReportEmptyStateView.make()
        emptyView.configure(title: title, message: message)
        emptyView.onTap = onTap
        backgroundView = emptyView
    }
}
