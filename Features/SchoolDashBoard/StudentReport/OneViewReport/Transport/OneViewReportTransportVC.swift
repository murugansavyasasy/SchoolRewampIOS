//
//  OneViewReportTransportVC.swift
//  School Chimes
//
//  One View Report → Transport (API 13, transport): bus pass card (route, stop, fee type,
//  months) and the transport fee card. No route means no bus pass for the year.
//  Layout: OneViewReportTransportVC.xib (see OneViewReportPageVC) and the shared
//  OneViewReportInfoHeaderTVC / OneViewReportInfoRowTVC / OneViewReportFeeBreakdownTVC cells.
//

import UIKit

final class OneViewReportTransportVC: OneViewReportPageVC {

    private enum Row {
        case header(title: String)
        case info(key: String, value: String, chips: [String])
        case fee(OneViewReportFeeBreakdown)
    }

    private var sections: [[Row]] = []

    override var pageTitle: String { "Transport".translated() }

    override func registerCells() {
        for id in [OneViewReportInfoHeaderTVC.id, OneViewReportInfoRowTVC.id, OneViewReportFeeBreakdownTVC.id] {
            tableView.register(UINib(nibName: id, bundle: nil), forCellReuseIdentifier: id)
        }
    }

    override func reload() {
        let current = beginLoading()
        fetch(.transport, generation: current) { [weak self] (state: OneViewReportLoadState<OneViewReportTransportData>) in
            self?.endLoading()
            self?.show(state)
        }
    }

    private func show(_ state: OneViewReportLoadState<OneViewReportTransportData>) {
        typealias T = OneViewReportExamText
        tableView.setOneViewReportEmptyState(title: nil)
        switch state {
        case .loaded(let d) where !T.clean(d.route_name).isEmpty:
            let months = T.clean(d.month_given).split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
            var pass: [Row] = [.header(title: T.clean(d.route_name))]
            pass.append(.info(key: "Stop".translated(), value: T.clean(d.stop_name), chips: []))
            pass.append(.info(key: "Fee type".translated(), value: T.clean(d.route_fee_type_name), chips: []))
            pass.append(.info(key: "Months".translated(), value: "", chips: months))
            sections = [pass]
            let fee = OneViewReportFeeBreakdown(caption: "Transport fee".translated(), total: d.total_fee_amount,
                                                paid: d.total_paid_amount, pending: d.total_pending_amount,
                                                discount: d.total_discount_amount)
            if fee.hasValues { sections.append([.fee(fee)]) }
        case .loaded, .empty:
            // Nothing else on the page: the empty state sits in the middle of the screen.
            sections = []
            tableView.setOneViewReportEmptyState(title: "Transport".translated(), message: "No bus pass for this year.".translated())
        case .failed(let error):
            sections = []
            tableView.setOneViewReportEmptyState(title: "Transport".translated(), message: error) { [weak self] in self?.reload() }
        }
        tableView.reloadData()
    }
}

extension OneViewReportTransportVC: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int { sections.count }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { sections[section].count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let rows = sections[indexPath.section]
        let cell: UITableViewCell
        switch rows[indexPath.row] {
        case .header(let title):
            let header = tableView.dequeueReusableCell(withIdentifier: OneViewReportInfoHeaderTVC.id, for: indexPath) as! OneViewReportInfoHeaderTVC
            header.configure(symbol: "bus", caption: "Route".translated(), title: title)
            cell = header
        case let .info(key, value, chips):
            let row = tableView.dequeueReusableCell(withIdentifier: OneViewReportInfoRowTVC.id, for: indexPath) as! OneViewReportInfoRowTVC
            row.configure(key: key, value: value, chips: chips)
            cell = row
        case .fee(let fee):
            let feeCell = tableView.dequeueReusableCell(withIdentifier: OneViewReportFeeBreakdownTVC.id, for: indexPath) as! OneViewReportFeeBreakdownTVC
            feeCell.configure(fee)
            cell = feeCell
        }
        if let segment = cell as? OneViewReportExamCardRowTVC {
            segment.setCardPosition(isFirst: indexPath.row == 0, isLast: indexPath.row == rows.count - 1)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat { .leastNonzeroMagnitude }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? { nil }
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat { .leastNonzeroMagnitude }
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? { nil }
}
