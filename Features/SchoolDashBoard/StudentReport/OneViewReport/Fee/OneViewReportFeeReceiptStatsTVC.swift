//
//  OneViewReportFeeReceiptStatsTVC.swift
//  School Chimes
//
//  Payments tab: receipts count / amount received tiles.
//  Layout: OneViewReportFeeReceiptStatsTVC.xib
//

import UIKit

final class OneViewReportFeeReceiptStatsTVC: UITableViewCell {
    static let id = "OneViewReportFeeReceiptStatsTVC"

    @IBOutlet weak var countTile: OneViewReportCardView!
    @IBOutlet weak var countCaption: UILabel!
    @IBOutlet weak var countValue: UILabel!
    @IBOutlet weak var totalTile: OneViewReportCardView!
    @IBOutlet weak var totalCaption: UILabel!
    @IBOutlet weak var totalValue: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        for tile in [countTile, totalTile] {
            tile?.radius = 18
            tile?.isAccessibilityElement = true
        }
        countCaption.text = "Receipts".translated()
        totalCaption.text = "Received".translated()
    }

    func configure(count: String, total: String) {
        countValue.text = count
        totalValue.text = total
        countTile.accessibilityLabel = "\(countCaption.text ?? ""), \(count)"
        totalTile.accessibilityLabel = "\(totalCaption.text ?? ""), \(total)"
    }
}
