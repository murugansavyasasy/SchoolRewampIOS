//
//  OneViewReportFeeModels.swift
//  School Chimes
//
//  One View Report → Fee: display models for the two tabs, built from
//    fee-details (5) and discounts (8)       → "Fee details" tab
//    receipts (6) and online-payments (7)    → "Payments" tab
//  Response models are in Model.swift.
//

import UIKit

enum OneViewReportFeeConfig {
    /// Server in front of relative receipt paths ("/r/1.pdf"). Full https links are used as they are.
    static var receiptFileBaseURL: String { ServiceUrl.baseurl }

    /// Receipt fee-type chips → `fee_category` of the receipts API ("All" sends no fee_category).
    static let receiptCategories: [(title: String, value: String)] = [
        ("School fee".translated(), "1"),
        ("Transport".translated(), "2"),
        ("Hostel".translated(), "3")
    ]
}

// MARK: - Display models

enum OneViewReportFeeItemStatus {
    case paid, unpaid, notAssigned
}

/// "Total fee" card at the top of the Fee details tab.
struct OneViewReportFeeTotalCard {
    let total: String
    /// "71.43% paid"; "" when the API sends no percentage.
    let badge: String
    /// "₹10,500.00"; shown as "… still due" (or "Fully paid" when nothing is pending).
    let pending: String
    let isFullyPaid: Bool
    let paid: String
    let discount: String
    /// "Collected over time"; nil when no payment has a date.
    let chart: OneViewReportFeeCollectionChart?
    /// "4 payments · latest ₹6,000 on 15 Oct 2026"
    let chartNote: String

    /// The card is shown whenever the API sends amounts, even when they are all ₹0.00.
    var hasValues: Bool { [total, paid, pending, discount].contains { !$0.isEmpty } }
}

/// Step chart of the money collected month by month (OneViewReportFeeCollectionChartView).
struct OneViewReportFeeCollectionChart {
    struct Point {
        /// Months from the start of the first month (1.5 = middle of the second month).
        let position: CGFloat
        /// Total collected up to and including this payment.
        let total: Double
    }
    /// "Jun", "Jul", … one per month slot.
    let months: [String]
    let points: [Point]
    /// Top of the y axis.
    let maxValue: Double
    /// Fee minus discount: the dark line.
    let payable: Double
    /// "Payable ₹40,500"
    let payableText: String
    /// "₹10,500 due"; "" when nothing is pending.
    let dueText: String
    /// y-axis labels from bottom to top ("₹0", "₹14K", "₹28K", "₹42K").
    let axisLabels: [String]
}

/// One card of the "Fee breakdown" carousel.
struct OneViewReportFeeCard {
    /// Position in the API list (used to remember which cards show all payments).
    let index: Int
    let name: String
    let group: String
    let status: OneViewReportFeeItemStatus
    let amount: String
    let paid: String
    let pending: String
    let discount: String
    /// Numbers for the bar.
    let paidValue: Double
    let pendingValue: Double
    let discountValue: Double
    /// Payments shown when the history is open (the first three until "Show all" is tapped).
    let payments: [OneViewReportFeeHistoryItem]
    let paymentCount: Int
    /// "Payment history" opened with its chevron (closed by default).
    let isHistoryOpen: Bool
    /// Every payment shown ("Show all N payments" tapped).
    let isExpanded: Bool
    let carried: [OneViewReportFeeCarryItem]
}

/// One row of "Payment history".
struct OneViewReportFeeHistoryItem {
    let day: String
    /// "JUN"
    let month: String
    let year: String
    /// "₹10,000.00 paid"
    let title: String
    /// "Given ₹… · Discount ₹… · Balance ₹…"
    let meta: String
}

/// One row of "Carried over from last year".
struct OneViewReportFeeCarryItem {
    let name: String
    let group: String
    /// "₹500.00 paid"
    let paid: String
    /// Nothing paid yet (amount missing or 0): the row shows "Not paid yet".
    let isUnpaid: Bool
}

struct OneViewReportFeeDiscountItem {
    let type: String
    /// "Tuition Fee · Term 1 · 15 Jul 2026"
    let meta: String
    /// "₹500.00"
    let amount: String
}

struct OneViewReportFeeReceiptItem {
    let number: String
    let date: String
    let amount: String
    /// nil when no PDF.
    let fileURL: URL?
}

struct OneViewReportFeeOnlineItem {
    let provider: String
    let amount: String
    let receiptNo: String
    let date: String
    let orderId: String
    /// "" when the gateway did not send one.
    let transactionId: String
}

// MARK: - Rows / sections

enum OneViewReportFeeRow {
    case tabs(OneViewReportExamTab)
    case totalFee(OneViewReportFeeTotalCard)
    /// "Fee breakdown" carousel, one card per fee.
    case feeCards([OneViewReportFeeCard])
    case discount(OneViewReportFeeDiscountItem)
    case receiptStats(count: String, total: String)
    /// nil = All.
    case receiptFilter(selected: String?)
    case receipt(OneViewReportFeeReceiptItem)
    case online(OneViewReportFeeOnlineItem)
    case message(title: String, text: String, retry: OneViewReportAPI?)
}

struct OneViewReportFeeSection {
    var header: String?
    var note: String?
    let rows: [OneViewReportFeeRow]
}

// MARK: - Builder

enum OneViewReportFeeBuilder {
    private typealias T = OneViewReportExamText

    /// "15/06/2026" → "15 Jun 2026"
    static func date(_ text: String?) -> String {
        let raw = T.clean(text)
        let input = DateFormatter()
        input.locale = Locale(identifier: "en_US_POSIX")
        input.dateFormat = "dd/MM/yyyy"
        guard let date = input.date(from: raw) else { return raw }
        let output = DateFormatter()
        output.dateFormat = "d MMM yyyy"
        return output.string(from: date)
    }

    private static func money(_ text: String?) -> String {
        T.clean(text).isEmpty ? "—" : T.clean(text)
    }

    /// "15/06/2026" → Date (nil when empty or not DD/MM/YYYY).
    private static func parseDate(_ text: String?) -> Date? {
        let input = DateFormatter()
        input.locale = Locale(identifier: "en_US_POSIX")
        input.dateFormat = "dd/MM/yyyy"
        return input.date(from: T.clean(text))
    }

    /// 6000 → "₹6,000"; keeps the paise only when there are some (6000.5 → "₹6,000.50").
    private static func short(_ value: Double, symbol: String) -> String {
        let text = FeeAmount.format(value, symbol: symbol)
        return text.hasSuffix(".00") ? String(text.dropLast(3)) : text
    }

    /// Axis label: 42000 → "₹42K", 250000 → "₹2.5L".
    private static func compact(_ value: Double, symbol: String) -> String {
        func trimmed(_ v: Double) -> String { v == v.rounded() ? String(Int(v)) : String(format: "%.1f", v) }
        if value >= 100_000 { return symbol + trimmed(value / 100_000) + "L" }
        if value >= 1_000 { return symbol + trimmed(value / 1_000) + "K" }
        return symbol + trimmed(value)
    }

    // MARK: Fee details (API 5)

    static func totalCard(_ data: OneViewReportFeeDetailsData) -> OneViewReportFeeTotalCard {
        let paidPercent = T.clean(data.paid_percentage)
        let pending = T.clean(data.total_pending_amount)
        let symbol = [data.total_fee_amount, data.total_paid_amount].map { FeeAmount.symbol($0) }.first { !$0.isEmpty } ?? ""

        // Payments of every fee, added up per day (one receipt is split across fees).
        var byDay: [Date: Double] = [:]
        var count = 0
        for fee in data.fees ?? [] {
            for payment in fee.paid_details ?? [] {
                guard let day = parseDate(payment.paid_date) else { continue }
                if byDay[day] == nil { count += 1 }
                byDay[day, default: 0] += FeeAmount.value(payment.paid_amount)
            }
        }
        let days = byDay.keys.sorted()
        var note = ""
        if let last = days.last {
            let output = DateFormatter()
            output.dateFormat = "d MMM yyyy"
            note = "\(count) \((count == 1 ? "payment" : "payments").translated()) · \("latest".translated()) "
                + "\(short(byDay[last] ?? 0, symbol: symbol)) \("on".translated()) \(output.string(from: last))"
        }

        return OneViewReportFeeTotalCard(
            total: T.clean(data.total_fee_amount),
            badge: paidPercent.isEmpty ? "" : "\(paidPercent)% \("paid".translated())",
            pending: pending,
            isFullyPaid: !pending.isEmpty && FeeAmount.value(pending) <= 0,
            paid: T.clean(data.total_paid_amount),
            discount: T.clean(data.total_discount_amount),
            chart: chart(data, byDay: byDay, symbol: symbol),
            chartNote: note)
    }

    /// Cumulative payments per month, from the first payment's month to this month
    /// (at most twelve months after the last payment).
    private static func chart(_ data: OneViewReportFeeDetailsData, byDay: [Date: Double], symbol: String) -> OneViewReportFeeCollectionChart? {
        let days = byDay.keys.sorted()
        guard let first = days.first, let last = days.last else { return nil }
        let calendar = Calendar(identifier: .gregorian)
        func monthStart(_ date: Date) -> Date {
            calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? date
        }
        let firstMonth = monthStart(first)
        func monthIndex(_ date: Date) -> Int {
            calendar.dateComponents([.month], from: firstMonth, to: monthStart(date)).month ?? 0
        }

        let totalFee = FeeAmount.value(data.total_fee_amount)
        let discount = FeeAmount.value(data.total_discount_amount)
        let pending = FeeAmount.value(data.total_pending_amount)
        let payable = max(totalFee - discount, 0)

        let lastIndex = monthIndex(last)
        // While money is still due, run the chart up to this month.
        let endIndex = pending > 0 ? min(max(lastIndex, monthIndex(Date())), lastIndex + 12) : lastIndex

        var running = 0.0
        let points: [OneViewReportFeeCollectionChart.Point] = days.map { day in
            running += byDay[day] ?? 0
            let dayOfMonth = CGFloat(calendar.component(.day, from: day) - 1)
            let length = CGFloat(calendar.range(of: .day, in: .month, for: day)?.count ?? 30)
            return .init(position: CGFloat(monthIndex(day)) + dayOfMonth / length, total: running)
        }

        let monthFormatter = DateFormatter()
        monthFormatter.dateFormat = "MMM"
        let months = (0...endIndex).map { offset -> String in
            let date = calendar.date(byAdding: .month, value: offset, to: firstMonth) ?? firstMonth
            return monthFormatter.string(from: date)
        }

        let maxValue = max(totalFee, payable, running, 1)
        return OneViewReportFeeCollectionChart(
            months: months,
            points: points,
            maxValue: maxValue,
            payable: payable,
            payableText: "\("Payable".translated()) \(short(payable, symbol: symbol))",
            dueText: pending > 0 ? "\(short(pending, symbol: symbol)) \("due".translated())" : "",
            axisLabels: (0...3).map { compact(maxValue * Double($0) / 3, symbol: symbol) })
    }

    /// Payments shown in a fee card before "Show all N payments" is tapped.
    static let paymentPreviewCount = 3

    /// One carousel card per fee.
    /// - Parameter openHistory: indexes of the fees whose "Payment history" is open.
    /// - Parameter expanded: indexes of the fees whose payments are all shown.
    static func feeCards(_ data: OneViewReportFeeDetailsData, openHistory: Set<Int> = [],
                         expanded: Set<Int> = []) -> [OneViewReportFeeCard] {
        let monthFormatter = DateFormatter()
        monthFormatter.dateFormat = "MMM"
        return (data.fees ?? []).enumerated().map { index, f in
            let amount = FeeAmount.value(f.amount)
            let notAssigned = amount == 0 || T.clean(f.pending_amount).isEmpty
            let status: OneViewReportFeeItemStatus = notAssigned ? .notAssigned : (T.clean(f.pending_status) == "1" ? .paid : .unpaid)

            let payments = f.paid_details ?? []
            let isExpanded = expanded.contains(index)
            let visible = isExpanded ? payments : Array(payments.prefix(paymentPreviewCount))
            let history = visible.map { p -> OneViewReportFeeHistoryItem in
                let day = parseDate(p.paid_date)
                return OneViewReportFeeHistoryItem(
                    day: day.map { String(Calendar.current.component(.day, from: $0)) } ?? "—",
                    month: day.map { monthFormatter.string(from: $0).uppercased() } ?? "",
                    year: day.map { String(Calendar.current.component(.year, from: $0)) } ?? "",
                    title: "\(money(p.paid_amount)) \("paid".translated())",
                    meta: "\("Given".translated()) \(money(p.amount_given)) · \("Discount".translated()) \(money(p.discount_amount)) · \("Balance".translated()) \(money(p.pending_amount))")
            }

            // Carried-over fees: { fee_name, fee_group_type_name, paid_amount }.
            let carried = (f.carry_over_fee ?? []).compactMap { $0.object.map(FeeRecord.init) }.map { r -> OneViewReportFeeCarryItem in
                let paid = r.text("paid_amount", "student_paid") ?? ""
                return OneViewReportFeeCarryItem(
                    name: r.text("fee_name") ?? "Fee".translated(),
                    group: r.text("fee_group_type_name") ?? "",
                    paid: "\(paid.isEmpty ? "—" : paid) \("paid".translated())",
                    isUnpaid: FeeAmount.value(paid) == 0)
            }

            return OneViewReportFeeCard(
                index: index,
                name: T.clean(f.fee_name).isEmpty ? "Fee".translated() : T.clean(f.fee_name),
                group: T.clean(f.fee_group_type_name),
                status: status,
                amount: money(f.amount), paid: money(f.student_paid),
                pending: money(f.pending_amount), discount: money(f.discount_given),
                paidValue: FeeAmount.value(f.student_paid),
                pendingValue: FeeAmount.value(f.pending_amount),
                discountValue: FeeAmount.value(f.discount_given),
                payments: history,
                paymentCount: payments.count,
                isHistoryOpen: openHistory.contains(index),
                isExpanded: isExpanded,
                carried: carried)
        }
    }

    // MARK: Discounts (API 8)

    /// "2 · ₹1,500.00"
    static func discountSummary(_ data: OneViewReportDiscountsData) -> String {
        let list = data.discounts ?? []
        let count = T.clean(data.count).isEmpty ? "\(list.count)" : T.clean(data.count)
        return "\(count) · \(FeeAmount.sum(list.map { T.clean($0.discount_amount) }))"
    }

    static func discounts(_ data: OneViewReportDiscountsData) -> [OneViewReportFeeDiscountItem] {
        (data.discounts ?? []).map { d in
            OneViewReportFeeDiscountItem(
                type: T.clean(d.discount_type).isEmpty ? "Discount".translated() : T.clean(d.discount_type),
                meta: [T.clean(d.fee_name), T.clean(d.fee_group_type_name), date(d.created_date)].filter { !$0.isEmpty }.joined(separator: " · "),
                amount: money(d.discount_amount))
        }
    }

    // MARK: Receipts (API 6)

    static func receipts(_ data: OneViewReportReceiptsData) -> [OneViewReportFeeReceiptItem] {
        (data.receipts ?? []).map { r in
            OneViewReportFeeReceiptItem(number: T.clean(r.invoice_no).isEmpty ? "—" : T.clean(r.invoice_no),
                                        date: date(r.invoice_date),
                                        amount: money(r.paid_amount),
                                        fileURL: fileURL(r.invoice_path))
        }
    }

    /// Full https link as is; a relative path is put after `OneViewReportFeeConfig.receiptFileBaseURL`.
    static func fileURL(_ path: String?) -> URL? {
        let raw = T.clean(path)
        guard !raw.isEmpty else { return nil }
        if raw.lowercased().hasPrefix("http") { return URL(string: raw) }
        var base = OneViewReportFeeConfig.receiptFileBaseURL
        while base.hasSuffix("/") { base.removeLast() }
        let relative = raw.hasPrefix("/") ? raw : "/\(raw)"
        return URL(string: base + relative)
    }

    // MARK: Online payments (API 7)

    static func onlinePayments(_ data: OneViewReportOnlinePaymentsData) -> [OneViewReportFeeOnlineItem] {
        (data.payments ?? []).map { p in
            let provider = T.clean(p.provider)
            return OneViewReportFeeOnlineItem(
                provider: provider.isEmpty ? "Online".translated() : provider.prefix(1).uppercased() + provider.dropFirst(),
                amount: money(p.receipt_amount),
                receiptNo: T.clean(p.receipt_no).isEmpty ? "—" : T.clean(p.receipt_no),
                date: date(p.receipt_date),
                orderId: T.clean(p.order_id).isEmpty ? "—" : T.clean(p.order_id),
                transactionId: T.clean(p.transaction_id))
        }
    }
}
