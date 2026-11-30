//
//  OneViewReportExamCardTVC.swift
//  School Chimes
//
//  Exam overview: one exam (tap → Exam detail) or term card – name, %, grade, rank,
//  pass / fail and "marks · class avg · highest".
//  Layout: OneViewReportExamCardTVC.xib
//

import UIKit

final class OneViewReportExamCardTVC: UITableViewCell {
    static let id = "OneViewReportExamCardTVC"

    @IBOutlet weak var cardView: OneViewReportCardView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var percentLabel: UILabel!
    @IBOutlet weak var chevronView: UIImageView!
    @IBOutlet weak var gradePill: StudentFeePillLabel!
    @IBOutlet weak var rankPill: StudentFeePillLabel!
    @IBOutlet weak var outcomePill: StudentFeePillLabel!
    @IBOutlet weak var lineLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        chevronView.tintColor = OneViewReportExamColor.muted
        isAccessibilityElement = true
    }

    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        cardView.alpha = highlighted && !chevronView.isHidden ? 0.6 : 1
    }

    func configure(_ card: OneViewReportExamCard) {
        nameLabel.text = card.name
        subtitleLabel.text = card.subtitle
        subtitleLabel.isHidden = card.subtitle.isEmpty
        percentLabel.text = card.percent
        chevronView.isHidden = card.exam == nil
        gradePill.applyExamPill(.grade, text: card.grade)
        gradePill.isHidden = card.grade.isEmpty
        rankPill.applyExamPill(.rank, text: card.rank)
        rankPill.isHidden = card.rank.isEmpty
        OneViewReportExamOutcomePill.apply(card.outcome, to: outcomePill)
        lineLabel.text = card.line

        accessibilityLabel = [card.name, card.subtitle, card.percent, card.grade, card.rank,
                              outcomePill.isHidden ? "" : card.outcome.title, card.line]
            .filter { !$0.isEmpty }.joined(separator: ", ")
        accessibilityTraits = card.exam == nil ? .staticText : .button
    }
}
