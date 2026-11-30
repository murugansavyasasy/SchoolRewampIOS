//
//  OneViewReportWellbeingSummaryTVC.swift
//  School Chimes
//
//  Well-being: positive / negative split bar and the four counts.
//  Layout: OneViewReportWellbeingSummaryTVC.xib
//

import UIKit

final class OneViewReportWellbeingSummaryTVC: UITableViewCell {
    static let id = "OneViewReportWellbeingSummaryTVC"

    @IBOutlet weak var cardView: OneViewReportCardView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var barView: OneViewReportBarView!
    @IBOutlet weak var positiveLabel: UILabel!
    @IBOutlet weak var negativeLabel: UILabel!
    @IBOutlet weak var behaviourTile: UIView!
    @IBOutlet weak var behaviourTitle: UILabel!
    @IBOutlet weak var behaviourValue: UILabel!
    @IBOutlet weak var accomplishmentTile: UIView!
    @IBOutlet weak var accomplishmentTitle: UILabel!
    @IBOutlet weak var accomplishmentValue: UILabel!
    @IBOutlet weak var incidentTile: UIView!
    @IBOutlet weak var incidentTitle: UILabel!
    @IBOutlet weak var incidentValue: UILabel!
    @IBOutlet weak var indisciplinaryTile: UIView!
    @IBOutlet weak var indisciplinaryTitle: UILabel!
    @IBOutlet weak var indisciplinaryValue: UILabel!

    private let positiveColor = OneViewReportExamColor.brand
    private let negativeColor = OneViewReportExamColor.classAverage

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        // The APIs return every record of the student, so the card is not limited to this year.
        titleLabel.text = "All records".translated()
        titleLabel.accessibilityTraits = .header
        barView.gap = 2
        barView.isCapsule = true
        for tile in [behaviourTile, accomplishmentTile, incidentTile, indisciplinaryTile] {
            tile?.backgroundColor = OneViewReportExamColor.readout
            tile?.layer.cornerRadius = 14
            tile?.isAccessibilityElement = true
        }
        behaviourTitle.setOneViewReportDot(positiveColor, text: "Positive behaviour".translated())
        accomplishmentTitle.setOneViewReportDot(positiveColor, text: "Accomplishments".translated())
        incidentTitle.setOneViewReportDot(negativeColor, text: "Negative incidents".translated())
        indisciplinaryTitle.setOneViewReportDot(negativeColor, text: "Indisciplinary".translated())
    }

    func configure(_ s: OneViewReportWellbeingSummary) {
        let total = CGFloat(s.positive + s.negative)
        barView.trackColor = total > 0 ? .clear : OneViewReportColor.track
        barView.setSegments(total > 0 ? [
            .init(fraction: CGFloat(s.positive) / total, color: positiveColor),
            .init(fraction: CGFloat(s.negative) / total, color: negativeColor)
        ] : [])
        barView.isAccessibilityElement = true
        barView.accessibilityLabel = "\(s.positive) \("positive entries and".translated()) \(s.negative) \("negative entries".translated())"
        positiveLabel.setOneViewReportDot(positiveColor, text: "\(s.positive) \("positive".translated())")
        negativeLabel.setOneViewReportDot(negativeColor, text: "\(s.negative) \("negative".translated())")

        for (tile, title, value, count) in [(behaviourTile, behaviourTitle, behaviourValue, s.positiveBehaviour),
                                            (accomplishmentTile, accomplishmentTitle, accomplishmentValue, s.accomplishments),
                                            (incidentTile, incidentTitle, incidentValue, s.negativeIncidents),
                                            (indisciplinaryTile, indisciplinaryTitle, indisciplinaryValue, s.indisciplinary)] {
            value?.text = "\(count)"
            tile?.accessibilityLabel = "\(title?.attributedText?.string.dropFirst(2) ?? ""), \(count)"
        }
    }
}
