//
//  OneViewReportProfileHiddenTVC.swift
//  School Chimes
//
//  Profile page: dashed "Not filled in yet" card listing the sections that have
//  no details (shown while "Show empty fields" is off).
//  Layout: OneViewReportProfileHiddenTVC.xib, chips: OneViewReportCountChipCVC.xib
//

import UIKit

final class OneViewReportProfileHiddenTVC: UITableViewCell {
    static let id = "OneViewReportProfileHiddenTVC"

    @IBOutlet weak var cardView: OneViewReportCardView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var chipsCollection: UICollectionView!
    @IBOutlet weak var chipsHeight: NSLayoutConstraint!

    private var groups: [OneViewReportProfileHiddenGroup] = []

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        cardView.isDashed = true
        cardView.borderColor = UIColor(feeHex: "C9D1DC")
        titleLabel.text = "Not filled in yet".translated()
        titleLabel.accessibilityTraits = .header
        messageLabel.text = "These sections have no details. Turn on “Show empty fields” to see each field.".translated()

        chipsCollection.register(UINib(nibName: OneViewReportCountChipCVC.id, bundle: nil), forCellWithReuseIdentifier: OneViewReportCountChipCVC.id)
        chipsCollection.dataSource = self
        if let layout = chipsCollection.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        }
    }

    func configure(_ groups: [OneViewReportProfileHiddenGroup]) {
        self.groups = groups
        chipsCollection.reloadData()
    }

    /// Sizes the chips area to the rows the chips wrap into, so the cell grows with them.
    override func systemLayoutSizeFitting(_ targetSize: CGSize, withHorizontalFittingPriority horizontalFittingPriority: UILayoutPriority, verticalFittingPriority: UILayoutPriority) -> CGSize {
        contentView.frame.size.width = targetSize.width
        contentView.layoutIfNeeded()
        chipsCollection.collectionViewLayout.invalidateLayout()
        chipsCollection.layoutIfNeeded()
        chipsHeight.constant = max(chipsCollection.collectionViewLayout.collectionViewContentSize.height, 32)
        return super.systemLayoutSizeFitting(targetSize, withHorizontalFittingPriority: horizontalFittingPriority, verticalFittingPriority: verticalFittingPriority)
    }
}

extension OneViewReportProfileHiddenTVC: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        groups.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: OneViewReportCountChipCVC.id, for: indexPath) as! OneViewReportCountChipCVC
        cell.configure(groups[indexPath.item])
        return cell
    }
}
