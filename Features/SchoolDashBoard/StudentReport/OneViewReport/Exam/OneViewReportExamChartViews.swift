//
//  OneViewReportExamChartViews.swift
//  School Chimes
//
//  Small charts drawn for the Exam pages (custom classes in the cell XIBs):
//  - OneViewReportLineChartView: score trend (you / class average / class highest), tap an exam to select it.
//  - OneViewReportSubjectBarsView: one subject's older and latest exam % as two bars.
//  - OneViewReportCompareBarView: one subject's % with class average and highest markers.
//

import UIKit

// MARK: - Score trend line chart

final class OneViewReportLineChartView: UIView {

    var chart: OneViewReportExamTrendChart? { didSet { setNeedsDisplay(); updateAccessibility() } }
    var selectedIndex = 0 { didSet { setNeedsDisplay(); updateAccessibility() } }
    /// Called when an exam column is tapped (or changed with VoiceOver).
    var onSelect: ((Int) -> Void)?

    private let left: CGFloat = 34, right: CGFloat = 10, top: CGFloat = 12, bottom: CGFloat = 32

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
        contentMode = .redraw
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped(_:))))
        isAccessibilityElement = true
        accessibilityTraits = .adjustable
    }

    private var count: Int { chart?.labels.count ?? 0 }
    private var plotWidth: CGFloat { max(bounds.width - left - right, 1) }
    private var plotHeight: CGFloat { max(bounds.height - top - bottom, 1) }

    /// Lowest value on the y axis: 60, or lower (in steps of 20) when a score is below 60.
    private var minimum: Double {
        let values = (chart?.you ?? []) + (chart?.classAverage ?? []) + (chart?.classHighest ?? [])
        let lowest = values.compactMap { $0 }.min() ?? 60
        return lowest >= 60 ? 60 : max(floor(lowest / 20) * 20, 0)
    }

    private func x(_ index: Int) -> CGFloat {
        left + plotWidth * (CGFloat(index) + 0.5) / CGFloat(max(count, 1))
    }

    private func y(_ value: Double) -> CGFloat {
        let minValue = minimum
        let clamped = min(max(value, minValue), 100)
        return top + plotHeight * CGFloat(1 - (clamped - minValue) / (100 - minValue))
    }

    override func draw(_ rect: CGRect) {
        guard let chart = chart, count > 0, let ctx = UIGraphicsGetCurrentContext() else { return }
        let minValue = minimum

        // Grid lines and y labels (5 ticks)
        let labelAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.monospacedDigitSystemFont(ofSize: 11, weight: .regular),
            .foregroundColor: OneViewReportExamColor.muted
        ]
        for step in 0...4 {
            let value = 100 - Double(step) * (100 - minValue) / 4
            let lineY = y(value)
            ctx.setFillColor(OneViewReportExamColor.divider.cgColor)
            ctx.fill(CGRect(x: left, y: lineY, width: plotWidth, height: 1))
            let text = String(Int(value.rounded())) as NSString
            let size = text.size(withAttributes: labelAttributes)
            text.draw(at: CGPoint(x: left - 8 - size.width, y: lineY - size.height / 2), withAttributes: labelAttributes)
        }
        ctx.setFillColor(OneViewReportExamColor.axis.cgColor)
        ctx.fill(CGRect(x: left, y: top + plotHeight, width: plotWidth, height: 1))

        // Selected exam marker
        let selected = min(max(selectedIndex, 0), count - 1)
        ctx.setFillColor(UIColor(feeHex: "9AA4B2").cgColor)
        ctx.fill(CGRect(x: x(selected), y: top, width: 1, height: plotHeight))

        // Lines, then dots on top
        let series: [([Double?], UIColor)] = [(chart.classHighest, OneViewReportExamColor.classHighest),
                                              (chart.classAverage, OneViewReportExamColor.classAverage),
                                              (chart.you, OneViewReportExamColor.brand)]
        for (values, color) in series {
            let path = UIBezierPath()
            path.lineWidth = 2
            path.lineJoinStyle = .round
            path.lineCapStyle = .round
            var started = false
            for (i, value) in values.enumerated() where i < count {
                guard let value = value else { continue }
                let point = CGPoint(x: x(i), y: y(value))
                if started { path.addLine(to: point) } else { path.move(to: point); started = true }
            }
            color.setStroke()
            path.stroke()
        }
        for (values, color) in series {
            for (i, value) in values.enumerated() where i < count {
                guard let value = value else { continue }
                let center = CGPoint(x: x(i), y: y(value))
                UIColor.white.setFill()
                UIBezierPath(ovalIn: CGRect(x: center.x - 6, y: center.y - 6, width: 12, height: 12)).fill()
                color.setFill()
                UIBezierPath(ovalIn: CGRect(x: center.x - 4, y: center.y - 4, width: 8, height: 8)).fill()
            }
        }

        // Exam names under the axis, the selected one in bold
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        paragraph.lineBreakMode = .byTruncatingTail
        let columnWidth = min(80, plotWidth / CGFloat(count))
        for (i, label) in chart.labels.enumerated() {
            let isSelected = i == selected
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12, weight: isSelected ? .bold : .medium),
                .foregroundColor: isSelected ? OneViewReportExamColor.ink : OneViewReportExamColor.muted,
                .paragraphStyle: paragraph
            ]
            (label as NSString).draw(in: CGRect(x: x(i) - columnWidth / 2, y: top + plotHeight + 8, width: columnWidth, height: 16),
                                     withAttributes: attributes)
        }
    }

    @objc private func tapped(_ gesture: UITapGestureRecognizer) {
        guard count > 0 else { return }
        let location = gesture.location(in: self).x - left
        let index = Int(location / (plotWidth / CGFloat(count)))
        select(min(max(index, 0), count - 1))
    }

    private func select(_ index: Int) {
        guard index != selectedIndex else { return }
        selectedIndex = index
        onSelect?(index)
    }

    // MARK: VoiceOver: swipe up / down to move between exams

    override func accessibilityIncrement() { select(min(selectedIndex + 1, count - 1)) }
    override func accessibilityDecrement() { select(max(selectedIndex - 1, 0)) }

    private func updateAccessibility() {
        accessibilityLabel = "Score trend".translated()
        guard let chart = chart, selectedIndex < chart.labels.count else { accessibilityValue = nil; return }
        func text(_ values: [Double?]) -> String {
            guard selectedIndex < values.count, let v = values[selectedIndex] else { return "—" }
            return "\(v.oneViewReportText)%"
        }
        accessibilityValue = "\(chart.labels[selectedIndex]): \("You".translated()) \(text(chart.you)), "
            + "\("Class average".translated()) \(text(chart.classAverage)), \("Class highest".translated()) \(text(chart.classHighest))"
    }
}

extension Double {
    /// 96.0 → "96", 72.7 → "72.7"
    var oneViewReportText: String { self == rounded() ? String(Int(self)) : String(format: "%.1f", self) }
}

// MARK: - Subject bars (older + latest exam)

final class OneViewReportSubjectBarsView: UIView {

    var older: Double? { didSet { invalidateIntrinsicContentSize(); setNeedsDisplay() } }
    var latest: Double? { didSet { setNeedsDisplay() } }
    var latestLabel = "" { didSet { setNeedsDisplay() } }
    /// Draws 0 / 50 / 100 under the bars (last subject only).
    var showsAxis = false { didSet { invalidateIntrinsicContentSize(); setNeedsDisplay() } }
    var showsOlder = true { didSet { invalidateIntrinsicContentSize(); setNeedsDisplay() } }

    private let barHeight: CGFloat = 10
    private let axisHeight: CGFloat = 22
    /// Room after the latest bar for its value.
    private let labelSpace: CGFloat = 44

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        contentMode = .redraw
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        contentMode = .redraw
    }

    private var barsHeight: CGFloat { showsOlder ? barHeight * 2 + 2 : barHeight }

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: barsHeight + (showsAxis ? axisHeight : 0))
    }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let full = max(bounds.width - labelSpace, 1)
        let gridHeight = barsHeight

        // 0 axis and 50 / 100 grid lines
        ctx.setFillColor(OneViewReportExamColor.axis.cgColor)
        ctx.fill(CGRect(x: 0, y: 0, width: 1, height: gridHeight))
        ctx.setFillColor(OneViewReportExamColor.divider.cgColor)
        ctx.fill(CGRect(x: full / 2, y: 0, width: 1, height: gridHeight))
        ctx.fill(CGRect(x: full, y: 0, width: 1, height: gridHeight))

        func bar(_ value: Double?, y: CGFloat, color: UIColor) -> CGFloat {
            guard let value = value else { return 0 }
            let width = max(2, full * CGFloat(min(max(value, 0), 100)) / 100)
            let path = UIBezierPath(roundedRect: CGRect(x: 0, y: y, width: width, height: barHeight),
                                    byRoundingCorners: [.topRight, .bottomRight], cornerRadii: CGSize(width: 4, height: 4))
            color.setFill()
            path.fill()
            return width
        }

        var latestY: CGFloat = 0
        if showsOlder {
            _ = bar(older, y: 0, color: OneViewReportExamColor.older)
            latestY = barHeight + 2
        }
        let latestWidth = bar(latest, y: latestY, color: OneViewReportExamColor.brand)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 12, weight: .semibold),
            .foregroundColor: OneViewReportExamColor.ink
        ]
        let text = latestLabel as NSString
        let size = text.size(withAttributes: attributes)
        text.draw(at: CGPoint(x: latestWidth + 6, y: latestY + (barHeight - size.height) / 2), withAttributes: attributes)

        guard showsAxis else { return }
        let axisAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11),
            .foregroundColor: OneViewReportExamColor.muted
        ]
        for (value, position) in [("0", CGFloat(0)), ("50", full / 2), ("100", full)] {
            let label = value as NSString
            let labelSize = label.size(withAttributes: axisAttributes)
            let originX = position == 0 ? 0 : position - labelSize.width / 2
            label.draw(at: CGPoint(x: originX, y: gridHeight + 6), withAttributes: axisAttributes)
        }
    }
}

// MARK: - You vs class bar

final class OneViewReportCompareBarView: UIView {

    var you: Double? { didSet { setNeedsDisplay() } }
    var classAverage: Double? { didSet { setNeedsDisplay() } }
    var classHighest: Double? { didSet { setNeedsDisplay() } }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        contentMode = .redraw
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        contentMode = .redraw
    }

    override var intrinsicContentSize: CGSize { CGSize(width: UIView.noIntrinsicMetric, height: 18) }

    override func draw(_ rect: CGRect) {
        let width = bounds.width
        func at(_ value: Double) -> CGFloat { width * CGFloat(min(max(value, 0), 100)) / 100 }
        let radii = CGSize(width: 4, height: 4)

        OneViewReportExamColor.track.setFill()
        UIBezierPath(roundedRect: CGRect(x: 0, y: 4, width: width, height: 10),
                     byRoundingCorners: [.topRight, .bottomRight], cornerRadii: radii).fill()
        if let you = you {
            OneViewReportExamColor.brand.setFill()
            UIBezierPath(roundedRect: CGRect(x: 0, y: 4, width: max(2, at(you)), height: 10),
                         byRoundingCorners: [.topRight, .bottomRight], cornerRadii: radii).fill()
        }

        func marker(_ value: Double?, color: UIColor) {
            guard let value = value else { return }
            let originX = min(max(at(value) - 2, 0), width - 4)
            UIColor.white.setFill()
            UIBezierPath(roundedRect: CGRect(x: originX - 2, y: -2, width: 8, height: 22), cornerRadius: 3).fill()
            color.setFill()
            UIBezierPath(roundedRect: CGRect(x: originX, y: 0, width: 4, height: 18), cornerRadius: 2).fill()
        }
        marker(classAverage, color: OneViewReportExamColor.classAverage)
        marker(classHighest, color: OneViewReportExamColor.classHighest)
    }
}
