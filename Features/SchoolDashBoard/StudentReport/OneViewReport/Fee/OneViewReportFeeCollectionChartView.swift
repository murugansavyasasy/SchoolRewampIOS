//
//  OneViewReportFeeCollectionChartView.swift
//  School Chimes
//
//  Fee → Total fee card: "Collected over time" step chart. The blue line climbs at every
//  payment (dots), the dark line is the payable amount and the orange line at the end
//  shows what is still due. Used as a custom class inside OneViewReportFeeTotalTVC.xib.
//

import UIKit

final class OneViewReportFeeCollectionChartView: UIView {

    private var chart: OneViewReportFeeCollectionChart?

    private let axisWidth: CGFloat = 46
    private let monthHeight: CGFloat = 26
    /// Room above the chart for the "Payable …" label.
    private let topSpace: CGFloat = 22

    private let lineColor = OneViewReportColor.paid
    private let payableColor = OneViewReportExamColor.ink
    private let dueColor = OneViewReportColor.pending
    private let dueTextColor = OneViewReportColor.pendingText
    private let gridColor = OneViewReportExamColor.segmentTrack
    private let labelColor = OneViewReportExamColor.muted

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .clear
        contentMode = .redraw
        isAccessibilityElement = true
    }

    func configure(_ chart: OneViewReportFeeCollectionChart) {
        self.chart = chart
        accessibilityLabel = [chart.payableText, chart.dueText].filter { !$0.isEmpty }.joined(separator: ", ")
        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        guard let chart = chart, !chart.months.isEmpty, let context = UIGraphicsGetCurrentContext() else { return }
        let plot = CGRect(x: axisWidth, y: topSpace, width: bounds.width - axisWidth, height: bounds.height - topSpace - monthHeight)
        guard plot.width > 0, plot.height > 0 else { return }

        let slot = plot.width / CGFloat(chart.months.count)
        func x(_ position: CGFloat) -> CGFloat { plot.minX + position * slot }
        func y(_ value: Double) -> CGFloat { plot.maxY - CGFloat(value / chart.maxValue) * plot.height }

        let small = UIFont.systemFont(ofSize: 12)
        let smallBold = UIFont.systemFont(ofSize: 12, weight: .semibold)

        // Grid lines and y-axis labels (₹0 at the bottom).
        for (i, text) in chart.axisLabels.enumerated() {
            let lineY = plot.maxY - plot.height * CGFloat(i) / CGFloat(max(chart.axisLabels.count - 1, 1))
            context.setStrokeColor((i == 0 ? OneViewReportExamColor.axis : gridColor).cgColor)
            context.setLineWidth(1)
            context.move(to: CGPoint(x: plot.minX, y: lineY))
            context.addLine(to: CGPoint(x: plot.maxX, y: lineY))
            context.strokePath()
            drawText(text, font: small, color: labelColor, at: CGPoint(x: plot.minX - 8, y: lineY), anchor: .right)
        }

        // Month labels, centred in their slot (every other one when crowded).
        let labelStep = chart.months.count > 7 ? 2 : 1
        for (i, month) in chart.months.enumerated() where i % labelStep == 0 {
            drawText(month, font: small, color: labelColor, at: CGPoint(x: x(CGFloat(i) + 0.5), y: plot.maxY + monthHeight / 2 + 2), anchor: .center)
        }

        // Collected: a step line that climbs at every payment, with the area under it filled.
        let lastTotal = chart.points.last?.total ?? 0
        let stepPath = UIBezierPath()
        stepPath.move(to: CGPoint(x: plot.minX, y: y(0)))
        var previous = 0.0
        for point in chart.points {
            stepPath.addLine(to: CGPoint(x: x(point.position), y: y(previous)))
            stepPath.addLine(to: CGPoint(x: x(point.position), y: y(point.total)))
            previous = point.total
        }
        stepPath.addLine(to: CGPoint(x: plot.maxX, y: y(lastTotal)))

        let fill = stepPath.copy() as! UIBezierPath
        fill.addLine(to: CGPoint(x: plot.maxX, y: y(0)))
        fill.close()
        lineColor.withAlphaComponent(0.1).setFill()
        fill.fill()

        lineColor.setStroke()
        stepPath.lineWidth = 2
        stepPath.lineJoinStyle = .round
        stepPath.stroke()

        // Payable line and its label.
        let payableY = y(chart.payable)
        context.setStrokeColor(payableColor.cgColor)
        context.setLineWidth(1.5)
        context.move(to: CGPoint(x: plot.minX, y: payableY))
        context.addLine(to: CGPoint(x: plot.maxX, y: payableY))
        context.strokePath()
        drawText(chart.payableText, font: smallBold, color: OneViewReportExamColor.secondary,
                 at: CGPoint(x: plot.maxX, y: payableY - 10), anchor: .right)

        // Still due: orange line from what was collected up to the payable line.
        if !chart.dueText.isEmpty, y(lastTotal) > payableY {
            context.setStrokeColor(dueColor.cgColor)
            context.setLineWidth(2)
            context.move(to: CGPoint(x: plot.maxX - 1, y: y(lastTotal)))
            context.addLine(to: CGPoint(x: plot.maxX - 1, y: payableY))
            context.strokePath()
            drawText(chart.dueText, font: smallBold, color: dueTextColor,
                     at: CGPoint(x: plot.maxX - 8, y: payableY + 12), anchor: .right)
        }

        // A dot at every payment.
        for point in chart.points {
            let center = CGPoint(x: x(point.position), y: y(point.total))
            let dot = UIBezierPath(arcCenter: center, radius: 5, startAngle: 0, endAngle: .pi * 2, clockwise: true)
            lineColor.setFill()
            dot.fill()
            UIColor.white.setStroke()
            dot.lineWidth = 1.5
            dot.stroke()
        }
    }

    private enum Anchor { case left, center, right }

    /// Draws `text` vertically centred on `point`, with its left / centre / right edge at `point.x`.
    private func drawText(_ text: String, font: UIFont, color: UIColor, at point: CGPoint, anchor: Anchor) {
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
        let size = (text as NSString).size(withAttributes: attributes)
        let originX: CGFloat
        switch anchor {
        case .left: originX = point.x
        case .center: originX = point.x - size.width / 2
        case .right: originX = point.x - size.width
        }
        (text as NSString).draw(at: CGPoint(x: originX, y: point.y - size.height / 2), withAttributes: attributes)
    }
}
