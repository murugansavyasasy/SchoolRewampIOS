//
//  OneViewReportBarView.swift
//  School Chimes
//
//  Horizontal bar split into coloured parts (fee paid / pending / discount,
//  attendance present / absent, well-being positive / negative).
//  Used as a custom class inside the One View Report cell XIBs.
//

import UIKit

final class OneViewReportBarView: UIView {

    struct Segment {
        let fraction: CGFloat
        let color: UIColor
        /// Text drawn inside the part when it is wide enough (e.g. "71%").
        var label: String = ""
    }

    /// Space between two parts.
    var gap: CGFloat = 3 { didSet { setNeedsLayout() } }
    /// Colour of the empty part when the fractions add up to less than 1.
    var trackColor: UIColor = .clear { didSet { backgroundColor = trackColor } }
    /// Fully rounded ends (attendance meters); otherwise corners are at most 4 pt.
    var isCapsule = false { didSet { setNeedsLayout() } }

    private var radius: CGFloat { isCapsule ? bounds.height / 2 : min(4, bounds.height / 2) }

    private var segments: [Segment] = []
    private var partViews: [(UIView, UILabel)] = []

    func setSegments(_ segments: [Segment]) {
        self.segments = segments.filter { $0.fraction > 0 }
        partViews.forEach { $0.0.removeFromSuperview() }
        partViews = self.segments.map { segment in
            let part = UIView()
            part.backgroundColor = segment.color
            part.layer.cornerRadius = 4
            part.clipsToBounds = true
            let label = UILabel()
            label.text = segment.label
            label.font = .systemFont(ofSize: 13, weight: .semibold)
            label.textColor = .white
            part.addSubview(label)
            addSubview(part)
            return (part, label)
        }
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = radius
        let total = max(segments.reduce(0) { $0 + $1.fraction }, 1)
        let gaps = gap * CGFloat(max(segments.count - 1, 0))
        let usable = max(bounds.width - gaps, 0)
        let isRTL = effectiveUserInterfaceLayoutDirection == .rightToLeft
        var x: CGFloat = 0
        for (segment, views) in zip(segments, partViews) {
            let width = usable * segment.fraction / total
            let originX = isRTL ? bounds.width - x - width : x
            views.0.frame = CGRect(x: originX, y: 0, width: width, height: bounds.height)
            views.0.layer.cornerRadius = radius
            views.1.frame = views.0.bounds.insetBy(dx: 8, dy: 0)
            // Hide the text when it would not fit inside the part.
            views.1.isHidden = views.1.intrinsicContentSize.width > views.1.frame.width
            x += width + gap
        }
    }
}
