//
//  OneViewReportFeeVC.swift
//  School Chimes
//
//  One View Report → Fee, with two tabs:
//    Fee details – total fee card (with the "Collected over time" chart) and the "Fee breakdown"
//                  carousel, one card per fee, from fee-details (5); the discounts card from discounts (8).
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
    /// Fees (by index) whose "Payment history" is open; closed by default and when swiping away.
    private var openHistoryFees = Set<Int>()
    /// Fee breakdown card on screen, kept across reloads of the table.
    private var feePage = 0
    private var sections: [OneViewReportFeeSection] = []

    override var pageTitle: String { "Fee".translated() }

    override func registerCells() {
        for id in [OneViewReportExamTabsTVC.id, OneViewReportFeeTotalTVC.id, OneViewReportFeeCarouselTVC.id,
                   OneViewReportFeeDiscountRowTVC.id,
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
                openHistoryFees = []
                feePage = 0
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
            let cards = OneViewReportFeeBuilder.feeCards(data, openHistory: openHistoryFees, expanded: expandedFees)
            let total = OneViewReportFeeBuilder.totalCard(data)
            if total.hasValues || !cards.isEmpty {
                result.append(OneViewReportFeeSection(rows: [.totalFee(total)]))
            }
            if !cards.isEmpty {
                result.append(OneViewReportFeeSection(rows: [.feeCards(cards)]))
            }
            if cards.isEmpty && !total.hasValues {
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

    /// Opens / closes the payment history of the fee at `index`.
    private func toggleHistory(of index: Int) {
        if openHistoryFees.contains(index) {
            openHistoryFees.remove(index)
            expandedFees.remove(index)
        } else {
            openHistoryFees.insert(index)
        }
        rebuild()
    }

    /// Another fee card is on screen: close any open payment history so the row shrinks back.
    private func showFeePage(_ page: Int) {
        feePage = page
        guard !openHistoryFees.isEmpty || !expandedFees.isEmpty else { return }
        openHistoryFees = []
        expandedFees = []
        rebuild()
    }

    /// Shows all payments of the fee at `index` in its card, or back to the first three.
    private func togglePayments(of index: Int) {
        let wasExpanded = expandedFees.contains(index)
        if wasExpanded { expandedFees.remove(index) } else { expandedFees.insert(index) }
        rebuild()
        // After collapsing, keep the carousel on screen.
        if wasExpanded, let section = sections.firstIndex(where: {
            if case .feeCards? = $0.rows.first { return true }
            return false
        }) {
            tableView.scrollToRow(at: IndexPath(row: 0, section: section), at: .top, animated: false)
        }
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
        case .totalFee(let card):
            let cell = dequeue(OneViewReportFeeTotalTVC.id, OneViewReportFeeTotalTVC.self)
            cell.configure(card)
            return cell
        case .feeCards(let cards):
            let cell = dequeue(OneViewReportFeeCarouselTVC.id, OneViewReportFeeCarouselTVC.self)
            cell.configure(cards: cards, page: feePage, width: tableView.bounds.width)
            cell.onPageChange = { [weak self] page in self?.showFeePage(page) }
            cell.onToggle = { [weak self] index in self?.togglePayments(of: index) }
            cell.onHistoryToggle = { [weak self] index in self?.toggleHistory(of: index) }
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
