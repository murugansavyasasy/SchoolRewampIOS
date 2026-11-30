//
//  OneViewReportQuickActionTVC.swift
//  School Chimes
//
//  Card with the 8 module shortcuts (4 × 2 grid).
//  Layout: OneViewReportQuickActionTVC.xib, items: OneViewReportQuickActionCVC.xib
//

import UIKit

final class OneViewReportQuickActionTVC: UITableViewCell {
    static let id = "OneViewReportQuickActionTVC"

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var actionsCollection: UICollectionView!

    var onSelect: ((OneViewReportAction) -> Void)?

    private let columns: CGFloat = 4
    private let itemHeight: CGFloat = 84

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = OneViewReportColor.background
        cardView.applyOneViewReportCardStyle(radius: 20)

        actionsCollection.register(UINib(nibName: OneViewReportQuickActionCVC.id, bundle: nil), forCellWithReuseIdentifier: OneViewReportQuickActionCVC.id)
        actionsCollection.dataSource = self
        actionsCollection.delegate = self
    }
}

extension OneViewReportQuickActionTVC: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        OneViewReportAction.allCases.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: OneViewReportQuickActionCVC.id, for: indexPath) as! OneViewReportQuickActionCVC
        cell.configure(OneViewReportAction.allCases[indexPath.item])
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: floor(collectionView.bounds.width / columns), height: itemHeight)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        onSelect?(OneViewReportAction.allCases[indexPath.item])
    }
}
