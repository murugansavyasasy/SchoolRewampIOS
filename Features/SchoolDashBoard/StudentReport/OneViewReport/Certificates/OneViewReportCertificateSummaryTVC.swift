//
//  OneViewReportCertificateSummaryTVC.swift
//  School Chimes
//
//  Certificates: icon, "3 certificates issued" and "Bonafide × 3" chips.
//  Layout: OneViewReportCertificateSummaryTVC.xib
//

import UIKit

final class OneViewReportCertificateSummaryTVC: UITableViewCell {
    static let id = "OneViewReportCertificateSummaryTVC"

    @IBOutlet weak var cardView: OneViewReportCardView!
    @IBOutlet weak var iconContainer: UIView!
    @IBOutlet weak var iconView: UIImageView!
    @IBOutlet weak var countLabel: UILabel!
    @IBOutlet weak var captionLabel: UILabel!
    @IBOutlet weak var chipsCollection: UICollectionView!
    @IBOutlet weak var chipsHeight: NSLayoutConstraint!

    private var types: [String] = []

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        iconContainer.backgroundColor = UIColor(feeHex: "E8F1FF")
        iconContainer.layer.cornerRadius = 16
        iconView.image = UIImage(systemName: "rosette", withConfiguration: UIImage.SymbolConfiguration(pointSize: 22, weight: .medium))
        iconView.tintColor = UIColor(feeHex: "305EB7")
        chipsCollection.register(UINib(nibName: OneViewReportExamTrendChipCVC.id, bundle: nil),
                                 forCellWithReuseIdentifier: OneViewReportExamTrendChipCVC.id)
        chipsCollection.dataSource = self
        if let layout = chipsCollection.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        }
        isAccessibilityElement = true
    }

    func configure(count: String, label: String, types: [String]) {
        countLabel.text = count
        captionLabel.text = label
        self.types = types
        chipsCollection.isHidden = types.isEmpty
        chipsCollection.reloadData()
        accessibilityLabel = "\(count) \(label). \(types.joined(separator: ", "))"
    }

    /// Sizes the chips area to the rows the chips wrap into, so the cell grows with them.
    override func systemLayoutSizeFitting(_ targetSize: CGSize, withHorizontalFittingPriority horizontalFittingPriority: UILayoutPriority, verticalFittingPriority: UILayoutPriority) -> CGSize {
        contentView.frame.size.width = targetSize.width
        contentView.layoutIfNeeded()
        chipsCollection.collectionViewLayout.invalidateLayout()
        chipsCollection.layoutIfNeeded()
        chipsHeight.constant = types.isEmpty ? 0 : max(chipsCollection.collectionViewLayout.collectionViewContentSize.height, 24)
        return super.systemLayoutSizeFitting(targetSize, withHorizontalFittingPriority: horizontalFittingPriority, verticalFittingPriority: verticalFittingPriority)
    }
}

extension OneViewReportCertificateSummaryTVC: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        types.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: OneViewReportExamTrendChipCVC.id, for: indexPath) as! OneViewReportExamTrendChipCVC
        cell.configure(types[indexPath.item], style: .rank)
        return cell
    }
}
