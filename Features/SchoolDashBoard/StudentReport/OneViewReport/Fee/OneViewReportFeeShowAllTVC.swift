//
//  OneViewReportFeeShowAllTVC.swift
//  School Chimes
//
//  Fee card: "Show all 5 payments" / "Show fewer payments" (tap toggles, see OneViewReportFeeVC).
//  Layout: OneViewReportFeeShowAllTVC.xib
//

import UIKit

final class OneViewReportFeeShowAllTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportFeeShowAllTVC"

    @IBOutlet weak var titleLabel: UILabel!

    func configure(count: Int, isExpanded: Bool) {
        titleLabel.text = isExpanded
            ? "Show fewer payments".translated()
            : "\("Show all".translated()) \(count) \("payments".translated())"
        titleLabel.textColor = UIColor(feeHex: "305EB7")
        accessibilityLabel = titleLabel.text
        accessibilityTraits = .button
    }
}
