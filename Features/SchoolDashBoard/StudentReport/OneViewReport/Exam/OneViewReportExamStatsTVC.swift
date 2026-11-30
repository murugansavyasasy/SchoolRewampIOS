//
//  OneViewReportExamStatsTVC.swift
//  School Chimes
//
//  Exam overview: 2 × 2 tiles – average score, best rank, vs class average, trend.
//  Layout: OneViewReportExamStatsTVC.xib
//

import UIKit

final class OneViewReportExamStatsTVC: UITableViewCell {
    static let id = "OneViewReportExamStatsTVC"

    @IBOutlet weak var averageTile: OneViewReportCardView!
    @IBOutlet weak var averageCaption: UILabel!
    @IBOutlet weak var averageValue: UILabel!
    @IBOutlet weak var averageNote: UILabel!
    @IBOutlet weak var rankTile: OneViewReportCardView!
    @IBOutlet weak var rankCaption: UILabel!
    @IBOutlet weak var rankValue: UILabel!
    @IBOutlet weak var rankNote: UILabel!
    @IBOutlet weak var vsClassTile: OneViewReportCardView!
    @IBOutlet weak var vsClassCaption: UILabel!
    @IBOutlet weak var vsClassValue: UILabel!
    @IBOutlet weak var vsClassNote: UILabel!
    @IBOutlet weak var trendTile: OneViewReportCardView!
    @IBOutlet weak var trendCaption: UILabel!
    @IBOutlet weak var trendValue: UILabel!
    @IBOutlet weak var trendNote: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        for tile in [averageTile, rankTile, vsClassTile, trendTile] {
            tile?.radius = 18
            tile?.isAccessibilityElement = true
        }
        averageCaption.text = "Average score".translated()
        rankCaption.text = "Best rank".translated()
        vsClassCaption.text = "Vs class average".translated()
        trendCaption.text = "Trend".translated()
    }

    func configure(_ stats: OneViewReportExamStats) {
        averageValue.text = stats.average
        averageNote.text = stats.averageNote
        rankValue.text = stats.bestRank
        rankNote.text = stats.bestRankNote
        vsClassValue.text = stats.vsClass
        vsClassNote.text = stats.vsClassNote
        trendNote.text = stats.trendNote

        // Trend: arrow + label, green when improving, red when declining.
        let color: UIColor
        let symbol: String
        switch stats.trend {
        case .up: color = OneViewReportExamColor.pass; symbol = "arrow.up"
        case .steady: color = OneViewReportExamColor.ink; symbol = "arrow.right"
        case .down: color = OneViewReportExamColor.fail; symbol = "arrow.down"
        }
        let text = NSMutableAttributedString()
        if let image = UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .bold))?
            .withTintColor(color, renderingMode: .alwaysOriginal) {
            text.append(NSAttributedString(attachment: NSTextAttachment(image: image)))
            text.append(NSAttributedString(string: " "))
        }
        text.append(NSAttributedString(string: stats.trend.title, attributes: [.foregroundColor: color]))
        trendValue.attributedText = text

        for (tile, labels) in [(averageTile, [averageCaption, averageValue, averageNote]),
                               (rankTile, [rankCaption, rankValue, rankNote]),
                               (vsClassTile, [vsClassCaption, vsClassValue, vsClassNote]),
                               (trendTile, [trendCaption, trendValue, trendNote])] {
            tile?.accessibilityLabel = labels.compactMap { $0?.attributedText?.string ?? $0?.text }.joined(separator: ", ")
        }
    }
}
