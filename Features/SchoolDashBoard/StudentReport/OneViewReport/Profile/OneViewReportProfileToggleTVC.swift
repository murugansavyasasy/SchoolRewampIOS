//
//  OneViewReportProfileToggleTVC.swift
//  School Chimes
//
//  Profile page: "Show empty fields" switch with the "x of y fields filled" count.
//  Layout: OneViewReportProfileToggleTVC.xib
//

import UIKit

final class OneViewReportProfileToggleTVC: UITableViewCell {
    static let id = "OneViewReportProfileToggleTVC"

    @IBOutlet weak var cardView: OneViewReportCardView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var countLabel: UILabel!
    @IBOutlet weak var emptySwitch: UISwitch!

    var onToggle: ((Bool) -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        titleLabel.text = "Show empty fields".translated()
        emptySwitch.onTintColor = OneViewReportColor.brand
        emptySwitch.accessibilityLabel = titleLabel.text
    }

    func configure(filled: Int, total: Int, isOn: Bool) {
        countLabel.text = "\(filled) \("of".translated()) \(total) \("fields filled".translated())"
        emptySwitch.setOn(isOn, animated: false)
    }

    @IBAction func switchChanged(_ sender: UISwitch) {
        onToggle?(sender.isOn)
    }
}
