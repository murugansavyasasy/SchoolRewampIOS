//
//  OneViewReportInfoRowTVC.swift
//  School Chimes
//
//  Transport / Hostel card row: "label …… value" line, or label with chips on the right (months).
//  Part of a multi-row card (see OneViewReportExamCardRowTVC).
//  Layout: OneViewReportInfoRowTVC.xib
//

import UIKit

final class OneViewReportInfoRowTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportInfoRowTVC"

    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var keyLabel: UILabel!
    @IBOutlet weak var valueLabel: UILabel!
    @IBOutlet weak var chipsCollection: UICollectionView!
    @IBOutlet weak var chipsHeight: NSLayoutConstraint!

    override var lastPadding: CGFloat { 4 }

    private var chips: [String] = []

    override func awakeFromNib() {
        super.awakeFromNib()
        dividerView.backgroundColor = OneViewReportExamColor.divider
        chipsCollection.register(UINib(nibName: OneViewReportExamTrendChipCVC.id, bundle: nil),
                                 forCellWithReuseIdentifier: OneViewReportExamTrendChipCVC.id)
        chipsCollection.dataSource = self
        (chipsCollection.collectionViewLayout as? OneViewReportChipsLayout)?.alignsTrailing = true
        if let layout = chipsCollection.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        }
        isAccessibilityElement = true
    }

    /// Plain value, or `chips` shown on the right instead of the value.
    func configure(key: String, value: String, chips: [String] = []) {
        keyLabel.text = key
        self.chips = chips
        valueLabel.text = value.isEmpty ? "—" : value
        valueLabel.isHidden = !chips.isEmpty
        chipsCollection.isHidden = chips.isEmpty
        chipsCollection.reloadData()
        accessibilityLabel = "\(key), \(chips.isEmpty ? (valueLabel.text ?? "") : chips.joined(separator: ", "))"
    }

    /// Sizes the chips area to the rows the chips wrap into, so the cell grows with them.
    override func systemLayoutSizeFitting(_ targetSize: CGSize, withHorizontalFittingPriority horizontalFittingPriority: UILayoutPriority, verticalFittingPriority: UILayoutPriority) -> CGSize {
        contentView.frame.size.width = targetSize.width
        contentView.layoutIfNeeded()
        chipsCollection.collectionViewLayout.invalidateLayout()
        chipsCollection.layoutIfNeeded()
        chipsHeight.constant = chips.isEmpty ? 0 : max(chipsCollection.collectionViewLayout.collectionViewContentSize.height, 24)
        return super.systemLayoutSizeFitting(targetSize, withHorizontalFittingPriority: horizontalFittingPriority, verticalFittingPriority: verticalFittingPriority)
    }

    override func setCardPosition(isFirst: Bool, isLast: Bool) {
        super.setCardPosition(isFirst: isFirst, isLast: isLast)
        dividerView.isHidden = isFirst
    }
}

extension OneViewReportInfoRowTVC: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        chips.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: OneViewReportExamTrendChipCVC.id, for: indexPath) as! OneViewReportExamTrendChipCVC
        cell.configure(chips[indexPath.item], style: .rank)
        return cell
    }
}
