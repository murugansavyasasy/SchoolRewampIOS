//
//  OneViewReportExamChipsTVC.swift
//  School Chimes
//
//  Exam subjects: improving (green ↑) and declining (red ↓) subject chips,
//  or "No subject is declining." when none is going down.
//  Layout: OneViewReportExamChipsTVC.xib; chip cell: OneViewReportExamTrendChipCVC.swift / .xib
//

import UIKit

final class OneViewReportExamChipsTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportExamChipsTVC"

    @IBOutlet weak var chipsCollection: UICollectionView!
    @IBOutlet weak var chipsHeight: NSLayoutConstraint!
    @IBOutlet weak var noteLabel: UILabel!

    private var chips: [(name: String, style: OneViewReportExamPillStyle)] = []

    override func awakeFromNib() {
        super.awakeFromNib()
        chipsCollection.register(UINib(nibName: OneViewReportExamTrendChipCVC.id, bundle: nil),
                                 forCellWithReuseIdentifier: OneViewReportExamTrendChipCVC.id)
        chipsCollection.dataSource = self
        if let layout = chipsCollection.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        }
    }

    func configure(improving: [String], declining: [String]) {
        chips = improving.map { ($0, .up) } + declining.map { ($0, .down) }
        chipsCollection.isHidden = chips.isEmpty
        chipsCollection.reloadData()
        if improving.isEmpty && declining.isEmpty {
            noteLabel.text = "No subject is improving or declining yet.".translated()
        } else {
            noteLabel.text = declining.isEmpty ? "No subject is declining.".translated() : nil
        }
        noteLabel.isHidden = noteLabel.text == nil
    }

    /// Sizes the chips area to the rows the chips wrap into, so the cell grows with them.
    override func systemLayoutSizeFitting(_ targetSize: CGSize, withHorizontalFittingPriority horizontalFittingPriority: UILayoutPriority, verticalFittingPriority: UILayoutPriority) -> CGSize {
        contentView.frame.size.width = targetSize.width
        contentView.layoutIfNeeded()
        chipsCollection.collectionViewLayout.invalidateLayout()
        chipsCollection.layoutIfNeeded()
        chipsHeight.constant = chips.isEmpty ? 0 : max(chipsCollection.collectionViewLayout.collectionViewContentSize.height, 26)
        return super.systemLayoutSizeFitting(targetSize, withHorizontalFittingPriority: horizontalFittingPriority, verticalFittingPriority: verticalFittingPriority)
    }
}

extension OneViewReportExamChipsTVC: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        chips.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: OneViewReportExamTrendChipCVC.id, for: indexPath) as! OneViewReportExamTrendChipCVC
        let chip = chips[indexPath.item]
        cell.configure(chip.name, style: chip.style)
        return cell
    }
}
