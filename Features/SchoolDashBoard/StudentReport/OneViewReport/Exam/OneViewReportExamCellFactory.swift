//
//  OneViewReportExamCellFactory.swift
//  School Chimes
//
//  Registers and fills the Exam cells. Shared by the Exam page and the Exam detail page,
//  which show the same kinds of rows (OneViewReportExamRow).
//

import UIKit

struct OneViewReportExamCellFactory {

    /// Values / callbacks some rows need from the screen.
    var selectedTab: OneViewReportExamTab = .overview
    var selectedTrendIndex = 0
    var showsOlderBars = true
    var onTab: ((OneViewReportExamTab) -> Void)?
    var onTrendSelect: ((Int) -> Void)?

    static func register(in tableView: UITableView) {
        let ids = [OneViewReportExamTabsTVC.id, OneViewReportExamLatestTVC.id, OneViewReportExamStatsTVC.id,
                   OneViewReportExamTrendTVC.id, OneViewReportExamCardTVC.id, OneViewReportExamCardTitleTVC.id,
                   OneViewReportExamRankRowTVC.id, OneViewReportExamChipsTVC.id, OneViewReportExamBarRowTVC.id,
                   OneViewReportExamAnalysisRowTVC.id, OneViewReportExamResultTVC.id, OneViewReportExamCompareRowTVC.id,
                   OneViewReportExamMarksRowTVC.id, OneViewReportMessageTVC.id]
        for id in ids {
            tableView.register(UINib(nibName: id, bundle: nil), forCellReuseIdentifier: id)
        }
    }

    func cell(for section: OneViewReportExamSection, at indexPath: IndexPath, in tableView: UITableView) -> UITableViewCell {
        let row = section.rows[indexPath.row]
        let cell = makeCell(row, at: indexPath, in: tableView)
        if let segment = cell as? OneViewReportExamCardRowTVC {
            segment.setCardPosition(isFirst: indexPath.row == 0, isLast: indexPath.row == section.rows.count - 1)
        }
        return cell
    }

    private func makeCell(_ row: OneViewReportExamRow, at indexPath: IndexPath, in tableView: UITableView) -> UITableViewCell {
        func dequeue<C: UITableViewCell>(_ id: String, _ type: C.Type) -> C {
            tableView.dequeueReusableCell(withIdentifier: id, for: indexPath) as! C
        }
        switch row {
        case .segment:
            let cell = dequeue(OneViewReportExamTabsTVC.id, OneViewReportExamTabsTVC.self)
            cell.configure(selectedTab)
            cell.onSelect = onTab
            return cell
        case .latest(let latest):
            let cell = dequeue(OneViewReportExamLatestTVC.id, OneViewReportExamLatestTVC.self)
            cell.configure(latest)
            return cell
        case .stats(let stats):
            let cell = dequeue(OneViewReportExamStatsTVC.id, OneViewReportExamStatsTVC.self)
            cell.configure(stats)
            return cell
        case .trend(let chart):
            let cell = dequeue(OneViewReportExamTrendTVC.id, OneViewReportExamTrendTVC.self)
            cell.configure(chart, selected: selectedTrendIndex)
            cell.onSelect = onTrendSelect
            return cell
        case .examCard(let card):
            let cell = dequeue(OneViewReportExamCardTVC.id, OneViewReportExamCardTVC.self)
            cell.configure(card)
            return cell
        case let .cardTitle(title, subtitle, legend, showsDivider):
            let cell = dequeue(OneViewReportExamCardTitleTVC.id, OneViewReportExamCardTitleTVC.self)
            cell.configure(title: title, subtitle: subtitle, legend: legend, showsDivider: showsDivider)
            return cell
        case .rank(let item):
            let cell = dequeue(OneViewReportExamRankRowTVC.id, OneViewReportExamRankRowTVC.self)
            cell.configure(item)
            return cell
        case let .trendChips(improving, declining):
            let cell = dequeue(OneViewReportExamChipsTVC.id, OneViewReportExamChipsTVC.self)
            cell.configure(improving: improving, declining: declining)
            return cell
        case .bar(let item):
            let cell = dequeue(OneViewReportExamBarRowTVC.id, OneViewReportExamBarRowTVC.self)
            cell.configure(item, showsOlder: showsOlderBars)
            return cell
        case .analysis(let item):
            let cell = dequeue(OneViewReportExamAnalysisRowTVC.id, OneViewReportExamAnalysisRowTVC.self)
            cell.configure(item)
            return cell
        case .result(let result):
            let cell = dequeue(OneViewReportExamResultTVC.id, OneViewReportExamResultTVC.self)
            cell.configure(result)
            return cell
        case .compare(let item):
            let cell = dequeue(OneViewReportExamCompareRowTVC.id, OneViewReportExamCompareRowTVC.self)
            cell.configure(item)
            return cell
        case .marks(let item):
            let cell = dequeue(OneViewReportExamMarksRowTVC.id, OneViewReportExamMarksRowTVC.self)
            cell.configure(item)
            return cell
        case let .message(title, text, canRetry):
            let cell = dequeue(OneViewReportMessageTVC.id, OneViewReportMessageTVC.self)
            cell.configure(title: title, message: text, canRetry: canRetry)
            return cell
        }
    }

    /// Small uppercase title above a card ("EXAMS", "TERMS", "SUBJECT ANALYSIS").
    static func headerView(_ title: String) -> UIView {
        let container = UIView()
        container.backgroundColor = UIColor(feeHex: "F4F5F7")
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.attributedText = NSAttributedString(string: title.uppercased(), attributes: [
            .font: UIFont.systemFont(ofSize: 12, weight: .semibold),
            .foregroundColor: OneViewReportExamColor.muted,
            .kern: 1.0
        ])
        label.accessibilityTraits = .header
        container.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            label.topAnchor.constraint(equalTo: container.topAnchor, constant: 4),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -10)
        ])
        return container
    }
}
