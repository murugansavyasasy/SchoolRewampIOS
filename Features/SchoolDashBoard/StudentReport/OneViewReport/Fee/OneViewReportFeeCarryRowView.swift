//
//  OneViewReportFeeCarryRowView.swift
//  School Chimes
//
//  Fee breakdown card → "Carried over from last year": one pale orange row with the fee name,
//  its group, the amount paid and "Not paid yet" (only when nothing is paid). Added by OneViewReportFeeCardCVC.
//  Layout: OneViewReportFeeCarryRowView.xib
//

import UIKit

final class OneViewReportFeeCarryRowView: UIView {

    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var iconTile: UIView!
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var groupLabel: UILabel!
    @IBOutlet weak var paidLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!

    static func make() -> OneViewReportFeeCarryRowView {
        // The XIB's only top-level object is this view.
        UINib(nibName: "OneViewReportFeeCarryRowView", bundle: nil)
            .instantiate(withOwner: nil, options: nil).first as! OneViewReportFeeCarryRowView
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .clear
        containerView.layer.cornerRadius = 16
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor(feeHex: "FAD3B8").cgColor
        iconTile.layer.cornerRadius = 20
        iconView.tintColor = OneViewReportColor.pendingText
        iconView.image = UIImage(systemName: "clock.arrow.circlepath",
                                 withConfiguration: UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold))
        isAccessibilityElement = true
    }

    func configure(_ item: OneViewReportFeeCarryItem) {
        nameLabel.text = item.name
        groupLabel.text = item.group
        groupLabel.isHidden = item.group.isEmpty
        paidLabel.text = item.paid
        // "Not paid yet" only when nothing has been paid towards this fee.
        statusLabel.text = "Not paid yet".translated()
        statusLabel.textColor = OneViewReportColor.pendingText
        statusLabel.isHidden = !item.isUnpaid
        accessibilityLabel = [item.name, item.group, item.paid, item.isUnpaid ? statusLabel.text ?? "" : ""]
            .filter { !$0.isEmpty }.joined(separator: ", ")
    }
}
