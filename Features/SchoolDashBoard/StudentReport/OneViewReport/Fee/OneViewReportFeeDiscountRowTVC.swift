//
//  OneViewReportFeeDiscountRowTVC.swift
//  School Chimes
//
//  Fee details tab: one row of the discounts card.
//  Layout: OneViewReportFeeDiscountRowTVC.xib
//

import UIKit

final class OneViewReportFeeDiscountRowTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportFeeDiscountRowTVC"

    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var iconContainer: UIView!
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var typeLabel: UILabel!
    @IBOutlet weak var metaLabel: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var rowTop: NSLayoutConstraint!

    override var lastPadding: CGFloat { 4 }

    override func awakeFromNib() {
        super.awakeFromNib()
        dividerView.backgroundColor = OneViewReportExamColor.divider
        iconContainer.backgroundColor = UIColor(feeHex: "DDF6EF")
        iconContainer.layer.cornerRadius = 10
        iconView.image = UIImage(systemName: "tag")
        iconView.tintColor = UIColor(feeHex: "00785F")
        isAccessibilityElement = true
    }

    func configure(_ item: OneViewReportFeeDiscountItem) {
        typeLabel.text = item.type
        metaLabel.text = item.meta
        metaLabel.isHidden = item.meta.isEmpty
        amountLabel.text = item.amount
        accessibilityLabel = "\(item.type), \(item.meta), \(item.amount)"
    }

    override func setCardPosition(isFirst: Bool, isLast: Bool) {
        super.setCardPosition(isFirst: isFirst, isLast: isLast)
        dividerView.isHidden = isFirst
        rowTop.constant = isFirst ? 4 : 0
    }
}
