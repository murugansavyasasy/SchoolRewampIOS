//
//  OneViewReportExamRankRowTVC.swift
//  School Chimes
//
//  Exam subjects: one subject in "Strongest subjects" (numbered badge) or
//  "Needs attention" (warning badge) with its average.
//  Layout: OneViewReportExamRankRowTVC.xib
//

import UIKit

final class OneViewReportExamRankRowTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportExamRankRowTVC"

    @IBOutlet weak var badgeLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!

    override var lastPadding: CGFloat { 10 }

    override func awakeFromNib() {
        super.awakeFromNib()
        badgeLabel.layer.cornerRadius = 12
        badgeLabel.clipsToBounds = true
        isAccessibilityElement = true
    }

    func configure(_ item: OneViewReportExamRankItem) {
        nameLabel.text = item.name
        valueLabel.text = item.value
        switch item.badge {
        case .number(let rank):
            let colors = OneViewReportExamPillStyle.grade.colors
            badgeLabel.attributedText = nil
            badgeLabel.text = rank
            badgeLabel.textColor = colors.text
            badgeLabel.backgroundColor = colors.background
            accessibilityLabel = "\(rank). \(item.name), \(item.value)"
        case .warning:
            let colors = OneViewReportExamPillStyle.warning.colors
            if let image = UIImage(systemName: "exclamationmark", withConfiguration: UIImage.SymbolConfiguration(pointSize: 11, weight: .heavy))?
                .withTintColor(colors.text, renderingMode: .alwaysOriginal) {
                badgeLabel.attributedText = NSAttributedString(attachment: NSTextAttachment(image: image))
            }
            badgeLabel.backgroundColor = colors.background
            accessibilityLabel = "\(item.name), \(item.value), \("needs attention".translated())"
        }
    }
}
