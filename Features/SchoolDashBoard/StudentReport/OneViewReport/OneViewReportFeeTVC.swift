//
//  OneViewReportFeeTVC.swift
//  School Chimes
//
//  "Fee" card: total school fee, paid / pending / discount bar and legend,
//  then the Transport and Hostel rows when the student has them.
//  Layout: OneViewReportFeeTVC.xib
//

import UIKit

enum OneViewReportFeeLineKind {
    case transport, hostel
}

final class OneViewReportFeeTVC: UITableViewCell {
    static let id = "OneViewReportFeeTVC"

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var detailsButton: UIButton!
    @IBOutlet weak var totalCaptionLabel: UILabel!
    @IBOutlet weak var totalLabel: UILabel!
    @IBOutlet weak var barView: OneViewReportBarView!
    @IBOutlet weak var paidTitleLabel: UILabel!
    @IBOutlet weak var paidAmountLabel: UILabel!
    @IBOutlet weak var pendingTitleLabel: UILabel!
    @IBOutlet weak var pendingAmountLabel: UILabel!
    @IBOutlet weak var discountTitleLabel: UILabel!
    @IBOutlet weak var discountAmountLabel: UILabel!
    @IBOutlet weak var linesSeparator: UIView!
    @IBOutlet weak var transportRow: UIView!
    @IBOutlet weak var transportIconContainer: UIView!
    @IBOutlet weak var transportTitleLabel: UILabel!
    @IBOutlet weak var transportSubtitleLabel: UILabel!
    @IBOutlet weak var transportPaidLabel: UILabel!
    @IBOutlet weak var transportPendingLabel: UILabel!
    @IBOutlet weak var hostelSeparator: UIView!
    @IBOutlet weak var hostelRow: UIView!
    @IBOutlet weak var hostelIconContainer: UIView!
    @IBOutlet weak var hostelTitleLabel: UILabel!
    @IBOutlet weak var hostelSubtitleLabel: UILabel!
    @IBOutlet weak var hostelPaidLabel: UILabel!
    @IBOutlet weak var hostelPendingLabel: UILabel!

    var onDetails: (() -> Void)?
    var onLine: ((OneViewReportFeeLineKind) -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = OneViewReportColor.background
        cardView.applyOneViewReportCardStyle()
        titleLabel.text = "Fee".translated()
        totalCaptionLabel.text = "Total school fee".translated()
        detailsButton.applyOneViewReportLinkStyle("Details".translated())
        barView.trackColor = .clear

        for container in [transportIconContainer, hostelIconContainer] {
            container?.backgroundColor = OneViewReportColor.tileBackground
            container?.layer.cornerRadius = 12
        }
        for separator in [linesSeparator, hostelSeparator] {
            separator?.backgroundColor = OneViewReportColor.border
        }
        transportRow.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(transportTapped)))
        hostelRow.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(hostelTapped)))
        transportRow.accessibilityTraits = .button
        hostelRow.accessibilityTraits = .button
    }

    func configure(_ fee: OneViewReportFee) {
        totalLabel.text = fee.total.isEmpty ? "-" : fee.total

        barView.setSegments([
            .init(fraction: CGFloat(fee.paidPercentage / 100), color: OneViewReportColor.paid, label: Self.percentLabel(fee.paidPercentage)),
            .init(fraction: CGFloat(fee.pendingPercentage / 100), color: OneViewReportColor.pending, label: Self.percentLabel(fee.pendingPercentage)),
            .init(fraction: CGFloat(fee.discountPercentage / 100), color: OneViewReportColor.discount, label: Self.percentLabel(fee.discountPercentage))
        ])

        paidTitleLabel.setOneViewReportDot(OneViewReportColor.paid, text: "Paid".translated())
        paidAmountLabel.text = fee.paid.isEmpty ? "-" : fee.paid
        pendingTitleLabel.setOneViewReportDot(OneViewReportColor.pending, text: "Pending".translated())
        pendingAmountLabel.text = fee.pending.isEmpty ? "-" : fee.pending
        let discountTitle = fee.discountPercentageText.isEmpty
            ? "Discount".translated()
            : "\("Discount".translated()) · \(fee.discountPercentageText)%"
        discountTitleLabel.setOneViewReportDot(OneViewReportColor.discount, text: discountTitle)
        discountAmountLabel.text = fee.discount.isEmpty ? "-" : fee.discount

        bind(fee.transport, row: transportRow, title: transportTitleLabel, subtitle: transportSubtitleLabel,
             paid: transportPaidLabel, pending: transportPendingLabel)
        bind(fee.hostel, row: hostelRow, title: hostelTitleLabel, subtitle: hostelSubtitleLabel,
             paid: hostelPaidLabel, pending: hostelPendingLabel)
        linesSeparator.isHidden = fee.transport == nil && fee.hostel == nil
        hostelSeparator.isHidden = fee.transport == nil || fee.hostel == nil
    }

    private func bind(_ line: OneViewReportFeeLine?, row: UIView, title: UILabel, subtitle: UILabel, paid: UILabel, pending: UILabel) {
        row.isHidden = line == nil
        guard let line = line else { return }
        title.text = line.title
        subtitle.text = line.subtitle
        subtitle.isHidden = line.subtitle.isEmpty
        paid.text = "\(line.paid.isEmpty ? "-" : line.paid) \("paid".translated())"
        pending.text = "\(line.pending) \("pending".translated())"
        pending.isHidden = FeeAmount.value(line.pending) <= 0
        row.isAccessibilityElement = true
        row.accessibilityLabel = [line.title, line.subtitle, paid.text ?? "", pending.isHidden ? "" : (pending.text ?? "")]
            .filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// "71%" from 71.43; empty for 0 so the part shows no text.
    private static func percentLabel(_ value: Double) -> String {
        value > 0 ? "\(Int(value.rounded()))%" : ""
    }

    @IBAction func detailsAct(_ sender: UIButton) {
        onDetails?()
    }

    @objc private func transportTapped() { onLine?(.transport) }
    @objc private func hostelTapped() { onLine?(.hostel) }
}
