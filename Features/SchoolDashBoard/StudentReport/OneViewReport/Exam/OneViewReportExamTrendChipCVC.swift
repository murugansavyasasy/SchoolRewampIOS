//
//  OneViewReportExamTrendChipCVC.swift
//  School Chimes
//
//  One improving / declining subject chip of OneViewReportExamChipsTVC.
//  Layout: OneViewReportExamTrendChipCVC.xib
//

import UIKit

/// One improving / declining subject chip.
final class OneViewReportExamTrendChipCVC: UICollectionViewCell {
    static let id = "OneViewReportExamTrendChipCVC"

    @IBOutlet weak var pillLabel: StudentFeePillLabel!

    func configure(_ name: String, style: OneViewReportExamPillStyle) {
        pillLabel.applyExamPill(style, text: name)
        switch style {
        case .up: accessibilityLabel = "\(name), \("improving".translated())"
        case .down: accessibilityLabel = "\(name), \("declining".translated())"
        default: accessibilityLabel = name
        }
        isAccessibilityElement = true
    }
}
