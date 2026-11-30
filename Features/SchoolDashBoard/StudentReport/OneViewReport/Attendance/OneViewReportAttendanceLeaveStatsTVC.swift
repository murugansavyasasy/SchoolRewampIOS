//
//  OneViewReportAttendanceLeaveStatsTVC.swift
//  School Chimes
//
//  Attendance: three tiles above the leave requests – requests, days asked, waiting.
//  Layout: OneViewReportAttendanceLeaveStatsTVC.xib
//

import UIKit

final class OneViewReportAttendanceLeaveStatsTVC: UITableViewCell {
    static let id = "OneViewReportAttendanceLeaveStatsTVC"

    @IBOutlet weak var requestsTile: OneViewReportCardView!
    @IBOutlet weak var requestsCaption: UILabel!
    @IBOutlet weak var requestsValue: UILabel!
    @IBOutlet weak var daysTile: OneViewReportCardView!
    @IBOutlet weak var daysCaption: UILabel!
    @IBOutlet weak var daysValue: UILabel!
    @IBOutlet weak var waitingTile: OneViewReportCardView!
    @IBOutlet weak var waitingCaption: UILabel!
    @IBOutlet weak var waitingValue: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        for tile in [requestsTile, daysTile, waitingTile] {
            tile?.radius = 16
            tile?.isAccessibilityElement = true
        }
        requestsCaption.text = "Requests".translated()
        daysCaption.text = "Days asked".translated()
        waitingCaption.text = "Waiting".translated()
    }

    func configure(_ stats: OneViewReportLeaveStats) {
        requestsValue.text = stats.requests
        daysValue.text = stats.daysAsked
        waitingValue.text = stats.waiting
        requestsTile.accessibilityLabel = "\(requestsCaption.text ?? ""), \(stats.requests)"
        daysTile.accessibilityLabel = "\(daysCaption.text ?? ""), \(stats.daysAsked)"
        waitingTile.accessibilityLabel = "\(waitingCaption.text ?? ""), \(stats.waiting)"
    }
}
