//
//  OneViewReportCertificateRowTVC.swift
//  School Chimes
//
//  Certificates: one certificate in a year card – name, issue date, View.
//  Layout: OneViewReportCertificateRowTVC.xib
//

import UIKit

final class OneViewReportCertificateRowTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportCertificateRowTVC"

    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var iconContainer: UIView!
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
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
        let blue = UIColor(feeHex: "305EB7")
        viewButton.setImage(UIImage(systemName: "eye", withConfiguration: UIImage.SymbolConfiguration(pointSize: 17, weight: .medium)), for: .normal)
        viewButton.tintColor = blue
        noFileLabel.text = "No file".translated()
    }

    func configure(_ item: OneViewReportCertificateItem) {
        nameLabel.text = item.name
        dateLabel.text = item.date.isEmpty ? "" : "\("Issued".translated()) \(item.date)"
        let hasFile = !item.url.isEmpty
        viewButton.isHidden = !hasFile
        noFileLabel.isHidden = hasFile
        viewButton.accessibilityLabel = "\("View".translated()) \(item.name) \("certificate issued".translated()) \(item.date)"
    }

    override func setCardPosition(isFirst: Bool, isLast: Bool) {
        super.setCardPosition(isFirst: isFirst, isLast: isLast)
        dividerView.isHidden = isFirst
        rowTop.constant = isFirst ? 4 : 0
    }

    @IBAction func viewAct(_ sender: UIButton) { onView?() }
}
