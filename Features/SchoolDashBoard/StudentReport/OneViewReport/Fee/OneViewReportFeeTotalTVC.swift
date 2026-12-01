//
//  OneViewReportFeeTotalTVC.swift
//  School Chimes
//
//  Fee details tab, top card: "TOTAL FEE", amount, "71.43% paid" pill, "… still due",
//  "Collected over time" chart with its summary line, and the Paid / Pending / Discount tiles.
//  Layout: OneViewReportFeeTotalTVC.xib
//

import UIKit

final class OneViewReportFeeTotalTVC: UITableViewCell {
    static let id = "OneViewReportFeeTotalTVC"

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var mainStack: UIStackView!
    @IBOutlet weak var captionLabel: UILabel!
    @IBOutlet weak var totalLabel: UILabel!
    @IBOutlet weak var badgeLabel: StudentFeePillLabel!
    @IBOutlet weak var dueLabel: UILabel!
    @IBOutlet weak var chartSection: UIStackView!
    @IBOutlet weak var chartTitleLabel: UILabel!
    @IBOutlet weak var chartView: OneViewReportFeeCollectionChartView!
    @IBOutlet weak var chartNoteLabel: UILabel!
    @IBOutlet weak var paidTile: UIView!
    @IBOutlet weak var pendingTile: UIView!
    @IBOutlet weak var discountTile: UIView!
    @IBOutlet weak var paidCaption: UILabel!
    @IBOutlet weak var paidValue: UILabel!
    @IBOutlet weak var pendingCaption: UILabel!
    @IBOutlet weak var pendingValue: UILabel!
    @IBOutlet weak var discountCaption: UILabel!
    @IBOutlet weak var discountValue: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        cardView.applyOneViewReportCardStyle(radius: 24)

        captionLabel.attributedText = NSAttributedString(string: "Total fee".translated().uppercased(), attributes: [.kern: 1.2])
        chartTitleLabel.text = "Collected over time".translated()
        for tile in [paidTile, pendingTile, discountTile] {
            tile?.layer.cornerRadius = 14
        }
        for value in [paidValue, pendingValue, discountValue] {
            value?.adjustsFontSizeToFitWidth = true
            value?.minimumScaleFactor = 0.7
        }
        paidCaption.attributedText = Self.square(OneViewReportColor.paid, text: "Paid".translated())
        pendingCaption.attributedText = Self.square(OneViewReportColor.pending, text: "Pending".translated())
        discountCaption.attributedText = Self.square(OneViewReportColor.discount, text: "Discount".translated())

        // Header → due line close together; bigger gaps before the chart and the tiles.
        mainStack.setCustomSpacing(18, after: dueLabel)
        mainStack.setCustomSpacing(16, after: chartSection)
        isAccessibilityElement = true
    }

    func configure(_ card: OneViewReportFeeTotalCard) {
        totalLabel.text = card.total.isEmpty ? "—" : card.total
        badgeLabel.isHidden = card.badge.isEmpty
        if !card.badge.isEmpty {
            badgeLabel.applyExamPill(.grade, text: card.badge, fontSize: 14)
        }

        dueLabel.textColor = card.isFullyPaid ? OneViewReportExamColor.pass : OneViewReportColor.pendingText
        if card.isFullyPaid {
            dueLabel.attributedText = Self.iconText("checkmark.circle", color: OneViewReportExamColor.pass, text: "Fully paid".translated())
        } else {
            dueLabel.attributedText = Self.iconText("clock", color: OneViewReportColor.pendingText,
                                                    text: "\(card.pending.isEmpty ? "—" : card.pending) \("still due".translated())")
        }

        chartSection.isHidden = card.chart == nil
        if let chart = card.chart {
            chartView.configure(chart)
        }
        chartNoteLabel.text = card.chartNote
        chartNoteLabel.isHidden = card.chartNote.isEmpty

        paidValue.text = card.paid.isEmpty ? "—" : card.paid
        pendingValue.text = card.pending.isEmpty ? "—" : card.pending
        discountValue.text = card.discount.isEmpty ? "—" : card.discount

        accessibilityLabel = "\("Total fee".translated()) \(totalLabel.text ?? ""), \(card.badge). \(dueLabel.text ?? ""). "
            + "\(card.chartNote). \("Paid".translated()) \(paidValue.text ?? ""), "
            + "\("Pending".translated()) \(pendingValue.text ?? ""), \("Discount".translated()) \(discountValue.text ?? "")"
    }

    /// "■ Paid" with a small coloured square.
    private static func square(_ color: UIColor, text: String) -> NSAttributedString {
        iconText("square.fill", color: color, text: text, pointSize: 9)
    }

    /// SF Symbol in `color` followed by `text` (the label keeps its own font / colour for the text).
    private static func iconText(_ symbol: String, color: UIColor, text: String, pointSize: CGFloat = 13) -> NSAttributedString {
        let result = NSMutableAttributedString()
        if let image = UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: pointSize, weight: .bold))?
            .withTintColor(color, renderingMode: .alwaysOriginal) {
            let attachment = NSTextAttachment(image: image)
            attachment.bounds = CGRect(x: 0, y: pointSize < 12 ? 0 : -2, width: image.size.width, height: image.size.height)
            result.append(NSAttributedString(attachment: attachment))
            result.append(NSAttributedString(string: "  "))
        }
        result.append(NSAttributedString(string: text))
        return result
    }
}
