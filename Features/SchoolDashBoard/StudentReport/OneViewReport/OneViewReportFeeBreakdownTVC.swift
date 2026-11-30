//
//  OneViewReportFeeBreakdownTVC.swift
//  School Chimes
//
//  "Transport fee" / "Hostel fee" card: total, paid / pending / discount bar and legend.
//  Used by the Transport and Hostel pages. Layout: OneViewReportFeeBreakdownTVC.xib
//

import UIKit

/// Amounts arrive formatted ("₹1,000.00"); shares are worked out from them.
struct OneViewReportFeeBreakdown {
    let caption: String
    let total: String
    let paid: String
    let pending: String
    let discount: String
    /// Optional pill next to the total ("66.67% paid").
    var badge: String = ""

    init(caption: String, total: String?, paid: String?, pending: String?, discount: String?, badge: String = "") {
        self.caption = caption
        self.badge = badge
        self.total = OneViewReportExamText.clean(total)
        self.paid = OneViewReportExamText.clean(paid)
        self.pending = OneViewReportExamText.clean(pending)
        self.discount = OneViewReportExamText.clean(discount)
    }

    /// 0...1 shares of the total.
    private func share(_ amount: String) -> Double {
        let totalValue = FeeAmount.value(total)
        return totalValue > 0 ? min(max(FeeAmount.value(amount) / totalValue, 0), 1) : 0
    }

    var paidShare: Double { share(paid) }
    var pendingShare: Double { share(pending) }
    var discountShare: Double { share(discount) }

    /// The card is shown whenever the API sends amounts, even when they are all ₹0.00;
    /// it is left out only when no amount was sent at all.
    var hasValues: Bool { [total, paid, pending, discount].contains { !$0.isEmpty } }
}

final class OneViewReportFeeBreakdownTVC: UITableViewCell {
    static let id = "OneViewReportFeeBreakdownTVC"

    @IBOutlet weak var cardView: OneViewReportCardView!
    @IBOutlet weak var captionLabel: UILabel!
    @IBOutlet weak var totalLabel: UILabel!
    @IBOutlet weak var badgePill: StudentFeePillLabel!
    @IBOutlet weak var barView: OneViewReportBarView!
    @IBOutlet weak var paidTitleLabel: UILabel!
    @IBOutlet weak var paidValueLabel: UILabel!
    @IBOutlet weak var pendingTitleLabel: UILabel!
    @IBOutlet weak var pendingValueLabel: UILabel!
    @IBOutlet weak var discountTitleLabel: UILabel!
    @IBOutlet weak var discountValueLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        barView.gap = 2
        barView.trackColor = .clear
        pendingValueLabel.textColor = UIColor(feeHex: "AA4600")
        isAccessibilityElement = true
    }

    func configure(_ fee: OneViewReportFeeBreakdown) {
        captionLabel.text = fee.caption
        totalLabel.text = fee.total.isEmpty ? "—" : fee.total
        badgePill.applyExamPill(.grade, text: fee.badge, fontSize: 13)
        badgePill.isHidden = fee.badge.isEmpty

        // Design rule: a part shows its % inside the bar when it is at least 14 %,
        // otherwise the % moves to its legend line ("Discount · 3.33%").
        func rounded(_ share: Double) -> String { "\(Int((share * 100).rounded()))%" }
        func exact(_ share: Double) -> String { "\(((share * 10000).rounded() / 100).oneViewReportText)%" }
        func barLabel(_ share: Double) -> String { share >= 0.14 ? rounded(share) : "" }
        func legendTitle(_ name: String, _ share: Double) -> String {
            share > 0 && share < 0.14 ? "\(name) · \(exact(share))" : name
        }
        barView.setSegments([
            .init(fraction: CGFloat(fee.paidShare), color: OneViewReportExamColor.brand, label: barLabel(fee.paidShare)),
            .init(fraction: CGFloat(fee.pendingShare), color: OneViewReportExamColor.classAverage, label: barLabel(fee.pendingShare)),
            .init(fraction: CGFloat(fee.discountShare), color: OneViewReportExamColor.classHighest, label: barLabel(fee.discountShare))
        ])
        // Nothing paid / pending / discounted (e.g. all ₹0.00): keep an empty grey track instead of a gap.
        let hasShares = fee.paidShare + fee.pendingShare + fee.discountShare > 0
        barView.trackColor = hasShares ? .clear : OneViewReportColor.track

        paidTitleLabel.attributedText = legend(OneViewReportExamColor.brand, legendTitle("Paid".translated(), fee.paidShare))
        pendingTitleLabel.attributedText = legend(OneViewReportExamColor.classAverage, legendTitle("Pending".translated(), fee.pendingShare))
        let discountTitle = legendTitle("Discount".translated(), fee.discountShare)
        discountTitleLabel.attributedText = legend(OneViewReportExamColor.classHighest, discountTitle)
        paidValueLabel.text = fee.paid.isEmpty ? "—" : fee.paid
        pendingValueLabel.text = fee.pending.isEmpty ? "—" : fee.pending
        discountValueLabel.text = fee.discount.isEmpty ? "—" : fee.discount

        accessibilityLabel = "\(fee.caption) \(totalLabel.text ?? "")\(fee.badge.isEmpty ? "" : ", \(fee.badge)"). \("Paid".translated()) \(paidValueLabel.text ?? ""), "
            + "\("Pending".translated()) \(pendingValueLabel.text ?? ""), \(discountTitle) \(discountValueLabel.text ?? "")"
    }

    /// Small coloured square before a legend title.
    private func legend(_ color: UIColor, _ title: String) -> NSAttributedString {
        let result = NSMutableAttributedString(attributedString: OneViewReportExamLegendText.make([
            OneViewReportExamLegend(color: color, title: "", shape: .square)
        ]))
        result.append(NSAttributedString(string: "  \(title)", attributes: [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: OneViewReportExamColor.secondary
        ]))
        return result
    }
}
