//
//  OneViewReportExamResultTVC.swift
//  School Chimes
//
//  Exam detail: result card – %, grade, pass / fail, marks and rank / class figures.
//  Layout: OneViewReportExamResultTVC.xib
//

import UIKit

final class OneViewReportExamResultTVC: UITableViewCell {
    static let id = "OneViewReportExamResultTVC"

    @IBOutlet weak var cardView: OneViewReportCardView!
    @IBOutlet weak var percentLabel: UILabel!
    @IBOutlet weak var gradePill: StudentFeePillLabel!
    @IBOutlet weak var outcomePill: StudentFeePillLabel!
    @IBOutlet weak var marksLabel: UILabel!
    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var rankCaption: UILabel!
    @IBOutlet weak var rankValue: UILabel!
    @IBOutlet weak var classSizeCaption: UILabel!
    @IBOutlet weak var classSizeValue: UILabel!
    @IBOutlet weak var classAverageCaption: UILabel!
    @IBOutlet weak var classAverageValue: UILabel!
    @IBOutlet weak var classHighestCaption: UILabel!
    @IBOutlet weak var classHighestValue: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        dividerView.backgroundColor = OneViewReportExamColor.divider
        rankCaption.text = "Rank".translated()
        classSizeCaption.text = "Class size".translated()
        classAverageCaption.text = "Class average".translated()
        classHighestCaption.text = "Class highest".translated()
    }

    func configure(_ result: OneViewReportExamResultSummary) {
        percentLabel.text = result.percent
        gradePill.applyExamPill(.grade, text: result.grade, fontSize: 14)
        gradePill.isHidden = result.grade.isEmpty
        OneViewReportExamOutcomePill.apply(result.outcome, to: outcomePill)
        marksLabel.text = result.marksLine
        rankValue.text = result.rank
        classSizeValue.text = result.classSize
        classAverageValue.text = result.classAverage
        classHighestValue.text = result.classHighest
    }
}
