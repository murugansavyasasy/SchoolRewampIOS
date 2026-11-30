//
//  OneViewReportAttendanceHeroTVC.swift
//  School Chimes
//
//  Attendance: big present % for the whole year or the picked term, with a meter and absent %.
//  Layout: OneViewReportAttendanceHeroTVC.xib
//

import UIKit

final class OneViewReportAttendanceHeroTVC: UITableViewCell {
    static let id = "OneViewReportAttendanceHeroTVC"

    @IBOutlet weak var cardView: OneViewReportCardView!
    @IBOutlet weak var captionLabel: UILabel!
    @IBOutlet weak var percentLabel: UILabel!
    @IBOutlet weak var presentLabel: UILabel!
    @IBOutlet weak var meterView: OneViewReportBarView!
    @IBOutlet weak var absentLabel: UILabel!
    @IBOutlet weak var noteLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        presentLabel.text = "present".translated()
        noteLabel.text = "Half days count as 0.5".translated()
        meterView.trackColor = UIColor(feeHex: "D6E5FF")
        meterView.gap = 0
        meterView.isCapsule = true
        isAccessibilityElement = true
    }

    func configure(_ hero: OneViewReportAttendanceHero) {
        captionLabel.text = hero.caption
        percentLabel.text = hero.presentText
        meterView.setSegments([.init(fraction: CGFloat(min(max(hero.present, 0), 100) / 100), color: OneViewReportExamColor.brand)])
        let absent = NSMutableAttributedString(string: "\("Absent".translated()) ", attributes: [.foregroundColor: OneViewReportExamColor.secondary])
        absent.append(NSAttributedString(string: hero.absentText, attributes: [
            .foregroundColor: OneViewReportExamColor.ink,
            .font: UIFont.systemFont(ofSize: 13, weight: .semibold)
        ]))
        absentLabel.attributedText = absent
        accessibilityLabel = "\(hero.caption): \(hero.presentText) \("present".translated()), \("absent".translated()) \(hero.absentText). \(noteLabel.text ?? "")"
    }
}
