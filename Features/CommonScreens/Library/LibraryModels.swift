//
//  LibraryModels.swift
//  School Chimes
//
//  Models for the Library module.
//  Source of truth: https://apiv8.schoolchimes.net/lms/api-docs/#/Library
//
//  Endpoints covered:
//    GET lms/api/library/issued-book-list-staff
//    GET lms/api/library/issued-book-list-students
//    GET lms/api/library/book-reports/transaction-history
//    GET lms/api/library/book-reports/fine-amount-report
//    GET lms/api/library-payment-details
//
//  school_id / staff_id / child_id are all taken from the token, so none of
//  them are sent as parameters.
//

import Foundation

// MARK: - Issued books

/// Response of both `issued-book-list-staff` and `issued-book-list-students`.
struct LibraryIssuedBooksResponse: Codable {
    let status: Bool?
    let message: String?
    let data: [LibraryMember]?
}

/// One staff member or student with the books currently issued to them.
/// The staff and student endpoints return the same shape apart from the
/// identity fields, so a single model covers both.
struct LibraryMember: Codable {
    // Staff endpoint
    let staff_id: String?
    let empid: String?
    let staff_name: String?
    // Student endpoint
    let student_id: String?
    let admission_no: String?
    let student_name: String?
    // Common
    let class_name: String?
    let section_name: String?
    let no_of_books: Int?
    let book_details: [LibraryBook]?

    /// Staff name or student name, whichever the endpoint filled in.
    /// Both keys are always present — the unused one carries "--" — so this
    /// picks the first that still has content after cleaning rather than the
    /// first that is merely non-nil.
    var displayName: String {
        let name = [student_name, staff_name]
            .compactMap { $0?.libraryCleaned }
            .first { !$0.isEmpty }
        return name ?? "--"
    }

    /// Admission number for a student, employee id for a staff member.
    var displayIdentifier: String {
        [admission_no, empid]
            .compactMap { $0?.libraryCleaned }
            .first { !$0.isEmpty } ?? ""
    }

    /// "PrKG - Butterfly", or just the class when there is no section.
    var displayClassSection: String {
        let parts = [class_name?.libraryCleaned, section_name?.libraryCleaned]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
        return parts.joined(separator: " - ")
    }

    var books: [LibraryBook] { book_details ?? [] }

    /// Prefers the API count and falls back to the number of rows received.
    var bookCount: Int { no_of_books ?? books.count }
}

/// A single book copy issued to a member.
struct LibraryBook: Codable {
    let book_name: String?
    let book_id: String?
    let book_ref: String?
    /// Return validity date, `dd-MM-yyyy`.
    let validity_date: String?
    /// Issue date, `dd-MM-yyyy`.
    let issued_on: String?
    /// Days remaining until the due date. Negative once it is overdue.
    let due_days: Int?
    let category_name: String?
    let author: String?
    let publisher: String?
    let shelf_number: String?
    let edition: String?
    let book_cost: String?
    let classification: String?
    let language_name: String?

    var displayName: String {
        let name = (book_name ?? "").libraryCleaned
        return name.isEmpty ? "--" : name
    }
}

// MARK: - Transaction history report

struct LibraryTransactionResponse: Codable {
    let status: Bool?
    let message: String?
    let data: [LibraryTransaction]?
}

/// One book copy with its issue / return / renew history.
struct LibraryTransaction: Codable {
    let issue_id: String?
    let book_id: String?
    let book_no: String?
    let book_name: String?
    let author: String?
    let barcode_number: String?
    let created_on: String?
    let adm_no_emp_id: String?
    let issued_to: String?
    /// "Student", "Staff" or "".
    let issued_to_type: String?
    let student_name: String?
    let class_name: String?
    let section_name: String?
    let issued_on: String?
    let due_date: String?
    let return_date: String?
    let renew_date: String?
    /// "Lost", "Returned", "Renewed" or "--".
    let status: String?
    let remarks: String?

    var displayBookName: String {
        let name = (book_name ?? "").libraryCleaned
        return name.isEmpty ? "--" : name
    }

    var displayIssuedTo: String {
        let name = (issued_to ?? student_name ?? "").libraryCleaned
        return name.isEmpty ? "--" : name
    }

    /// "PrKG - Butterfly". Only filled by the API for student rows.
    var displayClassSection: String {
        let parts = [class_name?.libraryCleaned, section_name?.libraryCleaned]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
        return parts.joined(separator: " - ")
    }
}

/// `date_filter_type` values accepted by the transaction history report.
enum LibraryDateFilterType: String, CaseIterable {
    /// Filter by book created date (API default).
    case created
    /// Filter by issue date.
    case issue

    /// Plain-language tab titles — "created" / "issue" are backend terms that
    /// do not tell the user which date is being filtered.
    var title: String {
        switch self {
        case .created: return "Book Added".translated()
        case .issue:   return "Book Issued".translated()
        }
    }
}

// MARK: - Fine amount report

struct LibraryFineResponse: Codable {
    let status: Bool?
    let message: String?
    let data: [LibraryFine]?
}

/// One fine / discount record. Only records carrying a fine or a discount are
/// returned by the API.
struct LibraryFine: Codable {
    /// Library payment id — passed as `id` to `library-payment-details`.
    let closure_id: String?
    let receipt_id: String?
    let student_id: String?
    let staff_id: String?
    let adm_no_emp_id: String?
    let student_name: String?
    let staff_name: String?
    let class_name: String?
    let section_name: String?
    let book_no: String?
    let book_name: String?
    let barcode_number: String?
    let paid_date: String?
    /// Already formatted in the country's currency, e.g. "₹1,000.00".
    let fine_amount: String?
    /// Already formatted in the country's currency.
    let discount_amount: String?

    /// A fine row always carries both name keys, with "--" in the unused one,
    /// so pick the first that still has content after cleaning.
    var displayName: String {
        let name = [student_name, staff_name]
            .compactMap { $0?.libraryCleaned }
            .first { !$0.isEmpty }
        return name ?? "--"
    }

    var displayBookName: String {
        let name = (book_name ?? "").libraryCleaned
        return name.isEmpty ? "--" : name
    }

    var displayClassSection: String {
        let parts = [class_name?.libraryCleaned, section_name?.libraryCleaned]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
        return parts.joined(separator: " - ")
    }

    /// A receipt can only be generated when the API returned a usable payment id.
    var canGenerateReceipt: Bool {
        guard let id = Int(closure_id ?? "") else { return false }
        return id > 0
    }
}

// MARK: - Payment receipt

/// `data` carries the generated receipt PDF urls.
struct LibraryPaymentDetailsResponse: Codable {
    let status: Bool?
    let message: String?
    let data: [String]?
}

// MARK: - Audience

/// Which population the Library screens are showing. It is fixed by the login
/// rather than chosen in the UI: the school side always shows staff, the parent
/// side always shows the child. The matching token decides what the API returns.
enum LibraryAudience {
    case students
    case staff

    var tileTitle: String {
        switch self {
        case .students: return "Students".translated()
        case .staff:    return "Staff".translated()
        }
    }

    /// "2 students" / "1 staff member"
    func memberCountText(_ count: Int) -> String {
        switch self {
        case .students:
            return String(format: count == 1 ? "%d student".translated() : "%d students".translated(), count)
        case .staff:
            return String(format: count == 1 ? "%d staff member".translated() : "%d staff members".translated(), count)
        }
    }

    var searchPlaceholder: String {
        switch self {
        case .students: return "Search name, admission no. or book".translated()
        case .staff:    return "Search name, employee ID or book".translated()
        }
    }

    var iconName: String {
        switch self {
        case .students: return "graduationcap.fill"
        case .staff:    return "briefcase.fill"
        }
    }

    /// Caption used for the identifier on the borrower detail page.
    var identifierCaption: String {
        switch self {
        case .students: return "Admission no.".translated()
        case .staff:    return "Emp. ID".translated()
        }
    }

    /// Chip shown next to the borrower's name.
    var roleTitle: String {
        switch self {
        case .students: return "Student".translated()
        case .staff:    return "Staff".translated()
        }
    }
}

// MARK: - Dates

/// The Library APIs send dates as `dd-MM-yyyy`; the UI shows `11 Jul 2026`.
enum LibraryDate {

    static let apiFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "dd-MM-yyyy"
        return formatter
    }()

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "d MMM yyyy"
        return formatter
    }()

    static func date(from text: String?) -> Date? {
        let cleaned = (text ?? "").libraryCleaned
        guard !cleaned.isEmpty else { return nil }
        return apiFormatter.date(from: cleaned)
    }

    /// `11 Jul 2026`. Unparseable values are shown as sent, empty ones as a dash.
    static func display(_ text: String?) -> String {
        let cleaned = (text ?? "").libraryCleaned
        guard !cleaned.isEmpty else { return "—" }
        guard let date = apiFormatter.date(from: cleaned) else { return cleaned }
        return dayFormatter.string(from: date)
    }

    private static let monthFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()

    /// `JUNE 2026` — the section titles of the transaction report.
    static func monthTitle(year: Int, month: Int) -> String {
        var components = DateComponents()
        components.year = year
        components.month = month
        guard let date = Calendar.current.date(from: components) else { return "" }
        return monthFormatter.string(from: date).uppercased()
    }
}

// MARK: - Due state

/// How urgent a loan is, derived from `due_days`.
enum LibraryDueState {
    case overdue(days: Int)
    /// Due today or within the next week.
    case dueSoon(days: Int)
    case onLoan(days: Int)
    case unknown

    /// Books due within this many days count as urgent.
    static let soonThreshold = 7

    static func make(from dueDays: Int?) -> LibraryDueState {
        guard let dueDays else { return .unknown }
        if dueDays < 0 { return .overdue(days: -dueDays) }
        if dueDays <= soonThreshold { return .dueSoon(days: dueDays) }
        return .onLoan(days: dueDays)
    }

    var isOverdue: Bool { if case .overdue = self { return true }; return false }
    var isDueSoon: Bool { if case .dueSoon = self { return true }; return false }

    var text: String {
        switch self {
        case .overdue(let days):
            return String(format: "Overdue · %d days".translated(), days)
        case .dueSoon(let days):
            return days == 0 ? "Due today".translated()
                             : String(format: "Due in %d days".translated(), days)
        case .onLoan(let days):
            return String(format: "%d days left".translated(), days)
        case .unknown:
            return ""
        }
    }

    /// Only the urgent states get a coloured pill; calm ones stay plain text.
    var isHighlighted: Bool {
        switch self {
        case .overdue, .dueSoon: return true
        case .onLoan, .unknown:  return false
        }
    }
}

extension LibraryBook {
    var dueState: LibraryDueState { .make(from: due_days) }
}

extension LibraryMember {
    var overdueCount: Int { books.filter { $0.dueState.isOverdue }.count }
    var dueSoonCount: Int { books.filter { $0.dueState.isDueSoon }.count }

    /// Smallest `due_days` across the member's books — used to sort the most
    /// urgent borrowers to the top.
    var mostUrgentDueDays: Int {
        books.compactMap { $0.due_days }.min() ?? Int.max
    }
}

extension Array where Element == LibraryMember {
    var totalBooks: Int { reduce(0) { $0 + $1.books.count } }
    var overdueBooks: Int { reduce(0) { $0 + $1.overdueCount } }
    var dueSoonBooks: Int { reduce(0) { $0 + $1.dueSoonCount } }
}

// MARK: - Transaction status

/// The values the API puts in `status`. Nothing here is derived on the device —
/// the row is shown with whatever the server sent, and anything outside this
/// list (including the "--" placeholder) falls into `.others`.
enum LibraryTransactionStatus: String, CaseIterable {
    case lost
    case renewed
    case returned
    case scrapped
    case others

    /// Matches the API spelling, case-insensitively.
    init(apiValue: String?) {
        switch (apiValue ?? "").libraryCleaned.lowercased() {
        case "lost":      self = .lost
        case "renewed":   self = .renewed
        case "returned":  self = .returned
        case "scrapped":  self = .scrapped
        default:          self = .others
        }
    }

    var title: String {
        switch self {
        case .lost:      return "Lost".translated()
        case .renewed:   return "Renewed".translated()
        case .returned:  return "Returned".translated()
        case .scrapped:  return "Scrapped".translated()
        case .others:    return "Others".translated()
        }
    }
}

extension LibraryTransaction {

    var issuedDate: Date? { LibraryDate.date(from: issued_on) }

    /// Straight from the API — no due-date maths, no invented states.
    var statusKind: LibraryTransactionStatus { LibraryTransactionStatus(apiValue: status) }

    /// Everything the search box looks through.
    var searchableText: String {
        [displayBookName,
         (book_no ?? "").libraryCleaned,
         (barcode_number ?? "").libraryCleaned,
         displayIssuedTo,
         (adm_no_emp_id ?? "").libraryCleaned]
            .joined(separator: " ")
            .lowercased()
    }
}

/// Transactions bucketed by the month they were issued in.
struct LibraryTransactionGroup {
    let title: String
    let transactions: [LibraryTransaction]
}

extension Array where Element == LibraryTransaction {

    /// Newest month first, newest transaction first inside each month.
    /// Rows with an unreadable issue date are collected at the end.
    func groupedByIssuedMonth() -> [LibraryTransactionGroup] {
        let calendar = Calendar.current
        var buckets: [DateComponents: [LibraryTransaction]] = [:]
        var undated: [LibraryTransaction] = []

        for item in self {
            guard let date = item.issuedDate else { undated.append(item); continue }
            let key = calendar.dateComponents([.year, .month], from: date)
            buckets[key, default: []].append(item)
        }

        var groups = buckets
            .sorted { lhs, rhs in
                (lhs.key.year ?? 0, lhs.key.month ?? 0) > (rhs.key.year ?? 0, rhs.key.month ?? 0)
            }
            .map { key, items in
                LibraryTransactionGroup(
                    title: LibraryDate.monthTitle(year: key.year ?? 0, month: key.month ?? 0),
                    transactions: items.sorted { ($0.issuedDate ?? .distantPast) > ($1.issuedDate ?? .distantPast) }
                )
            }

        if !undated.isEmpty {
            groups.append(LibraryTransactionGroup(title: "Undated".translated(), transactions: undated))
        }
        return groups
    }
}

// MARK: - Fine totals

extension LibraryFine {

    /// Everything the search box looks through.
    var searchableText: String {
        [displayName,
         displayBookName,
         (book_no ?? "").libraryCleaned,
         (adm_no_emp_id ?? "").libraryCleaned,
         (barcode_number ?? "").libraryCleaned]
            .joined(separator: " ")
            .lowercased()
    }

    var fineValue: Double { LibraryCurrency.value(fine_amount) }
    var discountValue: Double { LibraryCurrency.value(discount_amount) }
    /// What the member actually paid.
    var paidValue: Double { max(fineValue - discountValue, 0) }
}

/// The API returns amounts pre-formatted ("₹1,000.00"), so totals have to be
/// parsed back out and re-formatted with the same symbol.
enum LibraryCurrency {

    static func value(_ text: String?) -> Double {
        let cleaned = (text ?? "").libraryCleaned.filter { $0.isNumber || $0 == "." }
        return Double(cleaned) ?? 0
    }

    /// Leading non-numeric characters of the first usable amount, e.g. "₹".
    static func symbol(in texts: [String?]) -> String {
        for text in texts {
            let cleaned = (text ?? "").libraryCleaned
            guard !cleaned.isEmpty else { continue }
            let prefix = cleaned.prefix { !$0.isNumber && $0 != "." && $0 != "," && !$0.isWhitespace }
            if !prefix.isEmpty { return String(prefix) }
        }
        return ""
    }

    private static let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    static func format(_ value: Double, symbol: String) -> String {
        symbol + (formatter.string(from: NSNumber(value: value)) ?? "0.00")
    }
}

// MARK: - Helpers

extension String {
    /// The Library APIs use "--" for "no value". This turns those into "" so the
    /// UI can hide the field instead of printing dashes everywhere.
    var libraryCleaned: String {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed == "--" ? "" : trimmed
    }
}
