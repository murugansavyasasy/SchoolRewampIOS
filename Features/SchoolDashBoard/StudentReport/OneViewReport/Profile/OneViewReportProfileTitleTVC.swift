//
//  OneViewReportProfileTitleTVC.swift
//  School Chimes
//
//  Profile page: top of a card with its title ("Basic details", "Father", …).
//  The card continues in the OneViewReportProfileFieldTVC rows below it.
//  Layout: OneViewReportProfileTitleTVC.xib
//

import UIKit

final class OneViewReportProfileTitleTVC: UITableViewCell {
    static let id = "OneViewReportProfileTitleTVC"

    @IBOutlet weak var cardView: OneViewReportCardView!
    @IBOutlet weak var titleLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        cardView.setSegment(isFirst: true, isLast: false)
        titleLabel.accessibilityTraits = .header
    }

    func configure(_ title: String) {
        titleLabel.text = title
    }
}
