//
//  OneViewReportInfoHeaderTVC.swift
//  School Chimes
//
//  Transport "Bus pass" / Hostel "Room" card, first row: icon, small caption and title.
//  Part of a multi-row card (see OneViewReportExamCardRowTVC).
//  Layout: OneViewReportInfoHeaderTVC.xib
//

import UIKit

final class OneViewReportInfoHeaderTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportInfoHeaderTVC"

    @IBOutlet weak var iconContainer: UIView!
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var captionLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!

    override var middlePadding: CGFloat { 14 }

    override func awakeFromNib() {
        super.awakeFromNib()
        iconContainer.backgroundColor = UIColor(feeHex: "E8F1FF")
        iconContainer.layer.cornerRadius = 16
        iconView.tintColor = UIColor(feeHex: "305EB7")
        isAccessibilityElement = true
        accessibilityTraits = .header
    }

    func configure(symbol: String, caption: String, title: String) {
        iconView.image = UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 22, weight: .medium))
        captionLabel.attributedText = NSAttributedString(string: caption.uppercased(), attributes: [.kern: 1.0])
        titleLabel.text = title
        accessibilityLabel = "\(caption), \(title)"
    }
}
