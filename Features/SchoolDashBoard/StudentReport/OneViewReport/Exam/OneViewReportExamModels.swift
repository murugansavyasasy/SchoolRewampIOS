//
//  OneViewReportExamModels.swift
//  School Chimes
//
//  One View Report → Exam: display models for the Exam page (Overview / Subjects tabs)
//  and the Exam detail page, built from exam-analytics (OneViewReportExamAnalyticsData in Model.swift).
//
//  Each card is one table section: its first row rounds the top corners and its last row
//  the bottom ones (see OneViewReportCardView). Single-row cards draw their own card.
//

import UIKit

// MARK: - Colours

enum OneViewReportExamColor {
    static let ink = UIColor(feeHex: "0F1E33")
    static let muted = UIColor(feeHex: "5B677B")
    static let secondary = UIColor(feeHex: "45526A")
    static let divider = UIColor(feeHex: "EEF1F5")
    static let axis = UIColor(feeHex: "C9D1DC")
    static let brand = UIColor(feeHex: "377DF4")
    static let older = UIColor(feeHex: "84B9F3")
    static let track = UIColor(feeHex: "E8F1FF")
    static let classAverage = UIColor(feeHex: "F47230")
    static let classHighest = UIColor(feeHex: "00B894")
    static let segmentTrack = UIColor(feeHex: "E6EAF0")
    static let readout = UIColor(feeHex: "F7F8FA")
    static let pass = UIColor(feeHex: "146C3A")
    static let fail = UIColor(feeHex: "B42318")
}

// MARK: - Pills

enum OneViewReportExamPillStyle {
    case grade, rank, pass, fail, up, steady, down, warning, waiting, due

    var colors: (text: UIColor, background: UIColor) {
        switch self {
        case .grade: return (UIColor(feeHex: "305EB7"), UIColor(feeHex: "E8F1FF"))
        case .rank, .steady: return (UIColor(feeHex: "45526A"), UIColor(feeHex: "EEF1F5"))
        case .pass, .up: return (UIColor(feeHex: "146C3A"), UIColor(feeHex: "E3F5EA"))
        case .fail, .down, .due: return (UIColor(feeHex: "B42318"), UIColor(feeHex: "FDE8E8"))
        case .warning: return (UIColor(feeHex: "AA4600"), UIColor(feeHex: "FFEBDE"))
        case .waiting: return (UIColor(feeHex: "8A5300"), UIColor(feeHex: "FEF3DA"))
        }
    }

    /// SF Symbol shown before the text.
    var symbol: String? {
        switch self {
        case .pass: return "checkmark"
        case .fail: return "xmark"
        case .up: return "arrow.up"
        case .steady: return "arrow.right"
        case .down: return "arrow.down"
        case .warning: return "exclamationmark"
        case .waiting: return "clock"
        case .due: return "exclamationmark.circle"
        case .grade, .rank: return nil
        }
    }
}

extension StudentFeePillLabel {
    /// Rounded coloured pill ("A+", "Rank 1 of 43", "✓ Pass", "↑ +7 pts").
    func applyExamPill(_ style: OneViewReportExamPillStyle, text: String, fontSize: CGFloat = 12) {
        let colors = style.colors
        let font = UIFont.systemFont(ofSize: fontSize, weight: style == .grade ? .bold : .semibold)
        let result = NSMutableAttributedString()
        if let symbol = style.symbol,
           let image = UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: fontSize - 2, weight: .bold))?
            .withTintColor(colors.text, renderingMode: .alwaysOriginal) {
            let attachment = NSTextAttachment(image: image)
            attachment.bounds = CGRect(x: 0, y: -1, width: image.size.width, height: image.size.height)
            result.append(NSAttributedString(attachment: attachment))
            result.append(NSAttributedString(string: " "))
        }
        result.append(NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: colors.text]))
        attributedText = result
        backgroundColor = colors.background
        inset = UIEdgeInsets(top: 3, left: 10, bottom: 3, right: 10)
        layer.cornerRadius = (font.lineHeight + 6) / 2
        clipsToBounds = true
        // A pill is always as wide as its text: next to a label in a row, the label takes the extra
        // space (otherwise equal hugging priorities let Auto Layout stretch the pill across the row).
        setContentHuggingPriority(.required, for: .horizontal)
        setContentCompressionResistancePriority(.required, for: .horizontal)
        invalidateIntrinsicContentSize()
    }
}

// MARK: - Small helpers

enum OneViewReportExamText {
    /// Trimmed text, "" when missing.
    static func clean(_ value: String?) -> String {
        value?.trimmingCharacters(in: .whitespaces) ?? ""
    }

    /// "98" → "98%", "" → "—"
    static func percent(_ value: String?) -> String {
        let v = clean(value)
        return v.isEmpty ? "—" : "\(v)%"
    }

    /// "7" → "+7", "-3" → "−3", "0" → "0"
    static func signed(_ value: String?) -> String {
        let v = clean(value)
        guard let n = Double(v) else { return v.isEmpty ? "—" : v }
        let magnitude = v.hasPrefix("-") ? String(v.dropFirst()) : v
        return n > 0 ? "+\(magnitude)" : (n < 0 ? "−\(magnitude)" : magnitude)
    }

    /// Number for charts; nil when empty.
    static func number(_ value: String?) -> Double? {
        let v = clean(value)
        return v.isEmpty ? nil : Double(v)
    }
}

enum OneViewReportExamOutcome {
    case pass, fail, other(String), none

    /// "PASS" / "P" → pass, "FAIL" / "F" → fail.
    init(_ raw: String?) {
        let v = OneViewReportExamText.clean(raw)
        switch v.uppercased() {
        case "PASS", "P": self = .pass
        case "FAIL", "F": self = .fail
        case "": self = .none
        default: self = .other(v)
        }
    }

    var title: String {
        switch self {
        case .pass: return "Pass".translated()
        case .fail: return "Fail".translated()
        case .other(let text): return text
        case .none: return "—"
        }
    }
}

enum OneViewReportExamTrend {
    case up, steady, down

    init(_ raw: String?) {
        switch OneViewReportExamText.clean(raw).lowercased() {
        case "up", "improving": self = .up
        case "down", "declining": self = .down
        default: self = .steady
        }
    }

    var title: String {
        switch self {
        case .up: return "Improving".translated()
        case .steady: return "Steady".translated()
        case .down: return "Declining".translated()
        }
    }

    var pill: OneViewReportExamPillStyle {
        switch self {
        case .up: return .up
        case .steady: return .steady
        case .down: return .down
        }
    }
}

enum OneViewReportExamTab: Int {
    case overview, subjects
}

// MARK: - Card contents

struct OneViewReportExamLatest {
    let caption: String
    let term: String
    let percent: String
    let grade: String
    let outcome: OneViewReportExamOutcome
    let line: String
}

struct OneViewReportExamStats {
    let average: String
    let averageNote: String
    let bestRank: String
    let bestRankNote: String
    let vsClass: String
    let vsClassNote: String
    let trend: OneViewReportExamTrend
    let trendNote: String
}

struct OneViewReportExamTrendChart {
    let labels: [String]
    /// Term of each label, "" when unknown.
    let terms: [String]
    let you: [Double?]
    let classAverage: [Double?]
    let classHighest: [Double?]
}

/// Exam or term card in the Overview tab.
struct OneViewReportExamCard {
    let name: String
    let subtitle: String
    let percent: String
    let grade: String
    let rank: String
    let outcome: OneViewReportExamOutcome
    let line: String
    /// The exam to open on tap; nil for term cards.
    let exam: OneViewReportExamResult?
}

enum OneViewReportExamRankBadge {
    case number(String)
    case warning
}

struct OneViewReportExamRankItem {
    let badge: OneViewReportExamRankBadge
    let name: String
    let value: String
}

struct OneViewReportExamBarItem {
    let name: String
    let older: Double?
    let latest: Double?
    let latestLabel: String
}

struct OneViewReportExamAnalysisItem {
    let name: String
    let trend: OneViewReportExamTrend
    let trendText: String
    let average: String
    let detail: String
    let meta: String
}

struct OneViewReportExamResultSummary {
    let percent: String
    let grade: String
    let outcome: OneViewReportExamOutcome
    let marksLine: String
    let rank: String
    let classSize: String
    let classAverage: String
    let classHighest: String
}

struct OneViewReportExamCompareItem {
    let name: String
    let youText: String
    let you: Double?
    let classAverage: Double?
    let classHighest: Double?
    let note: String
}

enum OneViewReportExamMarksStyle {
    case header, row, total
}

struct OneViewReportExamMarksItem {
    let subject: String
    let marks: String
    let percent: String
    let grade: String
    let outcome: OneViewReportExamOutcome
    let style: OneViewReportExamMarksStyle
}

/// One legend entry under a card title.
struct OneViewReportExamLegend {
    enum Shape { case line, square, marker }
    let color: UIColor
    let title: String
    let shape: Shape
}

// MARK: - Rows / sections

enum OneViewReportExamRow {
    case segment(OneViewReportExamTab)
    case latest(OneViewReportExamLatest)
    case stats(OneViewReportExamStats)
    case trend(OneViewReportExamTrendChart)
    case examCard(OneViewReportExamCard)
    /// Card title. `showsDivider` draws a line above (a new part inside the same card).
    case cardTitle(title: String, subtitle: String, legend: [OneViewReportExamLegend], showsDivider: Bool)
    case rank(OneViewReportExamRankItem)
    case trendChips(improving: [String], declining: [String])
    case bar(OneViewReportExamBarItem)
    case analysis(OneViewReportExamAnalysisItem)
    case result(OneViewReportExamResultSummary)
    case compare(OneViewReportExamCompareItem)
    case marks(OneViewReportExamMarksItem)
    case message(title: String, text: String, canRetry: Bool)

    /// Rows drawn as part of a multi-row card (the others draw a complete card themselves).
    var isCardSegment: Bool {
        switch self {
        case .cardTitle, .rank, .trendChips, .bar, .analysis, .compare, .marks: return true
        default: return false
        }
    }
}

struct OneViewReportExamSection {
    /// Small uppercase title above the card ("EXAMS").
    var header: String?
    let rows: [OneViewReportExamRow]
}

// MARK: - Builder

struct OneViewReportExamBuilder {
    let data: OneViewReportExamAnalyticsData

    private typealias T = OneViewReportExamText

    var exams: [OneViewReportExamResult] { data.exams ?? [] }
    var hasExams: Bool { !exams.isEmpty }

    // MARK: Overview tab

    func overviewSections() -> [OneViewReportExamSection] {
        var sections: [OneViewReportExamSection] = [OneViewReportExamSection(rows: [.segment(.overview)])]
        guard let latest = exams.last else {
            sections.append(OneViewReportExamSection(rows: [.message(title: "Exam".translated(), text: "No exam results for this year yet.".translated(), canRetry: false)]))
            return sections
        }
        let s = data.summary

        sections.append(OneViewReportExamSection(rows: [.latest(latestCard(latest, summary: s))]))
        sections.append(OneViewReportExamSection(rows: [.stats(stats(summary: s))]))
        let chart = trendChart()
        if !chart.labels.isEmpty {
            sections.append(OneViewReportExamSection(rows: [.trend(chart)]))
        }

        for (index, exam) in exams.reversed().enumerated() {
            sections.append(OneViewReportExamSection(header: index == 0 ? "Exams".translated() : nil,
                                                     rows: [.examCard(card(exam))]))
        }
        for (index, term) in (data.terms ?? []).enumerated() {
            sections.append(OneViewReportExamSection(header: index == 0 ? "Terms".translated() : nil,
                                                     rows: [.examCard(card(term))]))
        }
        return sections
    }

    private func latestCard(_ latest: OneViewReportExamResult, summary s: OneViewReportExamSummary?) -> OneViewReportExamLatest {
        let name = T.clean(s?.latest_exam_name).isEmpty ? T.clean(latest.exam_name) : T.clean(s?.latest_exam_name)
        let percent = T.clean(s?.latest_percentage).isEmpty ? latest.percentage : s?.latest_percentage
        let grade = T.clean(s?.latest_grade).isEmpty ? T.clean(latest.grade) : T.clean(s?.latest_grade)
        let classAverage = T.clean(s?.latest_class_average).isEmpty ? latest.class_average : s?.latest_class_average
        var parts: [String] = []
        if !T.clean(latest.rank).isEmpty {
            parts.append("\("Rank".translated()) \(T.clean(latest.rank)) \("of".translated()) \(T.clean(latest.rank_out_of))")
        }
        parts.append("\("Class average".translated()) \(T.percent(classAverage))")
        return OneViewReportExamLatest(caption: "\("Latest exam".translated()) · \(name)",
                                       term: T.clean(latest.term_name),
                                       percent: T.percent(percent),
                                       grade: grade,
                                       outcome: OneViewReportExamOutcome(latest.result),
                                       line: parts.joined(separator: " · "))
    }

    private func stats(summary s: OneViewReportExamSummary?) -> OneViewReportExamStats {
        let bestRank = T.clean(s?.best_rank)
        let vs = T.number(s?.vs_class_average) ?? 0
        let firstExam = T.clean(exams.first?.exam_name)
        var averageNote = "\("across".translated()) \(T.clean(s?.exams_taken).isEmpty ? "\(exams.count)" : T.clean(s?.exams_taken)) \("exams".translated())"
        if !T.clean(s?.passed).isEmpty { averageNote += " · \(T.clean(s?.passed)) \("passed".translated())" }

        return OneViewReportExamStats(
            average: T.percent(s?.average_percentage),
            averageNote: averageNote,
            bestRank: bestRank.isEmpty ? "—" : "\(bestRank) \("of".translated()) \(T.clean(s?.best_rank_out_of))",
            bestRankNote: bestRank.isEmpty ? "No rank yet".translated() : "\("in".translated()) \(T.clean(s?.best_rank_exam_name))",
            vsClass: T.signed(s?.vs_class_average),
            vsClassNote: (vs < 0 ? "points behind, on average" : "points ahead, on average").translated(),
            trend: OneViewReportExamTrend(s?.trend),
            trendNote: firstExam.isEmpty ? "" : "\(T.signed(s?.trend_delta)) \("pts since".translated()) \(firstExam)")
    }

    /// Score trend: from charts.exam_trend, or from the exams list when the chart is missing.
    func trendChart() -> OneViewReportExamTrendChart {
        let terms = exams.map { T.clean($0.term_name) }
        if let chart = data.charts?.exam_trend, let labels = chart.labels, !labels.isEmpty {
            let series = chart.series ?? []
            func values(_ index: Int) -> [Double?] {
                let raw = index < series.count ? (series[index].data ?? []) : []
                return labels.indices.map { $0 < raw.count ? T.number(raw[$0]) : nil }
            }
            return OneViewReportExamTrendChart(labels: labels,
                                               terms: labels.count == terms.count ? terms : labels.map { _ in "" },
                                               you: values(0), classAverage: values(1), classHighest: values(2))
        }
        return OneViewReportExamTrendChart(labels: exams.map { T.clean($0.exam_name) },
                                           terms: terms,
                                           you: exams.map { T.number($0.percentage) },
                                           classAverage: exams.map { T.number($0.class_average) },
                                           classHighest: exams.map { T.number($0.class_highest) })
    }

    private func card(_ exam: OneViewReportExamResult) -> OneViewReportExamCard {
        OneViewReportExamCard(name: T.clean(exam.exam_name), subtitle: T.clean(exam.term_name),
                              percent: T.percent(exam.percentage), grade: T.clean(exam.grade),
                              rank: rankText(exam.rank, exam.rank_out_of),
                              outcome: OneViewReportExamOutcome(exam.result),
                              line: line(exam.total_obtained, exam.total_max, exam.class_average, exam.class_highest),
                              exam: exam)
    }

    private func card(_ term: OneViewReportExamTermResult) -> OneViewReportExamCard {
        OneViewReportExamCard(name: T.clean(term.term_name), subtitle: "",
                              percent: T.percent(term.percentage), grade: T.clean(term.grade),
                              rank: rankText(term.rank, term.rank_out_of),
                              outcome: OneViewReportExamOutcome(term.result),
                              line: line(term.total_obtained, term.total_max, term.class_average, term.class_highest),
                              exam: nil)
    }

    private func rankText(_ rank: String?, _ outOf: String?) -> String {
        T.clean(rank).isEmpty ? "" : "\("Rank".translated()) \(T.clean(rank)) \("of".translated()) \(T.clean(outOf))"
    }

    /// "147 / 150 marks · Class avg 75.9% · Highest 98%"
    private func line(_ obtained: String?, _ max: String?, _ average: String?, _ highest: String?) -> String {
        "\(T.clean(obtained)) / \(T.clean(max)) \("marks".translated()) · \("Class avg".translated()) \(T.percent(average)) · \("Highest".translated()) \(T.percent(highest))"
    }

    // MARK: Subjects tab

    func subjectsSections() -> [OneViewReportExamSection] {
        var sections: [OneViewReportExamSection] = [OneViewReportExamSection(rows: [.segment(.subjects)])]

        let strengths = strengthsRows()
        if !strengths.isEmpty { sections.append(OneViewReportExamSection(rows: strengths)) }

        let bars = barRows()
        if !bars.isEmpty { sections.append(OneViewReportExamSection(rows: bars)) }

        let analysis = (data.subject_analysis ?? []).map { OneViewReportExamRow.analysis(analysisItem($0)) }
        if !analysis.isEmpty {
            sections.append(OneViewReportExamSection(header: "Subject analysis".translated(), rows: analysis))
        }

        if sections.count == 1 {
            sections.append(OneViewReportExamSection(rows: [.message(title: "Subjects".translated(), text: "No subject results for this year yet.".translated(), canRetry: false)]))
        }
        return sections
    }

    private func strengthsRows() -> [OneViewReportExamRow] {
        let strongest = data.strongest_subjects ?? []
        let weakest = data.weakest_subjects ?? []
        let improving = (data.improving_subjects ?? []).filter { !T.clean($0).isEmpty }
        let declining = (data.declining_subjects ?? []).filter { !T.clean($0).isEmpty }
        guard !strongest.isEmpty || !weakest.isEmpty || !improving.isEmpty || !declining.isEmpty else { return [] }

        var rows: [OneViewReportExamRow] = []
        func title(_ text: String) {
            rows.append(.cardTitle(title: text.translated(), subtitle: "", legend: [], showsDivider: !rows.isEmpty))
        }
        if !strongest.isEmpty {
            title("Strongest subjects")
            for (i, s) in strongest.enumerated() {
                rows.append(.rank(OneViewReportExamRankItem(badge: .number("\(i + 1)"), name: T.clean(s.subject_name), value: T.percent(s.average))))
            }
        }
        if !weakest.isEmpty {
            title("Needs attention")
            for s in weakest {
                rows.append(.rank(OneViewReportExamRankItem(badge: .warning, name: T.clean(s.subject_name), value: T.percent(s.average))))
            }
        }
        title("Improving")
        rows.append(.trendChips(improving: improving, declining: declining))
        return rows
    }

    private func barRows() -> [OneViewReportExamRow] {
        guard let chart = data.charts?.subject_by_exam, let labels = chart.labels, !labels.isEmpty,
              let series = chart.series, let latest = series.last else { return [] }
        let older = series.count > 1 ? series.first : nil

        var legend: [OneViewReportExamLegend] = []
        if let older = older { legend.append(OneViewReportExamLegend(color: OneViewReportExamColor.older, title: T.clean(older.name), shape: .square)) }
        legend.append(OneViewReportExamLegend(color: OneViewReportExamColor.brand, title: T.clean(latest.name), shape: .square))

        var rows: [OneViewReportExamRow] = [.cardTitle(title: "Subjects across exams".translated(),
                                                       subtitle: "Percentage in each exam, latest labelled.".translated(),
                                                       legend: legend, showsDivider: false)]
        for (i, name) in labels.enumerated() {
            let latestValue = i < (latest.data?.count ?? 0) ? latest.data?[i] : nil
            let olderValue = i < (older?.data?.count ?? 0) ? older?.data?[i] : nil
            rows.append(.bar(OneViewReportExamBarItem(name: name, older: T.number(olderValue), latest: T.number(latestValue),
                                                       latestLabel: T.clean(latestValue).isEmpty ? "—" : T.clean(latestValue))))
        }
        return rows
    }

    private func analysisItem(_ s: OneViewReportExamSubjectAnalysis) -> OneViewReportExamAnalysisItem {
        let trend = OneViewReportExamTrend(s.trend)
        let failed = Int(T.number(s.failed_exams) ?? 0)
        var meta = "\("Latest".translated()) \(T.clean(s.latest_grade)) (\(T.percent(s.latest_percentage))) · \(T.signed(s.vs_class_average)) \("pts vs class".translated())"
        if failed > 0 { meta += " · \("Failed in".translated()) \(failed)" }
        return OneViewReportExamAnalysisItem(
            name: T.clean(s.subject_name),
            trend: trend,
            trendText: (trend == .steady ? "\("Steady".translated()) " : "") + "\(T.signed(s.trend_delta)) \("pts".translated())",
            average: T.percent(s.average),
            detail: "\("Best".translated()) \(T.percent(s.best_percentage)) \("in".translated()) \(T.clean(s.best_exam_name)) · \("Lowest".translated()) \(T.percent(s.lowest_percentage)) \("in".translated()) \(T.clean(s.lowest_exam_name))",
            meta: meta)
    }

    // MARK: Exam detail

    static func detailSections(for exam: OneViewReportExamResult) -> [OneViewReportExamSection] {
        let rank = T.clean(exam.rank)
        let classSize = T.clean(exam.class_size)
        let summary = OneViewReportExamResultSummary(
            percent: T.percent(exam.percentage),
            grade: T.clean(exam.grade),
            outcome: OneViewReportExamOutcome(exam.result),
            marksLine: "\(T.clean(exam.total_obtained)) / \(T.clean(exam.total_max)) \("marks".translated())",
            rank: rank.isEmpty ? "—" : "\(rank) \("of".translated()) \(T.clean(exam.rank_out_of))",
            classSize: classSize.isEmpty ? "—" : "\(classSize) \("students".translated())",
            classAverage: T.percent(exam.class_average),
            classHighest: T.percent(exam.class_highest))
        var sections = [OneViewReportExamSection(rows: [.result(summary)])]

        let subjects = exam.subjects ?? []
        guard !subjects.isEmpty else { return sections }

        var compare: [OneViewReportExamRow] = [.cardTitle(
            title: "You vs class".translated(),
            subtitle: "Subject % with the class average and highest marked.".translated(),
            legend: [OneViewReportExamLegend(color: OneViewReportExamColor.brand, title: "You".translated(), shape: .square),
                     OneViewReportExamLegend(color: OneViewReportExamColor.classAverage, title: "Class average".translated(), shape: .marker),
                     OneViewReportExamLegend(color: OneViewReportExamColor.classHighest, title: "Class highest".translated(), shape: .marker)],
            showsDivider: false)]
        for s in subjects {
            compare.append(.compare(OneViewReportExamCompareItem(
                name: T.clean(s.subject_name),
                youText: T.percent(s.percentage),
                you: T.number(s.percentage),
                classAverage: T.number(s.class_average),
                classHighest: T.number(s.class_highest),
                note: "\("Class avg".translated()) \(T.percent(s.class_average)) · \("Highest".translated()) \(T.percent(s.class_highest))")))
        }
        sections.append(OneViewReportExamSection(rows: compare))

        var marks: [OneViewReportExamRow] = [
            .cardTitle(title: "Marks".translated(), subtitle: "", legend: [], showsDivider: false),
            .marks(OneViewReportExamMarksItem(subject: "Subject".translated(), marks: "Marks".translated(), percent: "%",
                                              grade: "Grade".translated(), outcome: .other("Result".translated()), style: .header))
        ]
        for s in subjects {
            // A special mark (e.g. absent) replaces the marks when given.
            let special = T.clean(s.special)
            marks.append(.marks(OneViewReportExamMarksItem(
                subject: T.clean(s.subject_name),
                marks: special.isEmpty ? "\(T.clean(s.obtained)) / \(T.clean(s.max))" : special,
                percent: T.clean(s.percentage).isEmpty ? "—" : T.clean(s.percentage),
                grade: T.clean(s.grade).isEmpty ? "—" : T.clean(s.grade),
                outcome: OneViewReportExamOutcome(s.result), style: .row)))
        }
        marks.append(.marks(OneViewReportExamMarksItem(
            subject: "Total".translated(),
            marks: "\(T.clean(exam.total_obtained)) / \(T.clean(exam.total_max))",
            percent: T.clean(exam.percentage).isEmpty ? "—" : T.clean(exam.percentage),
            grade: T.clean(exam.grade).isEmpty ? "—" : T.clean(exam.grade),
            outcome: OneViewReportExamOutcome(exam.result), style: .total)))
        sections.append(OneViewReportExamSection(rows: marks))
        return sections
    }
}
