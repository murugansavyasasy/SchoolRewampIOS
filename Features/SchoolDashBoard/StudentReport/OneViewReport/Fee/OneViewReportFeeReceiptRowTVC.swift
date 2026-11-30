//
//  OneViewReportFeeReceiptRowTVC.swift
//  School Chimes
//
//  Payments tab: one receipt row (eye button opens the receipt in ImageShowVc).
//  Layout: OneViewReportFeeReceiptRowTVC.xib
//

import UIKit

final class OneViewReportFeeReceiptRowTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportFeeReceiptRowTVC"

    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var iconContainer: UIView!
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var numberLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var viewButton: UIButton!
    @IBOutlet weak var noFileLabel: UILabel!
    @IBOutlet weak var rowTop: NSLayoutConstraint!

    var onView: (() -> Void)?

    override var lastPadding: CGFloat { 4 }

    override func awakeFromNib() {
        super.awakeFromNib()
        dividerView.backgroundColor = OneViewReportExamColor.divider
        iconContainer.backgroundColor = OneViewReportExamColor.divider
        iconContainer.layer.cornerRadius = 10
        iconView.image = UIImage(systemName: "doc.text")
        iconView.tintColor = OneViewReportExamColor.secondary
        numberLabel.font = .monospacedSystemFont(ofSize: 12, weight: .semibold)
        viewButton.setImage(UIImage(systemName: "eye",
                                    withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .medium)), for: .normal)
        viewButton.tintColor = UIColor(feeHex: "305EB7")
        noFileLabel.text = "No PDF".translated()
    }

    func configure(_ receipt: OneViewReportFeeReceiptItem) {
        numberLabel.text = receipt.number
        dateLabel.text = receipt.date
        amountLabel.text = receipt.amount
        viewButton.isHidden = receipt.fileURL == nil
        noFileLabel.isHidden = receipt.fileURL != nil
        viewButton.accessibilityLabel = "\("View receipt".translated()) \(receipt.number)"
    }

    override func setCardPosition(isFirst: Bool, isLast: Bool) {
        super.setCardPosition(isFirst: isFirst, isLast: isLast)
        dividerView.isHidden = isFirst
        rowTop.constant = isFirst ? 4 : 0
    }

    @IBAction func viewAct(_ sender: UIButton) { onView?() }
}
