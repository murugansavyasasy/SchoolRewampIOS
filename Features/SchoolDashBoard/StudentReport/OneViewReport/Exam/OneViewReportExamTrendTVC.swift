//
//  OneViewReportExamTrendTVC.swift
//  School Chimes
//
//  Exam overview: "Score trend" card – line chart of every exam (you, class average,
//  class highest). Tapping an exam shows its three values in the box below the chart.
//  Layout: OneViewReportExamTrendTVC.xib
//

import UIKit

final class OneViewReportExamTrendTVC: UITableViewCell {
    static let id = "OneViewReportExamTrendTVC"

    @IBOutlet weak var cardView: OneViewReportCardView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var legendLabel: UILabel!
    @IBOutlet weak var chartView: OneViewReportLineChartView!
    @IBOutlet weak var readoutView: UIView!
    @IBOutlet weak var readoutTitle: UILabel!
    @IBOutlet weak var youCaption: UILabel!
    @IBOutlet weak var youValue: UILabel!
    @IBOutlet weak var averageCaption: UILabel!
    @IBOutlet weak var averageValue: UILabel!
    @IBOutlet weak var highestCaption: UILabel!
    @IBOutlet weak var highestValue: UILabel!

    /// Called with the newly selected exam so the screen can remember it.
    var onSelect: ((Int) -> Void)?
    private var chart: OneViewReportExamTrendChart?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        titleLabel.text = "Score trend".translated()
        subtitleLabel.text = "Total % in each exam. Tap an exam to compare.".translated()
        legendLabel.attributedText = OneViewReportExamLegendText.make([
            OneViewReportExamLegend(color: OneViewReportExamColor.brand, title: "You".translated(), shape: .line),
            OneViewReportExamLegend(color: OneViewReportExamColor.classAverage, title: "Class average".translated(), shape: .line),
            OneViewReportExamLegend(color: OneViewReportExamColor.classHighest, title: "Class highest".translated(), shape: .line)
        ])
        readoutView.backgroundColor = OneViewReportExamColor.readout
        readoutView.layer.cornerRadius = 14
        youCaption.attributedText = OneViewReportExamLegendText.make([OneViewReportExamLegend(color: OneViewReportExamColor.brand, title: "You".translated(), shape: .line)])
        averageCaption.attributedText = OneViewReportExamLegendText.make([OneViewReportExamLegend(color: OneViewReportExamColor.classAverage, title: "Class avg".translated(), shape: .line)])
        highestCaption.attributedText = OneViewReportExamLegendText.make([OneViewReportExamLegend(color: OneViewReportExamColor.classHighest, title: "Highest".translated(), shape: .line)])
        chartView.onSelect = { [weak self] index in
            self?.showReadout(index)
            self?.onSelect?(index)
        }
    }

    func configure(_ chart: OneViewReportExamTrendChart, selected: Int) {
        self.chart = chart
        let index = min(max(selected, 0), max(chart.labels.count - 1, 0))
        chartView.chart = chart
        chartView.selectedIndex = index
        showReadout(index)
    }

    private func showReadout(_ index: Int) {
        guard let chart = chart, index < chart.labels.count else { return }
        let term = index < chart.terms.count ? chart.terms[index] : ""
        readoutTitle.text = term.isEmpty ? chart.labels[index] : "\(chart.labels[index]) · \(term)"
        func text(_ values: [Double?]) -> String {
            guard index < values.count, let v = values[index] else { return "—" }
            return "\(v.oneViewReportText)%"
        }
        youValue.text = text(chart.you)
        averageValue.text = text(chart.classAverage)
        highestValue.text = text(chart.classHighest)
    }
}

/// Legend text: a short coloured line / square / marker before each title.
enum OneViewReportExamLegendText {
    static func make(_ items: [OneViewReportExamLegend]) -> NSAttributedString {
        let result = NSMutableAttributedString()
        let font = UIFont.systemFont(ofSize: 12)
        for (i, item) in items.enumerated() {
            if i > 0 { result.append(NSAttributedString(string: "    ")) }
            let size: CGSize
            switch item.shape {
            case .line: size = CGSize(width: 16, height: 2)
            case .square: size = CGSize(width: 10, height: 10)
            case .marker: size = CGSize(width: 4, height: 14)
            }
            let image = UIGraphicsImageRenderer(size: size).image { _ in
                item.color.setFill()
                UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: min(3, size.height / 2)).fill()
            }
            let attachment = NSTextAttachment(image: image)
            attachment.bounds = CGRect(x: 0, y: (font.capHeight - size.height) / 2, width: size.width, height: size.height)
            result.append(NSAttributedString(attachment: attachment))
            result.append(NSAttributedString(string: " \(item.title)", attributes: [.font: font, .foregroundColor: OneViewReportExamColor.secondary]))
        }
        return result
    }
}
