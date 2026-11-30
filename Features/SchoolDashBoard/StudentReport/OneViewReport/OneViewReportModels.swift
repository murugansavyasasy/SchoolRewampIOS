//
//  OneViewReportModels.swift
//  School Chimes
//
//  Student One View Report (Header + sidebar):
//  the 4 APIs this screen calls and the display models each card is built from.
//
//  API paths live in ServiceUrl (AppConstant.swift) and the response models
//  (OneViewReport*Response / *Data) in Model.swift.
//

import UIKit

// MARK: - APIs

enum OneViewReportAPI {
    case profile, attendanceWellbeing, certificateExam, feeSummary
    case examAnalytics
    case leaveRequests, attendancePercentage
    case transport, hostel, certificates, accomplishments, incidents
    case feeDetails, receipts, onlinePayments, discounts

    /// The 4 summary APIs the One View Report overview loads together.
    static let overview: [OneViewReportAPI] = [.profile, .attendanceWellbeing, .certificateExam, .feeSummary]

    /// `student_type` value the fee-summary API expects (digits and commas only).
    static let feeStudentType = "0"

    var path: String {
        switch self {
        case .profile: return ServiceUrl.admin_api_student_one_view_report_profile
        case .attendanceWellbeing: return ServiceUrl.admin_api_student_one_view_report_attendance_wellbeing_summary
        case .certificateExam: return ServiceUrl.admin_api_student_one_view_report_certificate_exam_summary
        case .feeSummary: return ServiceUrl.admin_api_student_one_view_report_fee_summary
        case .examAnalytics: return ServiceUrl.admin_api_student_one_view_report_exam_analytics
        case .leaveRequests: return ServiceUrl.admin_api_student_one_view_report_leave_requests
        case .attendancePercentage: return ServiceUrl.admin_api_student_one_view_report_attendance_percentage
        case .transport: return ServiceUrl.admin_api_student_one_view_report_transport
        case .hostel: return ServiceUrl.admin_api_student_one_view_report_hostel
        case .certificates: return ServiceUrl.admin_api_student_one_view_report_certificates
        case .accomplishments: return ServiceUrl.admin_api_student_one_view_report_accomplishments
        case .incidents: return ServiceUrl.admin_api_student_one_view_report_incidents
        case .feeDetails: return ServiceUrl.admin_api_student_one_view_report_fee_details
        case .receipts: return ServiceUrl.admin_api_student_one_view_report_receipts
        case .onlinePayments: return ServiceUrl.admin_api_student_one_view_report_online_payments
        case .discounts: return ServiceUrl.admin_api_student_one_view_report_discounts
        }
    }

    /// fee-summary takes `student_type` instead; exam-analytics reads only student and year.
    var usesOlderDetails: Bool { ![.feeSummary, .feeDetails, .examAnalytics].contains(self) }

    /// fee-summary and fee-details need the `student_type` fee-rate filter.
    var usesStudentType: Bool { self == .feeSummary || self == .feeDetails }
}

/// Result of one API call as the screen sees it.
enum OneViewReportLoadState<T> {
    case loaded(T)
    /// The call worked but returned no data for this student / year.
    case empty
    case failed(String)

    var isEmpty: Bool {
        if case .empty = self { return true }
        return false
    }
}

/// Text of an optional API value, "" when missing.
private func text(_ value: String?) -> String {
    value?.trimmingCharacters(in: .whitespaces) ?? ""
}

/// "97.5" / "3" → number, 0 when empty or not a number.
private func number(_ value: String?) -> Double {
    FeeAmount.value(value)
}

// MARK: - Header / Family (profile API)

struct OneViewReportContact {
    let relation: String
    let value: String
    /// Number to dial; empty hides the call button.
    let phone: String
}

struct OneViewReportProfile {
    let name: String
    let classSection: String
    let admissionNo: String
    let photo: String
    let father: OneViewReportContact?
    let mother: OneViewReportContact?
    let guardian: OneViewReportContact?
    let siblings: [String]

    init(_ data: OneViewReportProfileData) {
        name = [text(data.student_name), text(data.last_name)].filter { !$0.isEmpty }.joined(separator: " ")
        classSection = [text(data.class_name), text(data.section_name)].filter { !$0.isEmpty }.joined(separator: " – ")
        admissionNo = text(data.admission_no)
        photo = text(data.photo_path)

        // Father / Mother show their number; Guardian shows the name (and number when given).
        let extra = data.additional_details
        func contact(_ relation: String, name: String, phone: String) -> OneViewReportContact? {
            guard !name.isEmpty || !phone.isEmpty else { return nil }
            let title = name.isEmpty || phone.isEmpty ? relation.translated() : "\(relation.translated()) · \(name)"
            return OneViewReportContact(relation: title, value: phone.isEmpty ? name : phone, phone: phone)
        }
        father = contact("Father", name: text(data.father_name), phone: text(extra?.father_mobile))
        mother = contact("Mother", name: text(data.mother_name), phone: text(extra?.mother_mobile))
        guardian = contact("Guardian", name: text(extra?.guardian_name), phone: text(extra?.guardian_contact))

        siblings = (data.sibling_details ?? []).map { s in
            let name = [text(s.student_name), text(s.last_name)].filter { !$0.isEmpty }.joined(separator: " ")
            let cls = [text(s.class_name), text(s.section_name)].filter { !$0.isEmpty }.joined(separator: " – ")
            return [name, cls].filter { !$0.isEmpty }.joined(separator: " · ")
        }.filter { !$0.isEmpty }
    }

    var hasFamily: Bool { father != nil || mother != nil || guardian != nil || !siblings.isEmpty }
}

// MARK: - Attendance + Well-being (attendance-wellbeing-summary API)

struct OneViewReportAttendance {
    /// 0...100
    let present: Double
    let absent: Double
    let hasData: Bool

    init(_ data: OneViewReportAttendanceWellbeingData) {
        let presentText = text(data.attendance?.present_percentage)
        let absentText = text(data.attendance?.absent_percentage)
        present = min(max(number(presentText), 0), 100)
        absent = absentText.isEmpty ? max(100 - present, 0) : min(max(number(absentText), 0), 100)
        hasData = !presentText.isEmpty || !absentText.isEmpty
    }
}

struct OneViewReportWellbeing {
    let positiveBehaviour: Int
    let accomplishments: Int
    let negativeIncidents: Int
    let indisciplinary: Int

    init(_ data: OneViewReportAttendanceWellbeingData) {
        positiveBehaviour = Int(number(data.positive_behaviour_count))
        accomplishments = Int(number(data.accomplishment_count))
        negativeIncidents = Int(number(data.negative_incident_count))
        indisciplinary = Int(number(data.indisciplinary_activity_count))
    }

    var positive: Int { positiveBehaviour + accomplishments }
    var negative: Int { negativeIncidents + indisciplinary }
}

// MARK: - Latest exam + Certificates (certificate-exam-summary API)

struct OneViewReportExamCertificate {
    let examTotal: String
    let examName: String
    let certificateCount: String
    /// "Bonafide × 3, Transfer × 1"
    let certificateBreakdown: String

    init(_ data: OneViewReportCertificateExamData) {
        examTotal = text(data.exam_total)
        examName = text(data.exam_name)
        certificateCount = text(data.certificate_count)
        certificateBreakdown = (data.certificates ?? []).map { c in
            let name = text(c.certificate_name)
            let count = text(c.count)
            return count.isEmpty ? name : "\(name) × \(count)"
        }.filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

// MARK: - Fee (fee-summary API)

/// Transport / Hostel row under the school fee.
struct OneViewReportFeeLine {
    let title: String
    let subtitle: String
    let paid: String
    let pending: String
}

struct OneViewReportFee {
    let total: String
    let paid: String
    let pending: String
    let discount: String
    /// 0...100
    let paidPercentage: Double
    let pendingPercentage: Double
    let discountPercentage: Double
    let discountPercentageText: String
    let transport: OneViewReportFeeLine?
    let hostel: OneViewReportFeeLine?

    init(_ data: OneViewReportFeeSummaryData) {
        let fee = data.fee
        total = text(fee?.total_amount)
        paid = text(fee?.paid_amount)
        pending = text(fee?.pending_amount)
        discount = text(fee?.discount_amount)
        paidPercentage = number(fee?.paid_percentage)
        pendingPercentage = number(fee?.pending_percentage)
        discountPercentage = number(fee?.discount_percentage)
        discountPercentageText = text(fee?.discount_percentage)

        // A row is shown only when it has an amount to show.
        func line(title: String, subtitle: String?, paid: String?, pending: String?) -> OneViewReportFeeLine? {
            guard number(paid) > 0 || number(pending) > 0 else { return nil }
            return OneViewReportFeeLine(title: title, subtitle: text(subtitle), paid: text(paid), pending: text(pending))
        }
        transport = data.transport.flatMap {
            line(title: "Transport".translated(), subtitle: $0.month_given, paid: $0.paid_amount, pending: $0.pending_amount)
        }
        hostel = data.hostel.flatMap {
            line(title: "Hostel".translated(), subtitle: $0.hostel_name, paid: $0.paid_amount, pending: $0.pending_amount)
        }
    }

    var hasData: Bool { !total.isEmpty || transport != nil || hostel != nil }
}

// MARK: - Quick actions

enum OneViewReportAction: Int, CaseIterable {
    case profile, fee, exam, attendance, transport, hostel, certificates, wellbeing

    var title: String {
        switch self {
        case .profile: return "Profile".translated()
        case .fee: return "Fee".translated()
        case .exam: return "Exam".translated()
        case .attendance: return "Attendance".translated()
        case .transport: return "Transport".translated()
        case .hostel: return "Hostel".translated()
        case .certificates: return "Certificates".translated()
        case .wellbeing: return "Well-being".translated()
        }
    }

    var symbol: String {
        switch self {
        case .profile: return "person"
        case .fee: return "indianrupeesign"
        case .exam: return "list.clipboard"
        case .attendance: return "calendar.badge.checkmark"
        case .transport: return "bus"
        case .hostel: return "bed.double"
        case .certificates: return "rosette"
        case .wellbeing: return "heart"
        }
    }
}

// MARK: - Rows

enum OneViewReportRow {
    case quickActions
    case attendance(OneViewReportAttendance)
    case fee(OneViewReportFee)
    case examCertificate(OneViewReportExamCertificate)
    case wellbeing(OneViewReportWellbeing)
    case family(OneViewReportProfile)
    /// Inline empty / error card for one part of the screen. `api` set = tap to retry.
    case message(title: String, text: String, api: OneViewReportAPI?)
}

struct OneViewReportSection {
    let title: String?
    let rows: [OneViewReportRow]
}

// MARK: - Colours

enum OneViewReportColor {
    static let brand = UIColor(named: "BackGroundClr") ?? UIColor(feeHex: "3B82F6")
    static let background = UIColor(feeHex: "F4F6FA")
    static let ink = UIColor(feeHex: "0F172A")
    static let muted = UIColor(feeHex: "64748B")
    static let border = UIColor(feeHex: "E2E8F0")
    static let iconBackground = UIColor(feeHex: "E8F0FE")
    static let tileBackground = UIColor(feeHex: "F4F6FA")
    static let track = UIColor(feeHex: "E2E8F0")
    static let paid = UIColor(feeHex: "3B82F6")
    static let pending = UIColor(feeHex: "F97316")
    static let pendingText = UIColor(feeHex: "C2410C")
    static let discount = UIColor(feeHex: "10B981")
    static let positive = UIColor(feeHex: "3B82F6")
    static let negative = UIColor(feeHex: "F97316")
}

extension UIView {
    /// White rounded card with a hairline border, as used by every card on this screen.
    func applyOneViewReportCardStyle(radius: CGFloat = 16) {
        backgroundColor = .white
        layer.cornerRadius = radius
        layer.borderWidth = 1
        layer.borderColor = OneViewReportColor.border.cgColor
    }
}

extension UIButton {
    /// "Details ›" link at the top-right of a card.
    func applyOneViewReportLinkStyle(_ title: String) {
        setTitle(title, for: .normal)
        setTitleColor(OneViewReportColor.brand, for: .normal)
        titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        setImage(UIImage(systemName: "chevron.right", withConfiguration: UIImage.SymbolConfiguration(pointSize: 11, weight: .semibold)), for: .normal)
        tintColor = OneViewReportColor.brand
        // Image after the title (mirrors automatically for right-to-left languages).
        semanticContentAttribute = effectiveUserInterfaceLayoutDirection == .rightToLeft ? .forceLeftToRight : .forceRightToLeft
        imageEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: -6)
    }
}

extension UILabel {
    /// "● text" with a coloured dot, used by legends.
    func setOneViewReportDot(_ color: UIColor, text: String) {
        let result = NSMutableAttributedString(string: "● ", attributes: [.foregroundColor: color])
        result.append(NSAttributedString(string: text))
        attributedText = result
    }
}
