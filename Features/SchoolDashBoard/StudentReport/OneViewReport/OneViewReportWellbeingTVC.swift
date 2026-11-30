//
//  OneViewReportWellbeingTVC.swift
//  School Chimes
//
//  "Well-being" card: positive vs negative bar and the four counts
//  (positive behaviour, accomplishments, negative incidents, indisciplinary).
//  Layout: OneViewReportWellbeingTVC.xib
//

import UIKit

final class OneViewReportWellbeingTVC: UITableViewCell {
    static let id = "OneViewReportWellbeingTVC"

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var detailsButton: UIButton!
    @IBOutlet weak var barView: OneViewReportBarView!
    @IBOutlet weak var positiveLabel: UILabel!
    @IBOutlet weak var negativeLabel: UILabel!
    @IBOutlet weak var positiveBehaviourTile: UIView!
    @IBOutlet weak var positiveBehaviourTitleLabel: UILabel!
    @IBOutlet weak var positiveBehaviourValueLabel: UILabel!
    @IBOutlet weak var accomplishmentTile: UIView!
    @IBOutlet weak var accomplishmentTitleLabel: UILabel!
    @IBOutlet weak var accomplishmentValueLabel: UILabel!
    @IBOutlet weak var negativeIncidentTile: UIView!
    @IBOutlet weak var negativeIncidentTitleLabel: UILabel!
    @IBOutlet weak var negativeIncidentValueLabel: UILabel!
    @IBOutlet weak var indisciplinaryTile: UIView!
    @IBOutlet weak var indisciplinaryTitleLabel: UILabel!
    @IBOutlet weak var indisciplinaryValueLabel: UILabel!

    var onDetails: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = OneViewReportColor.background
        cardView.applyOneViewReportCardStyle()
        titleLabel.text = "Well-being".translated()
        detailsButton.applyOneViewReportLinkStyle("Details".translated())
        barView.trackColor = OneViewReportColor.track

        for tile in [positiveBehaviourTile, accomplishmentTile, negativeIncidentTile, indisciplinaryTile] {
            tile?.backgroundColor = OneViewReportColor.tileBackground
            tile?.layer.cornerRadius = 14
            tile?.isAccessibilityElement = true
        }
        positiveBehaviourTitleLabel.setOneViewReportDot(OneViewReportColor.positive, text: "Positive behaviour".translated())
        accomplishmentTitleLabel.setOneViewReportDot(OneViewReportColor.positive, text: "Accomplishments".translated())
        negativeIncidentTitleLabel.setOneViewReportDot(OneViewReportColor.negative, text: "Negative incidents".translated())
        indisciplinaryTitleLabel.setOneViewReportDot(OneViewReportColor.negative, text: "Indisciplinary".translated())
    }

    func configure(_ wellbeing: OneViewReportWellbeing) {
        let total = CGFloat(wellbeing.positive + wellbeing.negative)
        if total > 0 {
            barView.setSegments([
                .init(fraction: CGFloat(wellbeing.positive) / total, color: OneViewReportColor.positive),
                .init(fraction: CGFloat(wellbeing.negative) / total, color: OneViewReportColor.negative)
            ])
        } else {
            // Nothing recorded yet: show only the grey track.
            barView.setSegments([])
        }
        positiveLabel.setOneViewReportDot(OneViewReportColor.positive, text: "\(wellbeing.positive) \("positive".translated())")
        negativeLabel.setOneViewReportDot(OneViewReportColor.negative, text: "\(wellbeing.negative) \("negative".translated())")

        let tiles: [(UIView, UILabel, UILabel, Int)] = [
            (positiveBehaviourTile, positiveBehaviourTitleLabel, positiveBehaviourValueLabel, wellbeing.positiveBehaviour),
            (accomplishmentTile, accomplishmentTitleLabel, accomplishmentValueLabel, wellbeing.accomplishments),
            (negativeIncidentTile, negativeIncidentTitleLabel, negativeIncidentValueLabel, wellbeing.negativeIncidents),
            (indisciplinaryTile, indisciplinaryTitleLabel, indisciplinaryValueLabel, wellbeing.indisciplinary)
        ]
        for (tile, title, value, count) in tiles {
            value.text = "\(count)"
            tile.accessibilityLabel = "\(title.attributedText?.string.dropFirst(2) ?? ""), \(count)"
        }
    }

    @IBAction func detailsAct(_ sender: UIButton) {
        onDetails?()
    }
}
