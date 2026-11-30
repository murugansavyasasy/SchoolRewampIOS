//
//  OneViewReportFeeVC.swift
//  School Chimes
//
//  One View Report → Fee, with two tabs:
//    Fee details – totals card, one card per fee (with its payments) from fee-details (5),
//                  and the discounts card from discounts (8).
//    Payments    – receipts / received tiles, fee-type chips and receipts from receipts (6),
//                  and the online (gateway) payments from online-payments (7).
//  All four APIs load together; the fee-type chips reload only the receipts.
//  Each part shows its own empty / error card (tap to retry).
//  Layout: OneViewReportFeeVC.xib (see OneViewReportPageVC) and the OneViewReportFee*TVC XIBs.
//

import UIKit

final class OneViewReportFeeVC: OneViewReportPageVC {

    private var feeState: OneViewReportLoadState<OneViewReportFeeDetailsData>?
    private var discountsState: OneViewReportLoadState<OneViewReportDiscountsData>?
    private var receiptsState: OneViewReportLoadState<OneViewReportReceiptsData>?
    private var onlineState: OneViewReportLoadState<OneViewReportOnlinePaymentsData>?

    private var loading = Set<OneViewReportAPI>()
    private var selectedTab: OneViewReportExamTab = .overview      // .overview = Fee details, .subjects = Payments
    /// Fee-type chip title; nil = All.
    private var receiptFilter: String?
    /// Ignores a receipts answer when another chip was picked meanwhile.
    private var receiptsRequest = 0
    /// Fees (by index) whose payments are all shown; the others show the first three.
    private var expandedFees = Set<Int>()
    private var sections: [OneViewReportFeeSection] = []

    override var pageTitle: String { "Fee".translated() }

    override func registerCells() {
        for id in [OneViewReportExamTabsTVC.id, OneViewReportFeeBreakdownTVC.id, OneViewReportFeeItemTVC.id,
                   OneViewReportFeePaymentTVC.id, OneViewReportFeeNoteTVC.id, OneViewReportFeeShowAllTVC.id, OneViewReportFeeDiscountRowTVC.id,
                   OneViewReportFeeReceiptStatsTVC.id, OneViewReportAttendanceTermChipsTVC.id,
                   OneViewReportFeeReceiptRowTVC.id, OneViewReportFeeOnlinePaymentTVC.id] {
            tableView.register(UINib(nibName: id, bundle: nil), forCellReuseIdentifier: id)
        }
    }

    // MARK: - Data

    override func reload() {
        let current = beginLoading()
        loading = []
        load([.feeDetails, .discounts, .receipts, .onlinePayments], generation: current)
    }

    private func load(_ apis: [OneViewReportAPI], generation current: Int) {
        for api in apis {
            loading.insert(api)
            switch api {
            case .feeDetails:
                feeState = nil
                expandedFees = []
                fetch(api, generation: current) { [weak self] (state: OneViewReportLoadState<OneViewReportFeeDetailsData>) in
                    self?.feeState = state
                    self?.finish(api)
                }
            case .discounts:
                discountsState = nil
                fetch(api, generation: current) { [weak self] (state: OneViewReportLoadState<OneViewReportDiscountsData>) in
                    self?.discountsState = state
                    self?.finish(api)
                }
            case .receipts:
                receiptsState = nil
                receiptsRequest += 1
                let request = receiptsRequest
                // "All" sends no fee_category; School fee / Transport / Hostel send 1 / 2 / 3.
                let category = OneViewReportFeeConfig.receiptCategories.first { $0.title == receiptFilter }?.value
                let params: [String: Any] = category.map { ["fee_category": $0] } ?? [:]
                fetch(api, generation: current, extraParams: params) { [weak self] (state: OneViewReportLoadState<OneViewReportReceiptsData>) in
                    guard let self = self, request == self.receiptsRequest else { return }
                    self.receiptsState = state
                    self.finish(api)
                }
            case .onlinePayments:
                onlineState = nil
                fetch(api, generation: current) { [weak self] (state: OneViewReportLoadState<OneViewReportOnlinePaymentsData>) in
                    self?.onlineState = state
                    self?.finish(api)
                }
            default:
                loading.remove(api)
            }
        }
        rebuild()
    }

    private func finish(_ api: OneViewReportAPI) {
        loading.remove(api)
        if loading.isEmpty { endLoading() }
        rebuild()
    }

    /// Reloads one API inside the current load (retry, fee-type chip).
    private func reloadOne(_ api: OneViewReportAPI) {
        if !refresh.isRefreshing { showActivityLoader() }
        load([api], generation: generation)
    }

    // MARK: - Rows

    private func rebuild() {
        var result = [OneViewReportFeeSection(rows: [.tabs(selectedTab)])]
        result += selectedTab == .overview ? feeDetailsSections() : paymentsSections()
        sections = result
        tableView.reloadData()
    }

    private func feeDetailsSections() -> [OneViewReportFeeSection] {
        var result: [OneViewReportFeeSection] = []
        switch feeState {
        case .loaded(let data)?:
            let cards = OneViewReportFeeBuilder.feeCards(data, expanded: expandedFees)
            let totals = OneViewReportFeeBuilder.totals(data)
            if totals.hasValues || !cards.isEmpty {
                result.append(OneViewReportFeeSection(rows: [.totals(totals)]))
            }
            for (i, card) in cards.enumerated() {
                result.append(OneViewReportFeeSection(header: i == 0 ? "Fee breakdown".translated() : nil, rows: card))
            }
            if cards.isEmpty && !totals.hasValues {
                result.append(OneViewReportFeeSection(rows: [.message(title: "Fee details".translated(), text: "No fee assigned for this year.".translated(), retry: nil)]))
            }
        case .empty?:
            result.append(OneViewReportFeeSection(rows: [.message(title: "Fee details".translated(), text: "No fee assigned for this year.".translated(), retry: nil)]))
        case .failed(let error)?:
            result.append(OneViewReportFeeSection(rows: [.message(title: "Fee details".translated(), text: error, retry: .feeDetails)]))
        case nil:
            break
        }

        switch discountsState {
        case .loaded(let data)?:
            let items = OneViewReportFeeBuilder.discounts(data)
            result.append(OneViewReportFeeSection(
                header: "Discounts".translated(),
                note: items.isEmpty ? nil : OneViewReportFeeBuilder.discountSummary(data),
                rows: items.isEmpty
                    ? [.message(title: "Discounts".translated(), text: "No discounts this year.".translated(), retry: nil)]
                    : items.map { .discount($0) }))
        case .empty?:
            result.append(OneViewReportFeeSection(header: "Discounts".translated(),
                                                  rows: [.message(title: "Discounts".translated(), text: "No discounts this year.".translated(), retry: nil)]))
        case .failed(let error)?:
            result.append(OneViewReportFeeSection(header: "Discounts".translated(),
                                                  rows: [.message(title: "Discounts".translated(), text: error, retry: .discounts)]))
        case nil:
            break
        }
        return result
    }

    private func paymentsSections() -> [OneViewReportFeeSection] {
        var result: [OneViewReportFeeSection] = []
        var receipts: [OneViewReportFeeReceiptItem] = []
        if case .loaded(let data)? = receiptsState {
            receipts = OneViewReportFeeBuilder.receipts(data)
        }
        // The stats tiles and fee-type chips always stay on screen (loading, no receipts, error),
        // so the user can always switch to another fee type; a type without receipts shows 0.
        result.append(OneViewReportFeeSection(rows: [.receiptStats(count: "\(receipts.count)",
                                                                   total: FeeAmount.sum(receipts.map { $0.amount == "—" ? "" : $0.amount }))]))
        result.append(OneViewReportFeeSection(rows: [.receiptFilter(selected: receiptFilter)]))
        switch receiptsState {
        case .loaded?, .empty?:
            result.append(OneViewReportFeeSection(rows: receipts.isEmpty
                ? [.message(title: "Receipts".translated(), text: "No receipts yet.".translated(), retry: nil)]
                : receipts.map { .receipt($0) }))
        case .failed(let error)?:
            result.append(OneViewReportFeeSection(rows: [.message(title: "Receipts".translated(), text: error, retry: .receipts)]))
        case nil:
            break
        }

        switch onlineState {
        case .loaded(let data)?:
            let payments = OneViewReportFeeBuilder.onlinePayments(data)
            let note = payments.count == 1 ? "1 \("payment".translated())" : "\(payments.count) \("payments".translated())"
            if payments.isEmpty {
                result.append(OneViewReportFeeSection(header: "Online payments".translated(), note: note,
                                                      rows: [.message(title: "Online payments".translated(), text: "No online payments.".translated(), retry: nil)]))
            } else {
                for (i, payment) in payments.enumerated() {
                    result.append(OneViewReportFeeSection(header: i == 0 ? "Online payments".translated() : nil,
                                                          note: i == 0 ? note : nil, rows: [.online(payment)]))
                }
            }
        case .empty?:
            result.append(OneViewReportFeeSection(header: "Online payments".translated(),
                                                  rows: [.message(title: "Online payments".translated(), text: "No online payments.".translated(), retry: nil)]))
        case .failed(let error)?:
            result.append(OneViewReportFeeSection(header: "Online payments".translated(),
                                                  rows: [.message(title: "Online payments".translated(), text: error, retry: .onlinePayments)]))
        case nil:
            break
        }
        return result
    }

    private func select(_ tab: OneViewReportExamTab) {
        guard tab != selectedTab else { return }
        selectedTab = tab
        rebuild()
        tableView.setContentOffset(CGPoint(x: 0, y: -tableView.adjustedContentInset.top), animated: false)
    }

    private func filterReceipts(_ title: String?) {
        guard title != receiptFilter else { return }
        receiptFilter = title
        reloadOne(.receipts)
    }

    // MARK: - View receipt

    /// Opens the receipt in the app's file viewer (ImageShowVc), the same way certificates are opened.
    private func openReceipt(_ receipt: OneViewReportFeeReceiptItem) {
        guard let url = receipt.fileURL else {
            view.makeToast("This file is not available.".translated())
            return
        }
        let vc = ImageShowVc(nibName: nil, bundle: nil)
        let fileType = url.pathExtension.lowercased()
        vc.fileURL = [FilePath(url: url.absoluteString, type: fileType.isEmpty ? "pdf" : fileType)]
        vc.index = 0
        vc.subjectName = "\("Receipt".translated()) \(receipt.number)"
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }
}

// MARK: - Table

extension OneViewReportFeeVC: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int { sections.count }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { sections[section].rows.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let rows = sections[indexPath.section].rows
        let cell = makeCell(rows[indexPath.row], at: indexPath)
        if let segment = cell as? OneViewReportExamCardRowTVC {
            segment.setCardPosition(isFirst: indexPath.row == 0, isLast: indexPath.row == rows.count - 1)
        }
        return cell
    }

    private func makeCell(_ row: OneViewReportFeeRow, at indexPath: IndexPath) -> UITableViewCell {
        func dequeue<C: UITableViewCell>(_ id: String, _ type: C.Type) -> C {
            tableView.dequeueReusableCell(withIdentifier: id, for: indexPath) as! C
        }
        switch row {
        case .tabs(let tab):
            let cell = dequeue(OneViewReportExamTabsTVC.id, OneViewReportExamTabsTVC.self)
            cell.setTitles("Fee details".translated(), "Payments".translated())
            cell.configure(tab)
            cell.onSelect = { [weak self] tab in self?.select(tab) }
            return cell
        case .totals(let totals):
            let cell = dequeue(OneViewReportFeeBreakdownTVC.id, OneViewReportFeeBreakdownTVC.self)
            cell.configure(totals)
            return cell
        case .feeItem(let fee):
            let cell = dequeue(OneViewReportFeeItemTVC.id, OneViewReportFeeItemTVC.self)
            cell.configure(fee)
            return cell
        case let .feePayment(payment, title):
            let cell = dequeue(OneViewReportFeePaymentTVC.id, OneViewReportFeePaymentTVC.self)
            cell.configure(payment, title: title)
            return cell
        case .feeNote(let note):
            let cell = dequeue(OneViewReportFeeNoteTVC.id, OneViewReportFeeNoteTVC.self)
            cell.configure(note)
            return cell
        case let .feeShowAll(_, count, isExpanded):
            let cell = dequeue(OneViewReportFeeShowAllTVC.id, OneViewReportFeeShowAllTVC.self)
            cell.configure(count: count, isExpanded: isExpanded)
            return cell
        case .discount(let item):
            let cell = dequeue(OneViewReportFeeDiscountRowTVC.id, OneViewReportFeeDiscountRowTVC.self)
            cell.configure(item)
            return cell
        case let .receiptStats(count, total):
            let cell = dequeue(OneViewReportFeeReceiptStatsTVC.id, OneViewReportFeeReceiptStatsTVC.self)
            cell.configure(count: count, total: total)
            return cell
        case .receiptFilter(let selected):
            let cell = dequeue(OneViewReportAttendanceTermChipsTVC.id, OneViewReportAttendanceTermChipsTVC.self)
            cell.allTitle = "All".translated()
            cell.configure(terms: OneViewReportFeeConfig.receiptCategories.map { $0.title }, selected: selected)
            cell.onSelect = { [weak self] title in self?.filterReceipts(title) }
            return cell
        case .receipt(let receipt):
            let cell = dequeue(OneViewReportFeeReceiptRowTVC.id, OneViewReportFeeReceiptRowTVC.self)
            cell.configure(receipt)
            cell.onView = { [weak self] in self?.openReceipt(receipt) }
            return cell
        case .online(let payment):
            let cell = dequeue(OneViewReportFeeOnlinePaymentTVC.id, OneViewReportFeeOnlinePaymentTVC.self)
            cell.configure(payment)
            return cell
        case let .message(title, text, retry):
            return messageCell(title: title, text: text, canRetry: retry != nil, at: indexPath)
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        switch sections[indexPath.section].rows[indexPath.row] {
        case let .message(_, _, retry?):
            reloadOne(retry)
        case let .feeShowAll(feeIndex, _, isExpanded):
            // Show all payments of this fee, or back to the first three.
            if isExpanded { expandedFees.remove(feeIndex) } else { expandedFees.insert(feeIndex) }
            rebuild()
            // After collapsing, keep the fee card on screen.
            if isExpanded {
                tableView.scrollToRow(at: IndexPath(row: 0, section: indexPath.section), at: .none, animated: false)
            }
        default:
            break
        }
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        sections[section].header.map { sectionHeader($0, note: sections[section].note) }
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        sections[section].header == nil ? .leastNonzeroMagnitude : UITableView.automaticDimension
    }

    func tableView(_ tableView: UITableView, estimatedHeightForHeaderInSection section: Int) -> CGFloat {
        sections[section].header == nil ? .leastNonzeroMagnitude : 30
    }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat { .leastNonzeroMagnitude }
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? { nil }
}
