//
//  OneViewReportAttendanceTVC.swift
//  School Chimes
//
//  "Attendance" card: present % for the year, progress bar and absent %.
//  Layout: OneViewReportAttendanceTVC.xib
//

import UIKit

final class OneViewReportAttendanceTVC: UITableViewCell {
    static let id = "OneViewReportAttendanceTVC"

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var detailsButton: UIButton!
    @IBOutlet weak var percentLabel: UILabel!
    @IBOutlet weak var captionLabel: UILabel!
    @IBOutlet weak var barView: OneViewReportBarView!
    @IBOutlet weak var absentLabel: UILabel!

    var onDetails: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = OneViewReportColor.background
        cardView.applyOneViewReportCardStyle()
        titleLabel.text = "Attendance".translated()
        captionLabel.text = "present this year".translated()
        detailsButton.applyOneViewReportLinkStyle("Details".translated())
        barView.trackColor = OneViewReportColor.track
        barView.gap = 0
    }

    func configure(_ attendance: OneViewReportAttendance) {
        percentLabel.text = "\(attendance.present)%"
        absentLabel.text = "\("Absent".translated()) \(attendance.absent)%"
        barView.setSegments([.init(fraction: CGFloat(attendance.present / 100.0), color: OneViewReportColor.paid)])
        cardView.accessibilityLabel = "\(titleLabel.text ?? ""), \(percentLabel.text ?? "") \(captionLabel.text ?? ""), \(absentLabel.text ?? "")"
    }

    @IBAction func detailsAct(_ sender: UIButton) {
        onDetails?()
    }
}
