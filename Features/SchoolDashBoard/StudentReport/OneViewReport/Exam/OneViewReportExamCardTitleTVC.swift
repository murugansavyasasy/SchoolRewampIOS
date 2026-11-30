//
//  OneViewReportExamCardTitleTVC.swift
//  School Chimes
//
//  Title row of a multi-row Exam card ("Strongest subjects", "Subjects across exams",
//  "You vs class", "Marks"), with optional subtitle, legend and a divider above
//  when it starts a new part of the same card ("Needs attention", "Improving").
//  Layout: OneViewReportExamCardTitleTVC.xib
//

import UIKit

final class OneViewReportExamCardTitleTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportExamCardTitleTVC"

    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var legendLabel: UILabel!
    @IBOutlet weak var rowTop: NSLayoutConstraint!

    override var middlePadding: CGFloat { 8 }

    override func awakeFromNib() {
        super.awakeFromNib()
        dividerView.backgroundColor = OneViewReportExamColor.divider
        titleLabel.accessibilityTraits = .header
    }

    func configure(title: String, subtitle: String, legend: [OneViewReportExamLegend], showsDivider: Bool) {
        titleLabel.text = title
        subtitleLabel.text = subtitle
        subtitleLabel.isHidden = subtitle.isEmpty
        legendLabel.attributedText = OneViewReportExamLegendText.make(legend)
        legendLabel.isHidden = legend.isEmpty
        dividerView.isHidden = !showsDivider
        rowTop.constant = showsDivider ? 14 : 16
    }
}
