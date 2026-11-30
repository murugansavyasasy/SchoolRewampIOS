//
//  OneViewReportCountChipCVC.swift
//  School Chimes
//
//  Grey chip "Health 8" listing a profile section that has no details yet.
//  Layout: OneViewReportCountChipCVC.xib
//

import UIKit

final class OneViewReportCountChipCVC: UICollectionViewCell {
    static let id = "OneViewReportCountChipCVC"

    @IBOutlet weak var pillView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var countLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        pillView.backgroundColor = UIColor(feeHex: "F4F5F7")
        pillView.layer.cornerRadius = 16
        isAccessibilityElement = true
    }

    func configure(_ group: OneViewReportProfileHiddenGroup) {
        titleLabel.text = group.title
        countLabel.text = "\(group.count)"
        accessibilityLabel = "\(group.title), \(group.count) \("fields".translated())"
    }
}
