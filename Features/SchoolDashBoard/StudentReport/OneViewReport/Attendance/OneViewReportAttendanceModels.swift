//
//  OneViewReportAttendanceModels.swift
//  School Chimes
//
//  One View Report → Attendance: display models built from
//  attendance-percentage (API 12) and leave-requests (API 10). Model.swift has the responses.
//  The term chips come from the terms in attendance-percentage (working-days, API 11, is not used).
//

import UIKit

// MARK: - Attendance %

struct OneViewReportAttendanceHero {
    /// "Whole year" or the term name.
    let caption: String
    let presentText: String
    let absentText: String
    /// 0...100
    let present: Double
}

struct OneViewReportAttendanceTermItem {
    let name: String
    let presentText: String
    let absentText: String
    /// 0...100
    let present: Double
}

// MARK: - Leave requests

enum OneViewReportLeaveStatus {
    case approved, rejected, waiting

    /// API rule: status_id "1" Approved, "2" Rejected, anything else Waiting.
    init(statusId: String?) {
        switch OneViewReportExamText.clean(statusId) {
        case "1": self = .approved
        case "2": self = .rejected
        default: self = .waiting
        }
    }

    var pill: OneViewReportExamPillStyle {
        switch self {
        case .approved: return .pass
        case .rejected: return .fail
        case .waiting: return .waiting
        }
    }

    var defaultTitle: String {
        switch self {
        case .approved: return "Approved".translated()
        case .rejected: return "Rejected".translated()
        case .waiting: return "Waiting".translated()
        }
    }
}

struct OneViewReportLeaveItem {
    let reason: String
    let status: OneViewReportLeaveStatus
    let statusText: String
    /// "2–3 Jul 2026"
    let dates: String
    /// "2 days · Applied 1 Jul 2026"
    let detail: String
}

struct OneViewReportLeaveStats {
    let requests: String
    let daysAsked: String
    let waiting: String
}

// MARK: - Rows / sections

enum OneViewReportAttendanceRow {
    /// "All terms" + each term; `selected` nil = All terms.
    case termChips(terms: [String], selected: String?)
    case hero(OneViewReportAttendanceHero)
    case cardTitle(String)
    case term(OneViewReportAttendanceTermItem)
    case leaveStats(OneViewReportLeaveStats)
    case leave(OneViewReportLeaveItem)
    /// Empty / error card. `retry` set = tap to load that API again.
    case message(title: String, text: String, retry: OneViewReportAPI?)
}

struct OneViewReportAttendanceSection {
    /// Small uppercase title above the card, with an optional note on the right ("2 requests").
    var header: String?
    var headerNote: String?
    let rows: [OneViewReportAttendanceRow]
}

// MARK: - Builder

enum OneViewReportAttendanceBuilder {
    private typealias T = OneViewReportExamText

    /// Chips, hero card for the selected term (or whole year) and the "By term" card.
    static func attendanceSections(_ data: OneViewReportAttendancePercentageData, selectedTerm: String?) -> [OneViewReportAttendanceSection] {
        let terms = (data.terms ?? []).filter { !T.clean($0.name).isEmpty }
        var sections: [OneViewReportAttendanceSection] = []
        if !terms.isEmpty {
            sections.append(OneViewReportAttendanceSection(rows: [.termChips(terms: terms.map { T.clean($0.name) }, selected: selectedTerm)]))
        }

        let picked = selectedTerm.flatMap { name in terms.first { T.clean($0.name) == name } }
        let present = picked?.present_percentage ?? data.overall?.present_percentage
        let absent = picked?.absent_percentage ?? data.overall?.absent_percentage
        guard !T.clean(present).isEmpty || !T.clean(absent).isEmpty else {
            sections.append(OneViewReportAttendanceSection(rows: [.message(title: "Attendance".translated(),
                                                                           text: "No attendance marked yet.".translated(), retry: nil)]))
            return sections
        }
        sections.append(OneViewReportAttendanceSection(rows: [.hero(OneViewReportAttendanceHero(
            caption: picked.map { T.clean($0.name) } ?? "Whole year".translated(),
            presentText: T.percent(present),
            absentText: T.percent(absent),
            present: T.number(present) ?? 0))]))

        if !terms.isEmpty {
            var rows: [OneViewReportAttendanceRow] = [.cardTitle("By term".translated())]
            rows += terms.map { t in
                .term(OneViewReportAttendanceTermItem(name: T.clean(t.name),
                                                      presentText: T.percent(t.present_percentage),
                                                      absentText: "\("Absent".translated()) \(T.percent(t.absent_percentage))",
                                                      present: T.number(t.present_percentage) ?? 0))
            }
            sections.append(OneViewReportAttendanceSection(rows: rows))
        }
        return sections
    }

    /// Leave summary tiles and one card per request (newest first, as the API sends them).
    static func leaveSections(_ data: OneViewReportLeaveRequestsData) -> [OneViewReportAttendanceSection] {
        let requests = data.leave_requests ?? []
        let count = T.clean(data.count).isEmpty ? requests.count : Int(T.number(data.count) ?? Double(requests.count))
        let items = requests.map(item)
        let days = requests.reduce(0.0) { $0 + (T.number($1.no_of_days) ?? 0) }
        let note = count == 1 ? "1 \("request".translated())" : "\(count) \("requests".translated())"

        var sections = [OneViewReportAttendanceSection(
            header: "Leave requests".translated(), headerNote: note,
            rows: [.leaveStats(OneViewReportLeaveStats(requests: "\(count)",
                                                       daysAsked: days.oneViewReportText,
                                                       waiting: "\(items.filter { $0.status == .waiting }.count)"))])]
        if items.isEmpty {
            sections.append(OneViewReportAttendanceSection(rows: [.message(title: "Leave requests".translated(), text: "No leave requests this year.".translated(), retry: nil)]))
        } else {
            sections += items.map { OneViewReportAttendanceSection(rows: [.leave($0)]) }
        }
        return sections
    }

    private static func item(_ l: OneViewReportLeaveRequest) -> OneViewReportLeaveItem {
        let status = OneViewReportLeaveStatus(statusId: l.status_id)
        let days = T.clean(l.no_of_days)
        let daysText = days.isEmpty ? "" : (days == "1" ? "1 \("day".translated())" : "\(days) \("days".translated())")
        let applied = format(l.applied_on)
        let detail = [daysText, applied.isEmpty ? "" : "\("Applied".translated()) \(applied)"].filter { !$0.isEmpty }.joined(separator: " · ")
        let reason = T.clean(l.reason)
        return OneViewReportLeaveItem(reason: reason.isEmpty ? "Leave".translated() : reason,
                                      status: status,
                                      statusText: T.clean(l.status).isEmpty ? status.defaultTitle : T.clean(l.status),
                                      dates: range(l.from_date, l.to_date),
                                      detail: detail)
    }

    // MARK: Dates (API sends DD/MM/YYYY)

    private static func date(_ text: String?) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter.date(from: T.clean(text))
    }

    /// "01/08/2026" → "1 Aug 2026"
    private static func format(_ text: String?) -> String {
        guard let d = date(text) else { return T.clean(text) }
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy"
        return formatter.string(from: d)
    }

    /// Same day → "2 Aug 2026"; same month → "2–3 Jul 2026"; else "30 Jun 2026 – 2 Jul 2026".
    private static func range(_ from: String?, _ to: String?) -> String {
        guard let start = date(from) else { return format(from) }
        guard let end = date(to), end != start else { return format(from) }
        let calendar = Calendar(identifier: .gregorian)
        let sameMonth = calendar.isDate(start, equalTo: end, toGranularity: .month)
        if sameMonth {
            return "\(calendar.component(.day, from: start))–\(format(to))"
        }
        return "\(format(from)) – \(format(to))"
    }
}
