//
//  OneViewReportFeeNoteTVC.swift
//  School Chimes
//
//  Fee card: "1 fee carried over from last year".
//  Layout: OneViewReportFeeNoteTVC.xib
//

import UIKit

final class OneViewReportFeeNoteTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportFeeNoteTVC"

    @IBOutlet weak var noteLabel: UILabel!

    func configure(_ note: String) {
        noteLabel.text = note
        noteLabel.textColor = UIColor(feeHex: "AA4600")
    }
}
