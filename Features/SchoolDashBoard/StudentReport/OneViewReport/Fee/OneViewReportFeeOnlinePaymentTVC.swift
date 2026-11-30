//
//  OneViewReportFeeOnlinePaymentTVC.swift
//  School Chimes
//
//  Payments tab: one online (gateway) payment card.
//  Layout: OneViewReportFeeOnlinePaymentTVC.xib
//

import UIKit

final class OneViewReportFeeOnlinePaymentTVC: UITableViewCell {
    static let id = "OneViewReportFeeOnlinePaymentTVC"

    @IBOutlet weak var cardView: OneViewReportCardView!
    @IBOutlet weak var providerPill: StudentFeePillLabel!
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var receiptCaption: UILabel!
    @IBOutlet weak var receiptValue: UILabel!
    @IBOutlet weak var dateCaption: UILabel!
    @IBOutlet weak var dateValue: UILabel!
    @IBOutlet weak var orderCaption: UILabel!
    @IBOutlet weak var orderValue: UILabel!
    @IBOutlet weak var transactionCaption: UILabel!
    @IBOutlet weak var transactionValue: UILabel!
    @IBOutlet var dividers: [UIView]!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        dividers.forEach { $0.backgroundColor = OneViewReportExamColor.divider }
        receiptCaption.text = "Receipt no.".translated()
        dateCaption.text = "Paid on".translated()
        orderCaption.text = "Order ID".translated()
        transactionCaption.text = "Transaction ID".translated()
        receiptValue.font = .monospacedSystemFont(ofSize: 14, weight: .semibold)
        orderValue.font = .monospacedSystemFont(ofSize: 14, weight: .semibold)
        isAccessibilityElement = true
    }

    func configure(_ payment: OneViewReportFeeOnlineItem) {
        // Provider pill with a card icon.
        let colors = OneViewReportExamPillStyle.grade.colors
        let text = NSMutableAttributedString()
        if let image = UIImage(systemName: "creditcard", withConfiguration: UIImage.SymbolConfiguration(pointSize: 11, weight: .semibold))?
            .withTintColor(colors.text, renderingMode: .alwaysOriginal) {
            text.append(NSAttributedString(attachment: NSTextAttachment(image: image)))
            text.append(NSAttributedString(string: " "))
        }
        text.append(NSAttributedString(string: payment.provider, attributes: [
            .font: UIFont.systemFont(ofSize: 12, weight: .semibold), .foregroundColor: colors.text
        ]))
        providerPill.attributedText = text
        providerPill.backgroundColor = colors.background
        providerPill.inset = UIEdgeInsets(top: 4, left: 10, bottom: 4, right: 10)
        providerPill.layer.cornerRadius = 12
        providerPill.clipsToBounds = true

        amountLabel.text = payment.amount
        receiptValue.text = payment.receiptNo
        dateValue.text = payment.date.isEmpty ? "—" : payment.date
        orderValue.text = payment.orderId
        if payment.transactionId.isEmpty {
            transactionValue.text = "Not sent by gateway".translated()
            transactionValue.font = .systemFont(ofSize: 13)
            transactionValue.textColor = OneViewReportExamColor.muted
        } else {
            transactionValue.text = payment.transactionId
            transactionValue.font = .monospacedSystemFont(ofSize: 14, weight: .semibold)
            transactionValue.textColor = OneViewReportExamColor.ink
        }
        accessibilityLabel = "\(payment.provider), \(payment.amount). \(receiptCaption.text ?? "") \(payment.receiptNo), "
            + "\(dateCaption.text ?? "") \(dateValue.text ?? ""), \(orderCaption.text ?? "") \(payment.orderId), "
            + "\(transactionCaption.text ?? "") \(transactionValue.text ?? "")"
    }
}
