//
//  OneViewReportExamBarRowTVC.swift
//  School Chimes
//
//  Exam subjects: one subject in "Subjects across exams" – older and latest exam bars.
//  The last subject also draws the 0 / 50 / 100 scale.
//  Layout: OneViewReportExamBarRowTVC.xib
//

import UIKit

final class OneViewReportExamBarRowTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportExamBarRowTVC"

    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var barsView: OneViewReportSubjectBarsView!

    override var middlePadding: CGFloat { 7 }
    override var lastPadding: CGFloat { 16 }

    override func awakeFromNib() {
        super.awakeFromNib()
        isAccessibilityElement = true
    }

    func configure(_ item: OneViewReportExamBarItem, showsOlder: Bool) {
        nameLabel.text = item.name
        barsView.showsOlder = showsOlder
        barsView.older = item.older
        barsView.latest = item.latest
        barsView.latestLabel = item.latestLabel
        let older = item.older.map { "\($0.oneViewReportText)%" } ?? "—"
        let latest = item.latest.map { "\($0.oneViewReportText)%" } ?? "—"
        accessibilityLabel = showsOlder
            ? "\(item.name): \("earlier".translated()) \(older), \("latest".translated()) \(latest)"
            : "\(item.name): \(latest)"
    }

    override func setCardPosition(isFirst: Bool, isLast: Bool) {
        super.setCardPosition(isFirst: isFirst, isLast: isLast)
        barsView.showsAxis = isLast
    }
}
