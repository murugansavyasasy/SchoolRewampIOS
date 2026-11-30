//
//  OneViewReportHostelVC.swift
//  School Chimes
//
//  One View Report → Hostel (API 14, hostel): room card (hostel, room / bed / floor,
//  room type, mess) and the hostel fee card. An empty hostel name means no room is allocated.
//  Layout: OneViewReportHostelVC.xib (see OneViewReportPageVC), OneViewReportHostelRoomTVC.xib
//  and the shared OneViewReportInfoHeaderTVC / OneViewReportInfoRowTVC / OneViewReportFeeBreakdownTVC cells.
//

import UIKit

final class OneViewReportHostelVC: OneViewReportPageVC {

    private enum Row {
        case header(title: String)
        case room(room: String, bed: String, floor: String)
        case info(key: String, value: String)
        case fee(OneViewReportFeeBreakdown)
    }

    private var sections: [[Row]] = []

    override var pageTitle: String { "Hostel".translated() }

    override func registerCells() {
        for id in [OneViewReportInfoHeaderTVC.id, OneViewReportHostelRoomTVC.id, OneViewReportInfoRowTVC.id, OneViewReportFeeBreakdownTVC.id] {
            tableView.register(UINib(nibName: id, bundle: nil), forCellReuseIdentifier: id)
        }
    }

    override func reload() {
        let current = beginLoading()
        fetch(.hostel, generation: current) { [weak self] (state: OneViewReportLoadState<OneViewReportHostelData>) in
            self?.endLoading()
            self?.show(state)
        }
    }

    private func show(_ state: OneViewReportLoadState<OneViewReportHostelData>) {
        typealias T = OneViewReportExamText
        tableView.setOneViewReportEmptyState(title: nil)
        switch state {
        case .loaded(let d) where !T.clean(d.hostel_name).isEmpty:
            sections = [[
                .header(title: T.clean(d.hostel_name)),
                .room(room: T.clean(d.room_no), bed: T.clean(d.bed_no), floor: T.clean(d.floor_name)),
                .info(key: "Room type".translated(), value: T.clean(d.room_type)),
                .info(key: "Mess".translated(), value: T.clean(d.mess_type))
            ]]
            let fee = OneViewReportFeeBreakdown(caption: "Hostel fee".translated(), total: d.total_fee_amount,
                                                paid: d.total_paid_amount, pending: d.total_pending_amount,
                                                discount: d.total_discount_amount)
            if fee.hasValues { sections.append([.fee(fee)]) }
        case .loaded, .empty:
            // Nothing else on the page: the empty state sits in the middle of the screen.
            sections = []
            tableView.setOneViewReportEmptyState(title: "Hostel".translated(), message: "No hostel room allocated for this year.".translated())
        case .failed(let error):
            sections = []
            tableView.setOneViewReportEmptyState(title: "Hostel".translated(), message: error) { [weak self] in self?.reload() }
        }
        tableView.reloadData()
    }
}

extension OneViewReportHostelVC: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int { sections.count }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { sections[section].count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let rows = sections[indexPath.section]
        let cell: UITableViewCell
        switch rows[indexPath.row] {
        case .header(let title):
            let header = tableView.dequeueReusableCell(withIdentifier: OneViewReportInfoHeaderTVC.id, for: indexPath) as! OneViewReportInfoHeaderTVC
            header.configure(symbol: "bed.double", caption: "Hostel".translated(), title: title)
            cell = header
        case let .room(room, bed, floor):
            let roomCell = tableView.dequeueReusableCell(withIdentifier: OneViewReportHostelRoomTVC.id, for: indexPath) as! OneViewReportHostelRoomTVC
            roomCell.configure(room: room, bed: bed, floor: floor)
            cell = roomCell
        case let .info(key, value):
            let row = tableView.dequeueReusableCell(withIdentifier: OneViewReportInfoRowTVC.id, for: indexPath) as! OneViewReportInfoRowTVC
            row.configure(key: key, value: value)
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
