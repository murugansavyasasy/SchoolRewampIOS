//
//  OneViewReportAttendanceTermChipCVC.swift
//  School Chimes
//
//  One chip of OneViewReportAttendanceTermChipsTVC ("All terms", "Term 1", …); the selected one is dark.
//  Layout: OneViewReportAttendanceTermChipCVC.xib
//

import UIKit

/// One term chip; the selected one is dark.
final class OneViewReportAttendanceTermChipCVC: UICollectionViewCell {
    static let id = "OneViewReportAttendanceTermChipCVC"

    @IBOutlet weak var pillView: UIView!
    @IBOutlet weak var titleLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        pillView.layer.cornerRadius = 22
        pillView.layer.borderWidth = 1
        isAccessibilityElement = true
    }

    func configure(_ title: String, isSelected: Bool) {
        titleLabel.text = title
        pillView.backgroundColor = isSelected ? OneViewReportExamColor.ink : .white
        pillView.layer.borderColor = (isSelected ? OneViewReportExamColor.ink : UIColor(feeHex: "D3D9E2")).cgColor
        titleLabel.textColor = isSelected ? .white : OneViewReportExamColor.secondary
        accessibilityLabel = title
        accessibilityTraits = isSelected ? [.button, .selected] : .button
    }
}
