//
//  OneViewReportCardView.swift
//  School Chimes
//
//  White card with a 1 pt border that can be split across table rows:
//  the first row rounds the top corners, the last row the bottom ones, rows in between
//  draw only the side borders. Used as a custom class in the Profile page cell XIBs.
//

import UIKit

final class OneViewReportCardView: UIView {

    var roundsTop = true { didSet { setNeedsLayout() } }
    var roundsBottom = true { didSet { setNeedsLayout() } }
    var radius: CGFloat = 20 { didSet { setNeedsLayout() } }
    /// Dashed outline (used by the "Not filled in yet" card).
    var isDashed = false { didSet { setNeedsLayout() } }
    var borderColor = UIColor(feeHex: "E3E7ED") { didSet { setNeedsLayout() } }

    private let borderLayer = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .white
        borderLayer.fillColor = UIColor.clear.cgColor
        borderLayer.lineWidth = 1
        layer.addSublayer(borderLayer)
    }

    /// Sets which corners are rounded for a card made of several rows.
    func setSegment(isFirst: Bool, isLast: Bool) {
        roundsTop = isFirst
        roundsBottom = isLast
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        var corners: CACornerMask = []
        if roundsTop { corners.formUnion([.layerMinXMinYCorner, .layerMaxXMinYCorner]) }
        if roundsBottom { corners.formUnion([.layerMinXMaxYCorner, .layerMaxXMaxYCorner]) }
        layer.cornerRadius = radius
        layer.maskedCorners = corners

        borderLayer.frame = bounds
        borderLayer.strokeColor = borderColor.cgColor
        borderLayer.lineDashPattern = isDashed ? [5, 4] : nil
        borderLayer.path = borderPath().cgPath
    }

    /// Outline following the rounded corners; open at the edges shared with the neighbouring rows.
    private func borderPath() -> UIBezierPath {
        let inset: CGFloat = 0.5
        let left = inset, right = bounds.width - inset
        let top = roundsTop ? inset : 0
        let bottom = roundsBottom ? bounds.height - inset : bounds.height
        let r = max(min(radius - inset, (right - left) / 2), 0)

        let path = UIBezierPath()
        path.move(to: CGPoint(x: left, y: roundsBottom ? bottom - r : bottom))
        path.addLine(to: CGPoint(x: left, y: roundsTop ? top + r : top))
        if roundsTop {
            path.addArc(withCenter: CGPoint(x: left + r, y: top + r), radius: r, startAngle: .pi, endAngle: .pi * 1.5, clockwise: true)
            path.addLine(to: CGPoint(x: right - r, y: top))
            path.addArc(withCenter: CGPoint(x: right - r, y: top + r), radius: r, startAngle: .pi * 1.5, endAngle: 0, clockwise: true)
        } else {
            path.move(to: CGPoint(x: right, y: top))
        }
        path.addLine(to: CGPoint(x: right, y: roundsBottom ? bottom - r : bottom))
        if roundsBottom {
            path.addArc(withCenter: CGPoint(x: right - r, y: bottom - r), radius: r, startAngle: 0, endAngle: .pi / 2, clockwise: true)
            path.addLine(to: CGPoint(x: left + r, y: bottom))
            path.addArc(withCenter: CGPoint(x: left + r, y: bottom - r), radius: r, startAngle: .pi / 2, endAngle: .pi, clockwise: true)
        }
        return path
    }
}
