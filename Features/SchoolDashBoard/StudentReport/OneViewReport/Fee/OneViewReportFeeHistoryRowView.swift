//
//  OneViewReportFeeHistoryRowView.swift
//  School Chimes
//
//  Fee breakdown card → "Payment history": date tile (15 / JUN), "₹10,000.00 paid", year,
//  and "Given … · Discount … · Balance …". Added to the card's history stack by OneViewReportFeeCardCVC.
//  Layout: OneViewReportFeeHistoryRowView.xib
//

import UIKit

final class OneViewReportFeeHistoryRowView: UIView {

    @IBOutlet weak var dateTile: UIView!
    @IBOutlet weak var dayLabel: UILabel!
    @IBOutlet weak var monthLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var yearLabel: UILabel!
    @IBOutlet weak var metaLabel: UILabel!

    static func make() -> OneViewReportFeeHistoryRowView {
        // The XIB's only top-level object is this view.
        UINib(nibName: "OneViewReportFeeHistoryRowView", bundle: nil)
            .instantiate(withOwner: nil, options: nil).first as! OneViewReportFeeHistoryRowView
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .clear
        dateTile.layer.cornerRadius = 14
        isAccessibilityElement = true
    }

    func configure(_ item: OneViewReportFeeHistoryItem) {
        dayLabel.text = item.day
        monthLabel.text = item.month
        monthLabel.isHidden = item.month.isEmpty
        titleLabel.text = item.title
        yearLabel.text = item.year
        metaLabel.text = item.meta
        accessibilityLabel = "\(item.title), \(item.day) \(item.month) \(item.year). \(item.meta)"
    }
}
