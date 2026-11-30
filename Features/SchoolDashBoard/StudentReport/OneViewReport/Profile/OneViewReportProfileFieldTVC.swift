//
//  OneViewReportProfileFieldTVC.swift
//  School Chimes
//
//  Profile page: one "label …… value" row inside a card. Phone values get a call
//  button, ids use a fixed-width font and empty values show "—".
//  The last row of a card rounds its bottom corners and adds the gap to the next card.
//  Layout: OneViewReportProfileFieldTVC.xib
//

import UIKit

final class OneViewReportProfileFieldTVC: UITableViewCell {
    static let id = "OneViewReportProfileFieldTVC"

    @IBOutlet weak var cardView: OneViewReportCardView!
    @IBOutlet weak var separatorView: UIView!
    @IBOutlet weak var labelLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    @IBOutlet weak var callButton: UIButton!
    @IBOutlet weak var cardBottom: NSLayoutConstraint!
    @IBOutlet weak var rowBottom: NSLayoutConstraint!

    var onCall: ((String) -> Void)?
    private var phone = ""

    private let valueColor = UIColor(feeHex: "0F1E33")
    private let mutedColor = UIColor(feeHex: "5B677B")

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        separatorView.backgroundColor = UIColor(feeHex: "EEF1F5")
        labelLabel.textColor = mutedColor
        callButton.layer.cornerRadius = 20
        callButton.backgroundColor = UIColor(feeHex: "E8F1FF")
        callButton.tintColor = UIColor(feeHex: "305EB7")
    }

    func configure(_ field: OneViewReportProfileField, isLast: Bool) {
        labelLabel.text = field.label
        phone = field.kind == .phone ? field.value : ""

        if field.isFilled {
            valueLabel.text = field.value
            valueLabel.textColor = valueColor
            valueLabel.font = field.kind == .text
                ? .systemFont(ofSize: 14, weight: .semibold)
                : .monospacedSystemFont(ofSize: 14, weight: .semibold)
        } else {
            valueLabel.text = "—"
            valueLabel.textColor = mutedColor
            valueLabel.font = .systemFont(ofSize: 14)
        }
        callButton.isHidden = phone.isEmpty
        callButton.accessibilityLabel = field.callLabel.isEmpty ? "Call".translated() : field.callLabel

        cardView.setSegment(isFirst: false, isLast: isLast)
        rowBottom.constant = isLast ? 6 : 0
        cardBottom.constant = isLast ? 16 : 0

        isAccessibilityElement = phone.isEmpty
        accessibilityLabel = "\(field.label), \(field.isFilled ? field.value : "Not filled".translated())"
    }

    @IBAction func callAct(_ sender: UIButton) {
        guard !phone.isEmpty else { return }
        onCall?(phone)
    }
}
