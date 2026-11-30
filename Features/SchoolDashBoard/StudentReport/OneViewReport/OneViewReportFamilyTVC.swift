//
//  OneViewReportFamilyTVC.swift
//  School Chimes
//
//  "Family" card: father, mother, guardian (with call buttons) and siblings
//  studying in the same school. Rows without data are hidden.
//  Layout: OneViewReportFamilyTVC.xib
//

import UIKit

final class OneViewReportFamilyTVC: UITableViewCell {
    static let id = "OneViewReportFamilyTVC"

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var profileButton: UIButton!

    @IBOutlet weak var fatherRow: UIView!
    @IBOutlet weak var fatherSeparator: UIView!
    @IBOutlet weak var fatherCaptionLabel: UILabel!
    @IBOutlet weak var fatherValueLabel: UILabel!
    @IBOutlet weak var fatherCallButton: UIButton!

    @IBOutlet weak var motherRow: UIView!
    @IBOutlet weak var motherSeparator: UIView!
    @IBOutlet weak var motherCaptionLabel: UILabel!
    @IBOutlet weak var motherValueLabel: UILabel!
    @IBOutlet weak var motherCallButton: UIButton!

    @IBOutlet weak var guardianRow: UIView!
    @IBOutlet weak var guardianSeparator: UIView!
    @IBOutlet weak var guardianCaptionLabel: UILabel!
    @IBOutlet weak var guardianValueLabel: UILabel!
    @IBOutlet weak var guardianCallButton: UIButton!

    @IBOutlet weak var siblingRow: UIView!
    @IBOutlet weak var siblingSeparator: UIView!
    @IBOutlet weak var siblingCaptionLabel: UILabel!
    @IBOutlet weak var siblingValueLabel: UILabel!

    var onProfile: (() -> Void)?
    var onCall: ((String) -> Void)?

    private var phones: [UIButton: String] = [:]

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = OneViewReportColor.background
        cardView.applyOneViewReportCardStyle()
        titleLabel.text = "Family".translated()
        profileButton.applyOneViewReportLinkStyle("Profile".translated())
        siblingCaptionLabel.text = "Sibling in this school".translated()
        for button in [fatherCallButton, motherCallButton, guardianCallButton] {
            button?.layer.cornerRadius = 22
            button?.backgroundColor = OneViewReportColor.iconBackground
            button?.tintColor = OneViewReportColor.brand
        }
    }

    func configure(_ profile: OneViewReportProfile) {
        phones = [:]
        bind(profile.father, row: fatherRow, caption: fatherCaptionLabel, value: fatherValueLabel, call: fatherCallButton)
        bind(profile.mother, row: motherRow, caption: motherCaptionLabel, value: motherValueLabel, call: motherCallButton)
        bind(profile.guardian, row: guardianRow, caption: guardianCaptionLabel, value: guardianValueLabel, call: guardianCallButton)

        siblingRow.isHidden = profile.siblings.isEmpty
        siblingValueLabel.text = profile.siblings.joined(separator: "\n")
        siblingCaptionLabel.text = (profile.siblings.count > 1 ? "Siblings in this school" : "Sibling in this school").translated()

        // A separator only between rows: hide the one on the first visible row.
        let rows: [(UIView, UIView)] = [(fatherRow, fatherSeparator), (motherRow, motherSeparator),
                                        (guardianRow, guardianSeparator), (siblingRow, siblingSeparator)]
        var isFirst = true
        for (row, separator) in rows where !row.isHidden {
            separator.isHidden = isFirst
            isFirst = false
        }
    }

    private func bind(_ contact: OneViewReportContact?, row: UIView, caption: UILabel, value: UILabel, call: UIButton) {
        row.isHidden = contact == nil
        guard let contact = contact else { return }
        caption.text = contact.relation
        value.text = contact.value
        // Phone numbers in a fixed-width font, as in the design.
        value.font = contact.value == contact.phone
            ? .monospacedSystemFont(ofSize: 17, weight: .semibold)
            : .systemFont(ofSize: 17, weight: .semibold)
        call.isHidden = contact.phone.isEmpty
        call.accessibilityLabel = "\("Call".translated()) \(contact.relation)"
        phones[call] = contact.phone
    }

    @IBAction func callAct(_ sender: UIButton) {
        guard let phone = phones[sender], !phone.isEmpty else { return }
        onCall?(phone)
    }

    @IBAction func profileAct(_ sender: UIButton) {
        onProfile?()
    }
}
