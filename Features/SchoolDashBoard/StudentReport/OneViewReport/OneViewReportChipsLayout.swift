//
//  OneViewReportChipsLayout.swift
//  School Chimes
//
//  Flow layout that lines chips up from the leading edge (or the trailing edge) and wraps
//  them onto new rows. Custom class of the chips collection views' layout in the
//  Exam, Profile, Certificates and Transport cell XIBs.
//

import UIKit

final class OneViewReportChipsLayout: UICollectionViewFlowLayout {
    /// Lines the chips up from the trailing edge instead (e.g. months on the right of a row).
    var alignsTrailing = false { didSet { invalidateLayout() } }

    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        guard let attributes = super.layoutAttributesForElements(in: rect)?.map({ $0.copy() as! UICollectionViewLayoutAttributes }) else { return nil }
        let isRTL = collectionView?.effectiveUserInterfaceLayoutDirection == .rightToLeft
        let width = collectionView?.bounds.width ?? 0

        // Group the cells into the rows the flow layout made.
        var rows: [[UICollectionViewLayoutAttributes]] = []
        var rowY: CGFloat = 0
        for item in attributes where item.representedElementCategory == .cell {
            // The first chip always starts a row; later ones start a new row when their y changes.
            if rows.isEmpty || abs(item.frame.minY - rowY) > 1 {
                rows.append([item])
                rowY = item.frame.minY
            } else {
                rows[rows.count - 1].append(item)
            }
        }

        for row in rows {
            let used = row.reduce(0) { $0 + $1.frame.width } + minimumInteritemSpacing * CGFloat(max(row.count - 1, 0))
            // Distance from the leading edge where the row starts.
            var x = alignsTrailing ? max(width - sectionInset.right - used, sectionInset.left) : sectionInset.left
            for item in row {
                item.frame.origin.x = isRTL ? width - x - item.frame.width : x
                x += item.frame.width + minimumInteritemSpacing
            }
        }
        return attributes
    }
}
