//
//  OneViewReportFeeCardCVC.swift
//  School Chimes
//
//  One card of the Fee breakdown carousel: fee name, group and status pill; the pending box
//  (amount, split bar, Fee amount → Paid → Discount → Pending timeline); "Payment history"
//  row – always shown so every card has the same height. Its chevron opens the payments
//  (first three, then "Show all N payments") and "Carried over from last year".
//  Layout: OneViewReportFeeCardCVC.xib; rows: OneViewReportFeeHistoryRowView, OneViewReportFeeCarryRowView.
//

import UIKit

final class OneViewReportFeeCardCVC: UICollectionViewCell {
    static let id = "OneViewReportFeeCardCVC"

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var iconTile: UIView!
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var groupLabel: UILabel!
    @IBOutlet weak var statusPill: StudentFeePillLabel!

    @IBOutlet weak var boxView: UIView!
    @IBOutlet weak var boxStack: UIStackView!
    @IBOutlet weak var pendingCaption: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var barView: OneViewReportBarView!
    @IBOutlet weak var paidShareLabel: UILabel!
    @IBOutlet weak var pendingShareLabel: UILabel!
    @IBOutlet weak var lineView: UIView!
    @IBOutlet weak var feeDot: UIView!
    @IBOutlet weak var paidDot: UIView!
    @IBOutlet weak var discountDot: UIView!
    @IBOutlet weak var pendingDot: UIView!
    @IBOutlet weak var pendingRowView: UIView!
    @IBOutlet weak var feeRowLabel: UILabel!
    @IBOutlet weak var feeRowValue: UILabel!
    @IBOutlet weak var paidRowLabel: UILabel!
    @IBOutlet weak var paidRowValue: UILabel!
    @IBOutlet weak var discountRowLabel: UILabel!
    @IBOutlet weak var discountRowValue: UILabel!
    @IBOutlet weak var pendingRowLabel: UILabel!
    @IBOutlet weak var pendingRowValue: UILabel!

    @IBOutlet weak var historySection: UIStackView!
    @IBOutlet weak var historyTitle: UILabel!
    @IBOutlet weak var historyCount: UILabel!
    @IBOutlet weak var historyStack: UIStackView!
    @IBOutlet weak var historyToggleButton: UIButton!
    @IBOutlet weak var showAllButton: UIButton!
    @IBOutlet weak var carrySection: UIStackView!
    @IBOutlet weak var carryTitle: UILabel!
    @IBOutlet weak var carryCount: UILabel!
    @IBOutlet weak var carryStack: UIStackView!

    /// "Show all N payments" / "Show fewer payments" tapped.
    var onToggle: (() -> Void)?
    /// Payment history chevron tapped (open / close the history).
    var onHistoryToggle: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        cardView.applyOneViewReportCardStyle(radius: 24)
        iconTile.layer.cornerRadius = 14
        iconView.tintColor = UIColor(feeHex: "305EB7")
        iconView.image = UIImage(systemName: "doc.plaintext", withConfiguration: UIImage.SymbolConfiguration(pointSize: 20, weight: .medium))
        boxView.layer.cornerRadius = 18
        pendingRowView.backgroundColor = .white
        pendingRowView.layer.cornerRadius = 14

        pendingCaption.attributedText = NSAttributedString(string: "Pending".translated().uppercased(), attributes: [.kern: 1.2])
        barView.gap = 3
        barView.isCapsule = true
        // Caption → amount tight; bar and its share labels together; room before the timeline.
        boxStack.setCustomSpacing(6, after: pendingCaption)
        boxStack.setCustomSpacing(14, after: amountLabel)
        boxStack.setCustomSpacing(8, after: barView)
        if let shares = paidShareLabel.superview {
            boxStack.setCustomSpacing(12, after: shares)
        }

        feeRowLabel.text = "Fee amount".translated()
        paidRowLabel.text = "Paid".translated()
        discountRowLabel.text = "Discount".translated()
        pendingRowLabel.text = "Pending".translated()
        pendingRowLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        pendingRowLabel.textColor = OneViewReportExamColor.ink
        pendingRowValue.font = .systemFont(ofSize: 16, weight: .bold)
        styleDot(feeDot, color: OneViewReportExamColor.ink, isRing: true)
        styleDot(paidDot, color: OneViewReportColor.paid, isRing: false)
        styleDot(discountDot, color: OneViewReportColor.discount, isRing: false)
        styleDot(pendingDot, color: OneViewReportColor.pending, isRing: true)

        // More room under the divider at the top of each section.
        for section in [historySection, carrySection] {
            if let section = section, let divider = section.arrangedSubviews.first {
                section.setCustomSpacing(18, after: divider)
            }
        }
        historyTitle.text = "Payment history".translated()
        carryTitle.text = "Carried over from last year".translated()
        historyToggleButton.tintColor = UIColor(feeHex: "305EB7")
        historyToggleButton.backgroundColor = UIColor(feeHex: "E8F1FF")
        historyToggleButton.layer.cornerRadius = 16
        historyToggleButton.setPreferredSymbolConfiguration(UIImage.SymbolConfiguration(pointSize: 13, weight: .bold), forImageIn: .normal)
        showAllButton.setTitleColor(UIColor(feeHex: "305EB7"), for: .normal)
        showAllButton.contentHorizontalAlignment = .leading
        isAccessibilityElement = false
    }

    /// Ring (fee amount, pending) or filled dot with a white edge so it sits on the timeline.
    private func styleDot(_ dot: UIView, color: UIColor, isRing: Bool) {
        dot.layer.cornerRadius = 7
        dot.layer.borderWidth = isRing ? 2.5 : 3
        dot.layer.borderColor = isRing ? color.cgColor : UIColor(feeHex: "F4F6FA").cgColor
        dot.backgroundColor = isRing ? .white : color
    }

    func configure(_ card: OneViewReportFeeCard) {
        nameLabel.text = card.name
        groupLabel.text = card.group
        groupLabel.isHidden = card.group.isEmpty
        switch card.status {
        case .paid: statusPill.applyExamPill(.pass, text: "Paid".translated(), fontSize: 13)
        case .unpaid: statusPill.applyExamPill(.due, text: "Unpaid".translated(), fontSize: 13)
        case .notAssigned: statusPill.applyExamPill(.rank, text: "Not assigned".translated(), fontSize: 13)
        }

        // "₹4,500.00 of ₹15,000.00"
        let amount = NSMutableAttributedString(string: card.pending, attributes: [
            .font: UIFont.systemFont(ofSize: 26, weight: .bold), .foregroundColor: OneViewReportExamColor.ink])
        amount.append(NSAttributedString(string: "  \("of".translated()) \(card.amount)", attributes: [
            .font: UIFont.systemFont(ofSize: 15), .foregroundColor: OneViewReportColor.muted]))
        amountLabel.attributedText = amount

        // Bar: paid, discount, then what is still pending (pale).
        let total = card.paidValue + card.discountValue + card.pendingValue
        barView.trackColor = total > 0 ? .clear : OneViewReportColor.track
        barView.setSegments(total > 0 ? [
            .init(fraction: CGFloat(card.paidValue / total), color: OneViewReportColor.paid),
            .init(fraction: CGFloat(card.discountValue / total), color: OneViewReportColor.discount),
            .init(fraction: CGFloat(card.pendingValue / total), color: UIColor(feeHex: "FBD9C3"))
        ] : [])
        let settled = total > 0 ? Int(((card.paidValue + card.discountValue) / total * 100).rounded()) : 0
        paidShareLabel.text = "\("Paid & discount".translated()) · \(total > 0 ? "\(settled)%" : "—")"
        pendingShareLabel.text = "\("Pending".translated()) · \(total > 0 ? "\(100 - settled)%" : "—")"

        feeRowValue.text = card.amount
        paidRowValue.text = card.paid == "—" ? "—" : "– \(card.paid)"
        discountRowValue.text = card.discount == "—" ? "—" : "– \(card.discount)"
        pendingRowValue.text = card.pending

        // Payment history: the rows shown, then "Show all N payments" when some are hidden.
        historyStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for item in card.payments {
            let row = OneViewReportFeeHistoryRowView.make()
            row.configure(item)
            historyStack.addArrangedSubview(row)
        }
        // The "Payment history" row is on every card; closed it shows only the counts and the chevron.
        var counts: [String] = []
        switch card.paymentCount {
        case 0: counts.append("No payments yet".translated())
        case 1: counts.append("1 \("payment".translated())")
        default: counts.append("\(card.paymentCount) \("payments".translated())")
        }
        if !card.carried.isEmpty {
            counts.append("\(card.carried.count) \("carried over".translated())")
        }
        historySection.isHidden = false
        historyCount.text = counts.joined(separator: " · ")
        historyToggleButton.isHidden = card.paymentCount == 0 && card.carried.isEmpty
        historyStack.isHidden = !card.isHistoryOpen || card.paymentCount == 0
        historyToggleButton.setImage(UIImage(systemName: card.isHistoryOpen ? "chevron.up" : "chevron.down"), for: .normal)
        historyToggleButton.accessibilityLabel = (card.isHistoryOpen ? "Hide payment history" : "Show payment history").translated()
        let canExpand = card.paymentCount > OneViewReportFeeBuilder.paymentPreviewCount
        showAllButton.isHidden = !card.isHistoryOpen || !canExpand
        showAllButton.setTitle(card.isExpanded
                               ? "Show fewer payments".translated()
                               : "\("Show all".translated()) \(card.paymentCount) \("payments".translated())", for: .normal)

        carryStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for item in card.carried {
            let row = OneViewReportFeeCarryRowView.make()
            row.configure(item)
            carryStack.addArrangedSubview(row)
        }
        carrySection.isHidden = !card.isHistoryOpen || card.carried.isEmpty
        carryCount.text = card.carried.count == 1 ? "1 \("fee".translated())" : "\(card.carried.count) \("fees".translated())"

        boxView.isAccessibilityElement = true
        boxView.accessibilityLabel = "\(card.name), \(card.group), \(statusPill.attributedText?.string ?? ""). "
            + "\("Pending".translated()) \(card.pending) \("of".translated()) \(card.amount). "
            + "\("Paid".translated()) \(card.paid), \("Discount".translated()) \(card.discount)"
    }

    @IBAction func showAllAct(_ sender: UIButton) {
        onToggle?()
    }

    @IBAction func historyToggleAct(_ sender: UIButton) {
        onHistoryToggle?()
    }
}
