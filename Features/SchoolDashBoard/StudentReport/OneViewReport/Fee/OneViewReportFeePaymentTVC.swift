//
//  OneViewReportFeePaymentTVC.swift
//  School Chimes
//
//  Fee card: one payment (with "2 payments" above the first one).
//  Layout: OneViewReportFeePaymentTVC.xib
//

import UIKit

final class OneViewReportFeePaymentTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportFeePaymentTVC"

    @IBOutlet weak var titleBlock: UIView!
    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var boxView: UIView!
    @IBOutlet weak var iconContainer: UIView!
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var paidLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var metaLabel: UILabel!

    override var middlePadding: CGFloat { 8 }

    override func awakeFromNib() {
        super.awakeFromNib()
        dividerView.backgroundColor = OneViewReportExamColor.divider
        boxView.backgroundColor = OneViewReportExamColor.readout
        boxView.layer.cornerRadius = 12
        iconContainer.backgroundColor = UIColor(feeHex: "E8F1FF")
        iconContainer.layer.cornerRadius = 16
        iconView.image = UIImage(systemName: "checkmark", withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .bold))
        iconView.tintColor = UIColor(feeHex: "305EB7")
        boxView.isAccessibilityElement = true
    }

    func configure(_ payment: OneViewReportFeePaymentItem, title: String?) {
        titleBlock.isHidden = title == nil
        titleLabel.text = title
        paidLabel.text = payment.title
        dateLabel.text = payment.date
        metaLabel.text = payment.meta
        boxView.accessibilityLabel = "\(payment.title), \(payment.date). \(payment.meta)"
    }
}
