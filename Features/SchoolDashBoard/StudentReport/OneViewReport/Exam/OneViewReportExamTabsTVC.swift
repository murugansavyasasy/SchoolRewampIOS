//
//  OneViewReportExamTabsTVC.swift
//  School Chimes
//
//  Exam page: "Overview | Subjects" switch at the top of the list.
//  Layout: OneViewReportExamTabsTVC.xib
//

import UIKit

final class OneViewReportExamTabsTVC: UITableViewCell {
    static let id = "OneViewReportExamTabsTVC"

    @IBOutlet weak var trackView: UIView!
    @IBOutlet weak var overviewButton: UIButton!
    @IBOutlet weak var subjectsButton: UIButton!

    var onSelect: ((OneViewReportExamTab) -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        trackView.backgroundColor = OneViewReportExamColor.segmentTrack
        trackView.layer.cornerRadius = 14
        overviewButton.setTitle("Overview".translated(), for: .normal)
        subjectsButton.setTitle("Subjects".translated(), for: .normal)
        for button in [overviewButton, subjectsButton] {
            button?.layer.cornerRadius = 10
            button?.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
            button?.layer.shadowColor = OneViewReportExamColor.ink.cgColor
            button?.layer.shadowOffset = CGSize(width: 0, height: 1)
            button?.layer.shadowRadius = 1.5
        }
    }

    /// Other pages reuse this switch with their own titles (e.g. "Fee details | Payments").
    func setTitles(_ first: String, _ second: String) {
        overviewButton.setTitle(first, for: .normal)
        subjectsButton.setTitle(second, for: .normal)
    }

    func configure(_ selected: OneViewReportExamTab) {
        for (button, tab) in [(overviewButton, OneViewReportExamTab.overview), (subjectsButton, .subjects)] {
            let isSelected = tab == selected
            button?.backgroundColor = isSelected ? .white : .clear
            button?.setTitleColor(isSelected ? OneViewReportExamColor.ink : OneViewReportExamColor.secondary, for: .normal)
            button?.layer.shadowOpacity = isSelected ? 0.12 : 0
            button?.accessibilityTraits = isSelected ? [.button, .selected] : .button
        }
    }

    @IBAction func overviewAct(_ sender: UIButton) { onSelect?(.overview) }
    @IBAction func subjectsAct(_ sender: UIButton) { onSelect?(.subjects) }
}
