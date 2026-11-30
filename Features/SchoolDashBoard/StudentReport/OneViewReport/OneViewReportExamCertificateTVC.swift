//
//  OneViewReportExamCertificateTVC.swift
//  School Chimes
//
//  Two small cards side by side: "Latest exam" (total marks) and "Certificates" (issued count).
//  Layout: OneViewReportExamCertificateTVC.xib
//

import UIKit

enum OneViewReportSmallCard {
    case exam, certificates
}

final class OneViewReportExamCertificateTVC: UITableViewCell {
    static let id = "OneViewReportExamCertificateTVC"

    @IBOutlet weak var examCard: UIView!
    @IBOutlet weak var examTitleLabel: UILabel!
    @IBOutlet weak var examValueLabel: UILabel!
    @IBOutlet weak var examCaptionLabel: UILabel!
    @IBOutlet weak var certificateCard: UIView!
    @IBOutlet weak var certificateTitleLabel: UILabel!
    @IBOutlet weak var certificateValueLabel: UILabel!
    @IBOutlet weak var certificateCaptionLabel: UILabel!

    var onSelect: ((OneViewReportSmallCard) -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = OneViewReportColor.background
        examTitleLabel.text = "Latest exam".translated()
        certificateTitleLabel.text = "Certificates".translated()
        for card in [examCard, certificateCard] {
            card?.applyOneViewReportCardStyle()
            card?.isAccessibilityElement = true
            card?.accessibilityTraits = .button
        }
        examCard.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(examTapped)))
        certificateCard.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(certificateTapped)))
    }

    func configure(_ summary: OneViewReportExamCertificate) {
        if summary.examTotal.isEmpty {
            examValueLabel.text = "-"
            examCaptionLabel.text = "No exam yet".translated()
        } else {
            examValueLabel.text = summary.examTotal
            examCaptionLabel.text = [ "marks scored".translated(), summary.examName ]
                .filter { !$0.isEmpty }.joined(separator: " · ")
        }

        let count = summary.certificateCount.isEmpty ? "0" : summary.certificateCount
        certificateValueLabel.text = count
        certificateCaptionLabel.text = [ "issued".translated(), summary.certificateBreakdown ]
            .filter { !$0.isEmpty }.joined(separator: " · ")

        examCard.accessibilityLabel = "\(examTitleLabel.text ?? ""), \(examValueLabel.text ?? ""), \(examCaptionLabel.text ?? "")"
        certificateCard.accessibilityLabel = "\(certificateTitleLabel.text ?? ""), \(count), \(certificateCaptionLabel.text ?? "")"
    }

    @objc private func examTapped() { onSelect?(.exam) }
    @objc private func certificateTapped() { onSelect?(.certificates) }
}
