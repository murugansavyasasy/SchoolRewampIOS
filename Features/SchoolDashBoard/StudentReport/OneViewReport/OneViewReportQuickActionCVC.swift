//
//  OneViewReportQuickActionCVC.swift
//  School Chimes
//
//  One icon + caption in the quick actions grid. Layout: OneViewReportQuickActionCVC.xib
//

import UIKit

final class OneViewReportQuickActionCVC: UICollectionViewCell {
    static let id = "OneViewReportQuickActionCVC"

    @IBOutlet weak var iconContainer: UIView!
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        iconContainer.backgroundColor = OneViewReportColor.iconBackground
        iconContainer.layer.cornerRadius = 14
        iconView.tintColor = OneViewReportColor.ink
        isAccessibilityElement = true
        accessibilityTraits = .button
    }

    override var isHighlighted: Bool {
        didSet { contentView.alpha = isHighlighted ? 0.5 : 1 }
    }

    func configure(_ action: OneViewReportAction) {
        iconView.image = UIImage(systemName: action.symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 20, weight: .regular))
        titleLabel.text = action.title
        accessibilityLabel = action.title
    }
}
