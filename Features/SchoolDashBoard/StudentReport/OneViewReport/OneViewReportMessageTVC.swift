//
//  OneViewReportMessageTVC.swift
//  School Chimes
//
//  Empty / error card used by every One View Report page: an indigo icon on a pale indigo
//  tile (icon matching the title, see OneViewReportEmptyIcon), a bold title and the message.
//  Layout: OneViewReportMessageTVC.xib
//

import UIKit

final class OneViewReportMessageTVC: UITableViewCell {
    static let id = "OneViewReportMessageTVC"

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var iconContainer: UIView!
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var cardTop: NSLayoutConstraint!
    @IBOutlet weak var cardBottom: NSLayoutConstraint!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        cardView.applyOneViewReportCardStyle(radius: 20)
        iconContainer.layer.cornerRadius = 16
        iconContainer.backgroundColor = UIColor(feeHex: "EEF0FE")
        iconView.tintColor = UIColor(feeHex: "4658D6")
        iconView.image = UIImage(systemName: "tray", withConfiguration: UIImage.SymbolConfiguration(pointSize: 22, weight: .medium))
        titleLabel.textColor = OneViewReportExamColor.ink
        messageLabel.textColor = UIColor(feeHex: "475569")
        isAccessibilityElement = true
        accessibilityTraits = .staticText
    }

    /// Space around the card. Detail pages use 0 / 16 (the default); the overview uses 8 / 8 like its other cards.
    func setSpacing(top: CGFloat, bottom: CGFloat) {
        cardTop.constant = top
        cardBottom.constant = bottom
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        setSpacing(top: 0, bottom: 16)
    }

    /// `canRetry` is kept for the callers: tapping an error card still reloads its data,
    /// but the card itself looks the same as an empty state.
    func configure(title: String, message: String, canRetry: Bool) {
        titleLabel.text = title
        titleLabel.isHidden = title.isEmpty
        iconView.image = OneViewReportEmptyIcon.image(for: title, pointSize: 22)
        messageLabel.text = message
        accessibilityLabel = [title, message].filter { !$0.isEmpty }.joined(separator: ". ")
    }
}
