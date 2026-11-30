//
//  OneViewReportWellbeingFilterChipCVC.swift
//  School Chimes
//
//  Well-being: one filter chip (title and count) of OneViewReportWellbeingFilterTVC.
//  Layout: OneViewReportWellbeingFilterChipCVC.xib
//

import UIKit

/// "Positive 2" chip; the selected one is dark.
final class OneViewReportWellbeingFilterChipCVC: UICollectionViewCell {
    static let id = "OneViewReportWellbeingFilterChipCVC"

    @IBOutlet weak var pillView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var countLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        pillView.layer.cornerRadius = 22
        pillView.layer.borderWidth = 1
        isAccessibilityElement = true
    }

    func configure(_ title: String, count: Int, isSelected: Bool) {
        titleLabel.text = title
        countLabel.text = "\(count)"
        pillView.backgroundColor = isSelected ? OneViewReportExamColor.ink : .white
        pillView.layer.borderColor = (isSelected ? OneViewReportExamColor.ink : UIColor(feeHex: "D3D9E2")).cgColor
        let color = isSelected ? UIColor.white : OneViewReportExamColor.secondary
        titleLabel.textColor = color
        countLabel.textColor = color.withAlphaComponent(0.75)
        accessibilityLabel = "\(title), \(count)"
        accessibilityTraits = isSelected ? [.button, .selected] : .button
    }
}
