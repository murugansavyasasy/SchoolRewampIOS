//
//  OneViewReportExamCardRowTVC.swift
//  School Chimes
//
//  Base class of the Exam rows that form part of a card spanning several table rows
//  (card title, ranked subject, bar, analysis, compare, marks rows).
//  The first row of a card rounds its top corners; the last one rounds the bottom,
//  adds the card's bottom padding and the gap to the next card.
//

import UIKit

class OneViewReportExamCardRowTVC: UITableViewCell {

    @IBOutlet weak var cardView: OneViewReportCardView!
    /// Space between the card and the next one (0 inside a card, 16 after its last row).
    @IBOutlet weak var cardBottom: NSLayoutConstraint!
    /// Padding between the row content and the bottom of the card.
    @IBOutlet weak var rowBottom: NSLayoutConstraint!

    /// Row bottom padding when this row is in the middle / at the end of its card.
    var middlePadding: CGFloat { 0 }
    var lastPadding: CGFloat { 16 }

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
    }

    func setCardPosition(isFirst: Bool, isLast: Bool) {
        cardView.setSegment(isFirst: isFirst, isLast: isLast)
        cardBottom.constant = isLast ? 16 : 0
        rowBottom.constant = isLast ? lastPadding : middlePadding
    }
}
