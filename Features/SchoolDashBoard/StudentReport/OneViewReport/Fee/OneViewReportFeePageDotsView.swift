//
//  OneViewReportFeePageDotsView.swift
//  School Chimes
//
//  Page indicator under the Fee breakdown carousel: a long blue pill for the current card
//  and small grey dots for the others, centred. Tap a dot to jump to that card, or drag along
//  the dots to move through the cards (like UIPageControl).
//  Used as a custom class in OneViewReportFeeCarouselTVC.xib.
//

import UIKit

final class OneViewReportFeePageDotsView: UIView {

    var numberOfPages = 0 {
        didSet { rebuild() }
    }
    var currentPage = 0 {
        didSet { if currentPage != oldValue { setNeedsLayout() } }
    }
    /// The user tapped or dragged to another page.
    var onSelect: ((Int) -> Void)?

    private let activeWidth: CGFloat = 24
    private let dotSize: CGFloat = 6
    private let spacing: CGFloat = 6
    private var dots: [UIView] = []

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .clear
        isUserInteractionEnabled = true
        isAccessibilityElement = true
        accessibilityTraits = .adjustable
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTouch(_:))))
        addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(handleTouch(_:))))
    }

    /// Page under the finger: the nearest dot along the row.
    private func page(at x: CGFloat) -> Int {
        guard !dots.isEmpty else { return 0 }
        let nearest = dots.enumerated().min { abs($0.element.center.x - x) < abs($1.element.center.x - x) }
        return nearest?.offset ?? 0
    }

    @objc private func handleTouch(_ gesture: UIGestureRecognizer) {
        guard numberOfPages > 1, gesture.state != .cancelled, gesture.state != .failed else { return }
        let target = page(at: gesture.location(in: self).x)
        guard target != currentPage else { return }
        currentPage = target
        onSelect?(target)
    }

    // VoiceOver: swipe up / down to change the card.
    override func accessibilityIncrement() {
        guard currentPage < numberOfPages - 1 else { return }
        currentPage += 1
        onSelect?(currentPage)
    }

    override func accessibilityDecrement() {
        guard currentPage > 0 else { return }
        currentPage -= 1
        onSelect?(currentPage)
    }

    override var accessibilityValue: String? {
        get { "\(currentPage + 1) \("of".translated()) \(numberOfPages)" }
        set {}
    }

    private func rebuild() {
        dots.forEach { $0.removeFromSuperview() }
        dots = (0..<numberOfPages).map { _ in
            let dot = UIView()
            dot.layer.cornerRadius = dotSize / 2
            addSubview(dot)
            return dot
        }
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let total = activeWidth + CGFloat(max(numberOfPages - 1, 0)) * (dotSize + spacing)
        var x = (bounds.width - total) / 2
        let isRTL = effectiveUserInterfaceLayoutDirection == .rightToLeft
        for (index, dot) in dots.enumerated() {
            let isActive = index == currentPage
            let width = isActive ? activeWidth : dotSize
            let originX = isRTL ? bounds.width - x - width : x
            let apply = {
                dot.frame = CGRect(x: originX, y: (self.bounds.height - self.dotSize) / 2, width: width, height: self.dotSize)
                dot.backgroundColor = isActive ? OneViewReportColor.paid : OneViewReportColor.track
            }
            // Slide between pages; place the dots without animation the first time.
            if dot.frame == .zero { apply() } else { UIView.animate(withDuration: 0.2, animations: apply) }
            x += width + spacing
        }
    }
}
