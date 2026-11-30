//
//  OneViewReportExamCompareRowTVC.swift
//  School Chimes
//
//  Exam detail: one subject in "You vs class" – the student's % as a bar with the
//  class average and class highest marked on it.
//  Layout: OneViewReportExamCompareRowTVC.xib
//

import UIKit

final class OneViewReportExamCompareRowTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportExamCompareRowTVC"

    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    @IBOutlet weak var barView: OneViewReportCompareBarView!
    @IBOutlet weak var noteLabel: UILabel!

    override var middlePadding: CGFloat { 7 }
    override var lastPadding: CGFloat { 16 }

    override func awakeFromNib() {
        super.awakeFromNib()
        isAccessibilityElement = true
    }

    func configure(_ item: OneViewReportExamCompareItem) {
        nameLabel.text = item.name
        valueLabel.text = item.youText
        barView.you = item.you
        barView.classAverage = item.classAverage
        barView.classHighest = item.classHighest
        noteLabel.text = item.note
        accessibilityLabel = "\(item.name): \("you".translated()) \(item.youText), \(item.note)"
    }
}
