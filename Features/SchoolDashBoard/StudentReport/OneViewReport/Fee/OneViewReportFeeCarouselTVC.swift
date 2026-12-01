//
//  OneViewReportFeeCarouselTVC.swift
//  School Chimes
//
//  Fee details tab: "Fee breakdown" title with "1 of 3", a horizontally paging row of fee cards
//  (OneViewReportFeeCardCVC, the next card peeks in from the right) and the page dots.
//  The row is as tall as the tallest card so it does not jump while swiping; each card hugs its own content.
//  Layout: OneViewReportFeeCarouselTVC.xib
//

import UIKit

final class OneViewReportFeeCarouselTVC: UITableViewCell {
    static let id = "OneViewReportFeeCarouselTVC"

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var pageLabel: UILabel!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var collectionHeight: NSLayoutConstraint!
    @IBOutlet weak var dotsView: OneViewReportFeePageDotsView!
    @IBOutlet weak var dotsHeight: NSLayoutConstraint!
    @IBOutlet weak var dotsTop: NSLayoutConstraint!

    /// Card at `index` (API position) asked to show all / fewer payments.
    var onToggle: ((Int) -> Void)?
    /// Card at `index` (API position) opened / closed its payment history.
    var onHistoryToggle: ((Int) -> Void)?
    /// The visible card changed, reported once the swipe has settled (so the page survives a reload).
    var onPageChange: ((Int) -> Void)?
    /// Page last reported through `onPageChange`.
    private var reportedPage = 0

    private var cards: [OneViewReportFeeCard] = []
    private var itemWidth: CGFloat = 300
    private var page = 0

    private let inset: CGFloat = 16
    private let spacing: CGFloat = 12
    /// How much of the next card shows on the right.
    private let peek: CGFloat = 44

    /// Off-screen card used to measure the tallest card.
    private static let sizingCard: OneViewReportFeeCardCVC = {
        UINib(nibName: OneViewReportFeeCardCVC.id, bundle: nil).instantiate(withOwner: nil, options: nil).first as! OneViewReportFeeCardCVC
    }()

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        titleLabel.text = "Fee breakdown".translated()
        collectionView.register(UINib(nibName: OneViewReportFeeCardCVC.id, bundle: nil),
                                forCellWithReuseIdentifier: OneViewReportFeeCardCVC.id)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.decelerationRate = .fast
        collectionView.clipsToBounds = false
        // Tapping / dragging the dots scrolls to that card.
        dotsView.onSelect = { [weak self] page in self?.scroll(to: page) }
    }

    private func scroll(to newPage: Int) {
        updatePage(newPage)
        collectionView.setContentOffset(CGPoint(x: offset(for: newPage), y: 0), animated: true)
    }

    /// - Parameter width: table width (cards are sized from it before the cell is laid out).
    func configure(cards: [OneViewReportFeeCard], page: Int, width: CGFloat) {
        self.cards = cards
        self.page = min(max(page, 0), max(cards.count - 1, 0))
        itemWidth = cards.count > 1 ? width - inset - spacing - peek : width - inset * 2

        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.minimumLineSpacing = spacing
            layout.sectionInset = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: inset)
            layout.invalidateLayout()
        }
        collectionHeight.constant = tallestCardHeight()
        dotsView.numberOfPages = cards.count > 1 ? cards.count : 0
        dotsView.isHidden = cards.count < 2
        // 24 pt tall so the dots are easy to tap; the dots themselves stay 6 pt.
        dotsHeight.constant = cards.count < 2 ? 0 : 24
        dotsTop.constant = cards.count < 2 ? 0 : 5
        collectionView.reloadData()
        collectionView.layoutIfNeeded()
        collectionView.setContentOffset(CGPoint(x: offset(for: self.page), y: 0), animated: false)
        updatePage(self.page)
        reportedPage = self.page
    }

    private func tallestCardHeight() -> CGFloat {
        let sizing = Self.sizingCard
        // Lay the off-screen card out at the real card width first (its XIB is 320 pt wide).
        sizing.frame = CGRect(x: 0, y: 0, width: itemWidth, height: 1000)
        sizing.contentView.frame = sizing.bounds
        return cards.map { card -> CGFloat in
            sizing.configure(card)
            sizing.layoutIfNeeded()
            // Measure the card itself (it hugs its content) at the item width.
            return sizing.cardView.systemLayoutSizeFitting(
                CGSize(width: itemWidth, height: UIView.layoutFittingCompressedSize.height),
                withHorizontalFittingPriority: .required,
                verticalFittingPriority: .fittingSizeLevel).height
        }.max().map { ceil($0) } ?? 0
    }

    private var pageWidth: CGFloat { itemWidth + spacing }

    private var maxOffset: CGFloat {
        max(collectionView.contentSize.width - collectionView.bounds.width, 0)
    }

    private func offset(for page: Int) -> CGFloat {
        min(CGFloat(page) * pageWidth, maxOffset)
    }

    private func updatePage(_ newPage: Int) {
        page = newPage
        pageLabel.text = cards.count > 1 ? "\(newPage + 1) \("of".translated()) \(cards.count)" : ""
        dotsView.currentPage = newPage
    }
}

extension OneViewReportFeeCarouselTVC: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { cards.count }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: OneViewReportFeeCardCVC.id, for: indexPath) as! OneViewReportFeeCardCVC
        let card = cards[indexPath.item]
        cell.configure(card)
        cell.onToggle = { [weak self] in self?.onToggle?(card.index) }
        cell.onHistoryToggle = { [weak self] in self?.onHistoryToggle?(card.index) }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: itemWidth, height: collectionHeight.constant)
    }

    // Snap to one card per swipe.
    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint,
                                   targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        guard !cards.isEmpty, pageWidth > 0 else { return }
        var target = page
        if velocity.x > 0.2 {
            target = page + 1
        } else if velocity.x < -0.2 {
            target = page - 1
        } else {
            target = Int((scrollView.contentOffset.x / pageWidth).rounded())
        }
        target = min(max(target, 0), cards.count - 1)
        targetContentOffset.pointee = CGPoint(x: offset(for: target), y: 0)
        updatePage(target)
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate { reportPage() }
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        // The last card may stop short of a full page (it is pinned to the right edge).
        let current = scrollView.contentOffset.x >= maxOffset - 1
            ? cards.count - 1
            : Int((scrollView.contentOffset.x / max(pageWidth, 1)).rounded())
        let clamped = min(max(current, 0), max(cards.count - 1, 0))
        if clamped != page { updatePage(clamped) }
        reportPage()
    }

    // Scrolling started from the dots has finished.
    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        reportPage()
    }

    /// Tells the screen about a new card once scrolling has stopped.
    private func reportPage() {
        guard page != reportedPage else { return }
        reportedPage = page
        onPageChange?(page)
    }
}
