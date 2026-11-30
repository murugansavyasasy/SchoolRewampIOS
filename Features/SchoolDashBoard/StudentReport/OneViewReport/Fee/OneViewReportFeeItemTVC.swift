//
//  OneViewReportFeeItemTVC.swift
//  School Chimes
//
//  Fee card, first row: fee name, group, Paid / Unpaid pill, thin bar and the four amounts.
//  Layout: OneViewReportFeeItemTVC.xib
//

import UIKit

final class OneViewReportFeeItemTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportFeeItemTVC"

    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var groupLabel: UILabel!
    @IBOutlet weak var statusPill: StudentFeePillLabel!
    @IBOutlet weak var barView: OneViewReportBarView!
    @IBOutlet weak var amountCaption: UILabel!
    @IBOutlet weak var amountValue: UILabel!
    @IBOutlet weak var paidCaption: UILabel!
    @IBOutlet weak var paidValue: UILabel!
    @IBOutlet weak var pendingCaption: UILabel!
    @IBOutlet weak var pendingValue: UILabel!
    @IBOutlet weak var discountCaption: UILabel!
    @IBOutlet weak var discountValue: UILabel!

    override var middlePadding: CGFloat { 12 }

    override func awakeFromNib() {
        super.awakeFromNib()
        barView.gap = 2
        barView.isCapsule = true
        amountCaption.text = "Fee amount".translated()
        paidCaption.setOneViewReportDot(OneViewReportExamColor.brand, text: "Paid".translated())
        pendingCaption.setOneViewReportDot(OneViewReportExamColor.classAverage, text: "Pending".translated())
        discountCaption.setOneViewReportDot(OneViewReportExamColor.classHighest, text: "Discount".translated())
        pendingValue.textColor = UIColor(feeHex: "AA4600")
        isAccessibilityElement = true
    }

    func configure(_ fee: OneViewReportFeeItemCard) {
        nameLabel.text = fee.name
        groupLabel.text = fee.group
        groupLabel.isHidden = fee.group.isEmpty
        switch fee.status {
        case .paid: statusPill.applyExamPill(.pass, text: "Paid".translated())
        case .unpaid: statusPill.applyExamPill(.due, text: "Unpaid".translated())
        case .notAssigned: statusPill.applyExamPill(.rank, text: "Not assigned".translated())
        }
        let total = fee.paidValue + fee.pendingValue + fee.discountValue
        barView.trackColor = total > 0 ? .clear : OneViewReportColor.track
        barView.setSegments(total > 0 ? [
            .init(fraction: CGFloat(fee.paidValue / total), color: OneViewReportExamColor.brand),
            .init(fraction: CGFloat(fee.pendingValue / total), color: OneViewReportExamColor.classAverage),
            .init(fraction: CGFloat(fee.discountValue / total), color: OneViewReportExamColor.classHighest)
        ] : [])
        amountValue.text = fee.amount
        paidValue.text = fee.paid
        pendingValue.text = fee.pending
        discountValue.text = fee.discount
        accessibilityLabel = "\(fee.name), \(fee.group), \(statusPill.attributedText?.string ?? ""). "
            + "\(amountCaption.text ?? "") \(fee.amount), \("Paid".translated()) \(fee.paid), "
            + "\("Pending".translated()) \(fee.pending), \("Discount".translated()) \(fee.discount)"
    }
}
