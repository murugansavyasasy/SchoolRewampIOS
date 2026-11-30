//
//  OneViewReportExamLatestTVC.swift
//  School Chimes
//
//  Exam overview: "Latest exam" card – big %, grade, pass / fail and rank · class average.
//  Layout: OneViewReportExamLatestTVC.xib
//

import UIKit

final class OneViewReportExamLatestTVC: UITableViewCell {
    static let id = "OneViewReportExamLatestTVC"

    @IBOutlet weak var cardView: OneViewReportCardView!
    @IBOutlet weak var captionLabel: UILabel!
    @IBOutlet weak var termLabel: UILabel!
    @IBOutlet weak var percentLabel: UILabel!
    @IBOutlet weak var gradePill: StudentFeePillLabel!
    @IBOutlet weak var outcomePill: StudentFeePillLabel!
    @IBOutlet weak var lineLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
    }

    func configure(_ latest: OneViewReportExamLatest) {
        captionLabel.text = latest.caption
        termLabel.text = latest.term
        termLabel.isHidden = latest.term.isEmpty
        percentLabel.text = latest.percent
        gradePill.applyExamPill(.grade, text: latest.grade, fontSize: 14)
        gradePill.isHidden = latest.grade.isEmpty
        OneViewReportExamOutcomePill.apply(latest.outcome, to: outcomePill)
        lineLabel.text = latest.line
    }
}

/// Shows "✓ Pass" / "✕ Fail" (hidden when the exam has no result).
enum OneViewReportExamOutcomePill {
    static func apply(_ outcome: OneViewReportExamOutcome, to label: StudentFeePillLabel) {
        switch outcome {
        case .pass:
            label.applyExamPill(.pass, text: outcome.title)
            label.isHidden = false
        case .fail:
            label.applyExamPill(.fail, text: outcome.title)
            label.isHidden = false
        case .other(let text):
            label.applyExamPill(.rank, text: text)
            label.isHidden = false
        case .none:
            label.isHidden = true
        }
    }
}
