//
//  OneViewReportExamAnalysisRowTVC.swift
//  School Chimes
//
//  Exam subjects: one subject in "Subject analysis" – trend, average, best / lowest
//  exam and the latest grade vs class.
//  Layout: OneViewReportExamAnalysisRowTVC.xib
//

import UIKit

final class OneViewReportExamAnalysisRowTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportExamAnalysisRowTVC"

    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var trendPill: StudentFeePillLabel!
    @IBOutlet weak var averageLabel: UILabel!
    @IBOutlet weak var detailLabel: UILabel!
    @IBOutlet weak var metaLabel: UILabel!
    @IBOutlet weak var rowTop: NSLayoutConstraint!

    override var middlePadding: CGFloat { 14 }
    override var lastPadding: CGFloat { 18 }

    override func awakeFromNib() {
        super.awakeFromNib()
        dividerView.backgroundColor = OneViewReportExamColor.divider
        isAccessibilityElement = true
    }

    func configure(_ item: OneViewReportExamAnalysisItem) {
        nameLabel.text = item.name
        trendPill.applyExamPill(item.trend.pill, text: item.trendText)
        averageLabel.text = item.average
        detailLabel.text = item.detail
        metaLabel.text = item.meta
        accessibilityLabel = "\(item.name), \("average".translated()) \(item.average), \(item.trend.title) \(item.trendText). \(item.detail). \(item.meta)"
    }

    override func setCardPosition(isFirst: Bool, isLast: Bool) {
        super.setCardPosition(isFirst: isFirst, isLast: isLast)
        dividerView.isHidden = isFirst
        rowTop.constant = isFirst ? 18 : 14
    }
}
