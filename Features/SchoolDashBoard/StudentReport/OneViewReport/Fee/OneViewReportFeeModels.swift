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

/// One fee in "Fee breakdown".
struct OneViewReportFeeItemCard {
    let name: String
    let group: String
    let status: OneViewReportFeeItemStatus
    let amount: String
    let paid: String
    let pending: String
    let discount: String
    /// Numbers for the thin bar.
    let paidValue: Double
    let pendingValue: Double
    let discountValue: Double
}

/// One payment under a fee.
struct OneViewReportFeePaymentItem {
    /// "₹10,000.00 paid"
    let title: String
    let date: String
    /// "Given ₹… · Discount ₹… · Balance ₹…"
    let meta: String
}

struct OneViewReportFeeDiscountItem {
    let type: String
    /// "Tuition Fee · Term 1 · 15 Jul 2026"
    let meta: String
    /// "−₹500.00"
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
    case totals(OneViewReportFeeBreakdown)
    case feeItem(OneViewReportFeeItemCard)
    /// `title` ("2 payments") is shown above the first payment of a fee.
    case feePayment(OneViewReportFeePaymentItem, title: String?)
    case feeNote(String)
    /// "Show all N payments" under a fee with more than `paymentPreviewCount` payments.
    case feeShowAll(feeIndex: Int, count: Int, isExpanded: Bool)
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

    // MARK: Fee details (API 5)

    static func totals(_ data: OneViewReportFeeDetailsData) -> OneViewReportFeeBreakdown {
        let paidPercent = T.clean(data.paid_percentage)
        return OneViewReportFeeBreakdown(caption: "Total fee".translated(), total: data.total_fee_amount,
                                         paid: data.total_paid_amount, pending: data.total_pending_amount,
                                         discount: data.total_discount_amount,
                                         badge: paidPercent.isEmpty ? "" : "\(paidPercent)% \("paid".translated())")
    }

    /// One card per fee: the fee, its payments and the carried-over note.
    /// Payments shown under a fee before "Show all N payments" is tapped.
    static let paymentPreviewCount = 3

    /// - Parameter expanded: indexes of the fees whose payments are all shown.
    static func feeCards(_ data: OneViewReportFeeDetailsData, expanded: Set<Int> = []) -> [[OneViewReportFeeRow]] {
        (data.fees ?? []).enumerated().map { index, f in
            let amount = FeeAmount.value(f.amount)
            let notAssigned = amount == 0 || T.clean(f.pending_amount).isEmpty
            let status: OneViewReportFeeItemStatus = notAssigned ? .notAssigned : (T.clean(f.pending_status) == "1" ? .paid : .unpaid)
            var rows: [OneViewReportFeeRow] = [.feeItem(OneViewReportFeeItemCard(
                name: T.clean(f.fee_name).isEmpty ? "Fee".translated() : T.clean(f.fee_name),
                group: T.clean(f.fee_group_type_name),
                status: status,
                amount: money(f.amount), paid: money(f.student_paid),
                pending: money(f.pending_amount), discount: money(f.discount_given),
                paidValue: FeeAmount.value(f.student_paid),
                pendingValue: FeeAmount.value(f.pending_amount),
                discountValue: FeeAmount.value(f.discount_given)))]

            let payments = f.paid_details ?? []
            let title = payments.count == 1 ? "1 \("payment".translated())" : "\(payments.count) \("payments".translated())"
            let isExpanded = expanded.contains(index)
            let visible = isExpanded ? payments : Array(payments.prefix(paymentPreviewCount))
            for (i, p) in visible.enumerated() {
                rows.append(.feePayment(OneViewReportFeePaymentItem(
                    title: "\(money(p.paid_amount)) \("paid".translated())",
                    date: date(p.paid_date),
                    meta: "\("Given".translated()) \(money(p.amount_given)) · \("Discount".translated()) \(money(p.discount_amount)) · \("Balance".translated()) \(money(p.pending_amount))"),
                    title: i == 0 ? title : nil))
            }
            if payments.count > paymentPreviewCount {
                rows.append(.feeShowAll(feeIndex: index, count: payments.count, isExpanded: isExpanded))
            }
            let carried = f.carry_over_fee?.count ?? 0
            if carried > 0 {
                rows.append(.feeNote(carried == 1
                                     ? "1 \("fee carried over from last year".translated())"
                                     : "\(carried) \("fees carried over from last year".translated())"))
            }
            return rows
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
                amount: "−\(money(d.discount_amount))")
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
