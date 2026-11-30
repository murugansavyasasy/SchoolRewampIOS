//
//  OneViewReportAttendanceLeaveTVC.swift
//  School Chimes
//
//  Attendance: one leave request – reason, status (approved / rejected / waiting),
//  dates, number of days and the date it was applied.
//  Layout: OneViewReportAttendanceLeaveTVC.xib
//

import UIKit

final class OneViewReportAttendanceLeaveTVC: UITableViewCell {
    static let id = "OneViewReportAttendanceLeaveTVC"

    @IBOutlet weak var cardView: OneViewReportCardView!
    @IBOutlet weak var reasonLabel: UILabel!
    @IBOutlet weak var statusPill: StudentFeePillLabel!
    @IBOutlet weak var iconContainer: UIView!
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var datesLabel: UILabel!
    @IBOutlet weak var detailLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        iconContainer.backgroundColor = OneViewReportExamColor.divider
        iconContainer.layer.cornerRadius = 10
        iconView.image = UIImage(systemName: "calendar")
        iconView.tintColor = OneViewReportExamColor.secondary
        isAccessibilityElement = true
    }

    func configure(_ leave: OneViewReportLeaveItem) {
        reasonLabel.text = leave.reason
        statusPill.applyExamPill(leave.status.pill, text: leave.statusText)
        datesLabel.text = leave.dates
        detailLabel.text = leave.detail
        accessibilityLabel = "\(leave.reason), \(leave.statusText), \(leave.dates), \(leave.detail)"
    }
}
