//
//  OneViewReportExamMarksRowTVC.swift
//  School Chimes
//
//  Exam detail: one row of the "Marks" table – header, a subject, or the total.
//  Columns: Subject · Marks · % · Grade · Result.
//  Layout: OneViewReportExamMarksRowTVC.xib
//

import UIKit

final class OneViewReportExamMarksRowTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportExamMarksRowTVC"

    @IBOutlet weak var subjectLabel: UILabel!
    @IBOutlet weak var marksLabel: UILabel!
    @IBOutlet weak var percentLabel: UILabel!
    @IBOutlet weak var gradeLabel: UILabel!
    @IBOutlet weak var resultLabel: UILabel!
    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var rowTop: NSLayoutConstraint!
    @IBOutlet weak var contentBottom: NSLayoutConstraint!

    private var style: OneViewReportExamMarksStyle = .row

    override var lastPadding: CGFloat { 8 }

    override func awakeFromNib() {
        super.awakeFromNib()
        isAccessibilityElement = true
    }

    func configure(_ item: OneViewReportExamMarksItem) {
        style = item.style
        subjectLabel.text = item.subject
        marksLabel.text = item.marks
        percentLabel.text = item.percent
        gradeLabel.text = item.grade
        resultLabel.text = item.outcome.title

        let labels: [UILabel] = [subjectLabel, marksLabel, percentLabel, gradeLabel, resultLabel]
        switch item.style {
        case .header:
            labels.forEach {
                $0.font = .systemFont(ofSize: 12, weight: .semibold)
                $0.textColor = OneViewReportExamColor.muted
            }
            dividerView.backgroundColor = UIColor(feeHex: "E3E7ED")
            rowTop.constant = 8
            contentBottom.constant = 8
        case .row, .total:
            let isTotal = item.style == .total
            let digits = UIFont.monospacedDigitSystemFont(ofSize: 13, weight: isTotal ? .bold : .regular)
            subjectLabel.font = .systemFont(ofSize: 13, weight: isTotal ? .bold : .semibold)
            marksLabel.font = digits
            percentLabel.font = digits
            gradeLabel.font = .systemFont(ofSize: 13, weight: isTotal ? .bold : .semibold)
            resultLabel.font = .systemFont(ofSize: 13, weight: isTotal ? .bold : .semibold)
            labels.forEach { $0.textColor = OneViewReportExamColor.ink }
            switch item.outcome {
            case .pass: resultLabel.textColor = OneViewReportExamColor.pass
            case .fail: resultLabel.textColor = OneViewReportExamColor.fail
            default: resultLabel.textColor = OneViewReportExamColor.ink
            }
            dividerView.backgroundColor = OneViewReportExamColor.divider
            rowTop.constant = isTotal ? 12 : 11
            contentBottom.constant = isTotal ? 12 : 11
        }
        dividerView.isHidden = item.style == .total
        accessibilityTraits = item.style == .header ? .header : .staticText
        accessibilityLabel = item.style == .header
            ? labels.compactMap { $0.text }.joined(separator: ", ")
            : "\(item.subject): \(item.marks) \("marks".translated()), \(item.percent)%, \("grade".translated()) \(item.grade), \(item.outcome.title)"
    }
}
