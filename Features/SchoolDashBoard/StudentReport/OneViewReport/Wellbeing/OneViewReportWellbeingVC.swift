//
//  OneViewReportWellbeingVC.swift
//  School Chimes
//
//  One View Report → Well-being. Loads two APIs side by side (both return every record of the student):
//    accomplishments (16) → positive entries (positive behaviour, accomplishments)
//    incidents (17)       → negative entries (negative incidents, indisciplinary)
//  Shows the "All records" summary (split bar, 4 counts), All / Positive / Negative chips and the
//  entries newest first. Each API's error shows its own card (tap to retry).
//  Layout: OneViewReportWellbeingVC.xib (see OneViewReportPageVC) and the OneViewReportWellbeing*TVC XIBs.
//

import UIKit

/// One accomplishment or incident.
struct OneViewReportWellbeingEntry {
    let isPositive: Bool
    let type: String
    let report: String
    let date: String
    /// "yyyyMMdd" for sorting.
    let sortKey: String
}

enum OneViewReportWellbeingFilter: Int, CaseIterable {
    case all, positive, negative

    var title: String {
        switch self {
        case .all: return "All".translated()
        case .positive: return "Positive".translated()
        case .negative: return "Negative".translated()
        }
    }
}

struct OneViewReportWellbeingSummary {
    let positive: Int
    let negative: Int
    let positiveBehaviour: Int
    let accomplishments: Int
    let negativeIncidents: Int
    let indisciplinary: Int
}

final class OneViewReportWellbeingVC: OneViewReportPageVC {

    private enum Row {
        case summary(OneViewReportWellbeingSummary)
        case filter(counts: [Int], selected: OneViewReportWellbeingFilter)
        case entry(OneViewReportWellbeingEntry)
        case message(title: String, text: String, retry: OneViewReportAPI?)
    }

    private var accomplishmentsState: OneViewReportLoadState<OneViewReportAccomplishmentsData>?
    private var incidentsState: OneViewReportLoadState<OneViewReportIncidentsData>?
    private var pending = 0
    private var filter: OneViewReportWellbeingFilter = .all
    private var sections: [[Row]] = []

    override var pageTitle: String { "Well-being".translated() }

    override func registerCells() {
        for id in [OneViewReportWellbeingSummaryTVC.id, OneViewReportWellbeingFilterTVC.id, OneViewReportWellbeingEntryTVC.id] {
            tableView.register(UINib(nibName: id, bundle: nil), forCellReuseIdentifier: id)
        }
    }

    override func reload() {
        load([.accomplishments, .incidents])
    }

    private func load(_ apis: [OneViewReportAPI]) {
        let current = beginLoading()
        pending = apis.count
        for api in apis {
            switch api {
            case .accomplishments:
                accomplishmentsState = nil
                fetch(api, generation: current) { [weak self] (state: OneViewReportLoadState<OneViewReportAccomplishmentsData>) in
                    self?.accomplishmentsState = state
                    self?.finishOne()
                }
            case .incidents:
                incidentsState = nil
                fetch(api, generation: current) { [weak self] (state: OneViewReportLoadState<OneViewReportIncidentsData>) in
                    self?.incidentsState = state
                    self?.finishOne()
                }
            default:
                pending -= 1
            }
        }
        if !apis.isEmpty && pending == 0 { endLoading() }
    }

    /// Builds the page once both answers are in, so the summary counts are complete.
    private func finishOne() {
        pending -= 1
        guard pending <= 0 else { return }
        endLoading()
        rebuild()
    }

    private func rebuild() {
        typealias T = OneViewReportExamText
        var errors: [Row] = []
        var positive: [OneViewReportWellbeingEntry] = []
        var negative: [OneViewReportWellbeingEntry] = []

        switch accomplishmentsState {
        case .loaded(let data)?:
            positive = (data.accomplishments ?? []).map {
                entry(positive: true, type: $0.accomplishment_type, report: $0.report_type, date: $0.accomplishment_date)
            }
        case .failed(let error)?:
            errors.append(.message(title: "Accomplishments".translated(), text: error, retry: .accomplishments))
        default:
            break
        }
        switch incidentsState {
        case .loaded(let data)?:
            negative = (data.incidents ?? []).map {
                entry(positive: false, type: $0.incident_type, report: $0.report_type, date: $0.incident_date)
            }
        case .failed(let error)?:
            errors.append(.message(title: "Incidents".translated(), text: error, retry: .incidents))
        default:
            break
        }

        // Counts by report type (matched loosely: the API sends e.g. "Positive Behaviour").
        func count(_ list: [OneViewReportWellbeingEntry], _ keyword: String) -> Int {
            list.filter { $0.report.lowercased().contains(keyword) }.count
        }
        let summary = OneViewReportWellbeingSummary(
            positive: positive.count, negative: negative.count,
            positiveBehaviour: count(positive, "positive"), accomplishments: count(positive, "accomplish"),
            negativeIncidents: count(negative, "negative"), indisciplinary: count(negative, "indisciplin"))

        let all = (positive + negative).sorted { $0.sortKey > $1.sortKey }
        let shown: [OneViewReportWellbeingEntry]
        switch filter {
        case .all: shown = all
        case .positive: shown = positive.sorted { $0.sortKey > $1.sortKey }
        case .negative: shown = negative.sorted { $0.sortKey > $1.sortKey }
        }

        // Nothing on the page at all: one centred empty / error state, like Certificates.
        tableView.setOneViewReportEmptyState(title: nil)
        if all.isEmpty && (errors.isEmpty || errors.count == 2) {
            sections = []
            if case let .message(_, error, _)? = errors.first {
                tableView.setOneViewReportEmptyState(title: "Well-being".translated(), message: error) { [weak self] in self?.reload() }
            } else {
                tableView.setOneViewReportEmptyState(title: "Well-being".translated(), message: "Nothing recorded yet.".translated())
            }
            tableView.reloadData()
            return
        }

        var result: [[Row]] = errors.map { [$0] }
        result.append([.summary(summary)])
        result.append([.filter(counts: [all.count, positive.count, negative.count], selected: filter)])
        result.append(shown.isEmpty
                      ? [.message(title: "Well-being".translated(), text: "Nothing recorded yet.".translated(), retry: nil)]
                      : shown.map { .entry($0) })
        sections = result
        tableView.reloadData()
    }

    private func entry(positive: Bool, type: String?, report: String?, date: String?) -> OneViewReportWellbeingEntry {
        typealias T = OneViewReportExamText
        let raw = T.clean(date)
        let parts = raw.split(separator: "/")
        let input = DateFormatter()
        input.locale = Locale(identifier: "en_US_POSIX")
        input.dateFormat = "dd/MM/yyyy"
        let output = DateFormatter()
        output.dateFormat = "d MMM yyyy"
        return OneViewReportWellbeingEntry(
            isPositive: positive,
            type: T.clean(type).isEmpty ? "—" : T.clean(type),
            report: T.clean(report),
            date: input.date(from: raw).map { output.string(from: $0) } ?? raw,
            sortKey: parts.count == 3 ? "\(parts[2])\(parts[1])\(parts[0])" : "")
    }
}

extension OneViewReportWellbeingVC: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int { sections.count }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { sections[section].count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let rows = sections[indexPath.section]
        switch rows[indexPath.row] {
        case .summary(let summary):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportWellbeingSummaryTVC.id, for: indexPath) as! OneViewReportWellbeingSummaryTVC
            cell.configure(summary)
            return cell
        case let .filter(counts, selected):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportWellbeingFilterTVC.id, for: indexPath) as! OneViewReportWellbeingFilterTVC
            cell.configure(counts: counts, selected: selected)
            cell.onSelect = { [weak self] filter in
                self?.filter = filter
                self?.rebuild()
            }
            return cell
        case .entry(let entry):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportWellbeingEntryTVC.id, for: indexPath) as! OneViewReportWellbeingEntryTVC
            cell.configure(entry)
            cell.setCardPosition(isFirst: indexPath.row == 0, isLast: indexPath.row == rows.count - 1)
            return cell
        case let .message(title, text, retry):
            return messageCell(title: title, text: text, canRetry: retry != nil, at: indexPath)
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if case let .message(_, _, retry?) = sections[indexPath.section][indexPath.row] {
            load([retry])
        }
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat { .leastNonzeroMagnitude }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? { nil }
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat { .leastNonzeroMagnitude }
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? { nil }
}
