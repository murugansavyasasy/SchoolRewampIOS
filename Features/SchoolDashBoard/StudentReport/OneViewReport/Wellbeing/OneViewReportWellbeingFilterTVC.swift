//
//  OneViewReportWellbeingFilterTVC.swift
//  School Chimes
//
//  Well-being: All / Positive / Negative filter chips.
//  Layout: OneViewReportWellbeingFilterTVC.xib
//

import UIKit

final class OneViewReportWellbeingFilterTVC: UITableViewCell {
    static let id = "OneViewReportWellbeingFilterTVC"

    @IBOutlet weak var chipsCollection: UICollectionView!

    var onSelect: ((OneViewReportWellbeingFilter) -> Void)?

    private var counts: [Int] = []
    private var current: OneViewReportWellbeingFilter = .all

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        chipsCollection.register(UINib(nibName: OneViewReportWellbeingFilterChipCVC.id, bundle: nil),
                                 forCellWithReuseIdentifier: OneViewReportWellbeingFilterChipCVC.id)
        chipsCollection.dataSource = self
        chipsCollection.delegate = self
        chipsCollection.contentInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        if let layout = chipsCollection.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        }
    }

    /// `counts`: all, positive, negative.
    func configure(counts: [Int], selected: OneViewReportWellbeingFilter) {
        self.counts = counts
        current = selected
        chipsCollection.reloadData()
    }
}

extension OneViewReportWellbeingFilterTVC: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        OneViewReportWellbeingFilter.allCases.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: OneViewReportWellbeingFilterChipCVC.id, for: indexPath) as! OneViewReportWellbeingFilterChipCVC
        let filter = OneViewReportWellbeingFilter.allCases[indexPath.item]
        cell.configure(filter.title, count: indexPath.item < counts.count ? counts[indexPath.item] : 0, isSelected: filter == current)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let filter = OneViewReportWellbeingFilter.allCases[indexPath.item]
        guard filter != current else { return }
        current = filter
        collectionView.reloadData()
        onSelect?(filter)
    }
}
