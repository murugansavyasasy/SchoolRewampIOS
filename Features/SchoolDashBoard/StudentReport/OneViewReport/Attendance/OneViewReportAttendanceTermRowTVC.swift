//
//  OneViewReportAttendanceTermRowTVC.swift
//  School Chimes
//
//  Attendance: one term in the "By term" card – present %, absent % and a meter.
//  Part of a multi-row card (see OneViewReportExamCardRowTVC).
//  Layout: OneViewReportAttendanceTermRowTVC.xib
//

import UIKit

final class OneViewReportAttendanceTermRowTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportAttendanceTermRowTVC"

    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var presentLabel: UILabel!
    @IBOutlet weak var absentLabel: UILabel!
    @IBOutlet weak var meterView: OneViewReportBarView!

    override var middlePadding: CGFloat { 6 }
    override var lastPadding: CGFloat { 16 }

    override func awakeFromNib() {
        super.awakeFromNib()
        meterView.trackColor = UIColor(feeHex: "D6E5FF")
        meterView.gap = 0
        meterView.isCapsule = true
        isAccessibilityElement = true
    }

    func configure(_ item: OneViewReportAttendanceTermItem) {
        nameLabel.text = item.name
        presentLabel.text = item.presentText
        absentLabel.text = item.absentText
        meterView.setSegments([.init(fraction: CGFloat(min(max(item.present, 0), 100) / 100), color: OneViewReportExamColor.brand)])
        accessibilityLabel = "\(item.name): \("present".translated()) \(item.presentText), \(item.absentText)"
    }
}
