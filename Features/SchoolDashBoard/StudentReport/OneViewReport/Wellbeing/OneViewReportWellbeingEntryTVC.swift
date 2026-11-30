//
//  OneViewReportWellbeingEntryTVC.swift
//  School Chimes
//
//  Well-being: one accomplishment or incident in the entries card.
//  Layout: OneViewReportWellbeingEntryTVC.xib
//

import UIKit

final class OneViewReportWellbeingEntryTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportWellbeingEntryTVC"

    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var iconContainer: UIView!
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var typeLabel: UILabel!
    @IBOutlet weak var reportLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var rowTop: NSLayoutConstraint!

    override var lastPadding: CGFloat { 4 }

    override func awakeFromNib() {
        super.awakeFromNib()
        dividerView.backgroundColor = OneViewReportExamColor.divider
        iconContainer.layer.cornerRadius = 18
        isAccessibilityElement = true
    }

    func configure(_ entry: OneViewReportWellbeingEntry) {
        typeLabel.text = entry.type
        reportLabel.text = entry.report
        reportLabel.isHidden = entry.report.isEmpty
        dateLabel.text = entry.date
        let style: OneViewReportExamPillStyle = entry.isPositive ? .grade : .warning
        iconContainer.backgroundColor = style.colors.background
        iconView.tintColor = style.colors.text
        iconView.image = UIImage(systemName: entry.isPositive ? "star" : "exclamationmark.triangle",
                                 withConfiguration: UIImage.SymbolConfiguration(pointSize: 15, weight: .semibold))
        accessibilityLabel = "\(entry.isPositive ? "Positive".translated() : "Negative".translated()): \(entry.type), \(entry.report), \(entry.date)"
    }

    override func setCardPosition(isFirst: Bool, isLast: Bool) {
        super.setCardPosition(isFirst: isFirst, isLast: isLast)
        dividerView.isHidden = isFirst
        rowTop.constant = isFirst ? 4 : 0
    }
}
