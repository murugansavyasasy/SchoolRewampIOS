//
//  OneViewReportProfileModels.swift
//  School Chimes
//
//  One View Report → Profile page: every field of the profile API
//  (OneViewReportProfileData in Model.swift) grouped into cards.
//

import Foundation

enum OneViewReportProfileFieldKind {
    /// Plain value.
    case text
    /// Numbers / ids shown in a fixed-width font.
    case mono
    /// Phone number with a call button.
    case phone
}

struct OneViewReportProfileField {
    let label: String
    /// Trimmed value; "" when not filled.
    let value: String
    var kind: OneViewReportProfileFieldKind = .text
    /// VoiceOver label of the call button.
    var callLabel: String = ""

    var isFilled: Bool { !value.isEmpty }
}

struct OneViewReportProfileGroup {
    let title: String
    let fields: [OneViewReportProfileField]

    var filledFields: [OneViewReportProfileField] { fields.filter { $0.isFilled } }
}

/// A card the "Not filled in yet" box lists: section title and how many fields it has.
struct OneViewReportProfileHiddenGroup {
    let title: String
    let count: Int
}

enum OneViewReportProfileRow {
    case toggle(filled: Int, total: Int, isOn: Bool)
    case groupTitle(String)
    /// `isLast` rounds the bottom corners of the card.
    case field(OneViewReportProfileField, isLast: Bool)
    case hidden([OneViewReportProfileHiddenGroup])
}

extension OneViewReportProfileGroup {

    /// All profile cards in display order (same order and labels as the web profile).
    static func groups(from p: OneViewReportProfileData) -> [OneViewReportProfileGroup] {
        let a = p.additional_details

        func f(_ label: String, _ value: String?, _ kind: OneViewReportProfileFieldKind = .text, call: String = "") -> OneViewReportProfileField {
            OneViewReportProfileField(label: label.translated(),
                                      value: value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
                                      kind: kind,
                                      callLabel: call.translated())
        }

        let siblings = (p.sibling_details ?? []).map { s -> OneViewReportProfileField in
            let name = [s.student_name, s.last_name].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " ")
            let cls = [s.class_name, s.section_name].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " – ")
            return OneViewReportProfileField(label: name.isEmpty ? "-" : name, value: cls)
        }

        return [
            OneViewReportProfileGroup(title: "Basic details".translated(), fields: [
                f("Gender", p.gender), f("Date of birth", formatDate(p.dob)), f("Blood group", p.blood_group_name),
                f("Student type", p.student_type), f("Roll no.", p.roll_no, .mono), f("Medium", p.medium),
                f("Joining class", p.joining_class_name), f("Date of joining", formatDate(p.doj)),
                f("Admission date", formatDate(p.admission_date)), f("House group", p.house_group_name),
                f("House", p.house_or_group), f("Community", p.community_name), f("Fee category", p.fee_category_name),
                f("Bus student", p.is_bus_student), f("Hostel student", p.is_hostel_student),
                f("Nationality", p.nationality), f("Religion", p.religion), f("Caste", p.caste), f("Sub caste", p.sub_caste)
            ]),
            OneViewReportProfileGroup(title: "Father".translated(), fields: [
                f("Name", p.father_name), f("Mobile", a?.father_mobile, .phone, call: "Call father"),
                f("Email", a?.father_email_address), f("Occupation", p.father_occupation),
                f("Qualification", p.father_qualification), f("Annual income", p.father_annual_income),
                f("Organisation", a?.father_organisation), f("Office address", a?.father_office_address),
                f("Office contact", a?.father_office_contact_no, .phone, call: "Call father at office"),
                f("Aadhaar no.", p.father_adhaar_number, .mono)
            ]),
            OneViewReportProfileGroup(title: "Mother".translated(), fields: [
                f("Name", p.mother_name), f("Mobile", a?.mother_mobile, .phone, call: "Call mother"),
                f("Email", a?.mother_email_address), f("Occupation", p.mother_occupation),
                f("Qualification", p.mother_qualification), f("Annual income", p.mother_annual_income),
                f("Organisation", a?.mother_organisation), f("Office address", a?.mother_office_address),
                f("Office contact", a?.mother_office_contact_no, .phone, call: "Call mother at office"),
                f("Aadhaar no.", p.mother_adhaar_number, .mono)
            ]),
            OneViewReportProfileGroup(title: "Guardian".translated(), fields: [
                f("Name", a?.guardian_name), f("Relation to child", a?.relation_child),
                f("Contact", a?.guardian_contact, .phone, call: "Call guardian"),
                f("Email", a?.guardian_email_address), f("Occupation", a?.guardian_occupation),
                f("Office address", a?.guardian_office_address)
            ]),
            OneViewReportProfileGroup(title: "Siblings in this school".translated(), fields: siblings),
            OneViewReportProfileGroup(title: "Contact".translated(), fields: [
                f("Primary mobile", p.primary_mobile, .phone, call: "Call primary mobile"),
                f("Secondary mobile", p.secondary_mobile, .phone, call: "Call secondary mobile"),
                f("WhatsApp", p.whatsapp_number, .mono), f("Email", p.email)
            ]),
            OneViewReportProfileGroup(title: "Address".translated(), fields: [
                f("Address", p.residental_address), f("City", p.residental_city), f("State", p.residental_state),
                f("Country", p.residental_country), f("Pincode", p.residental_pincode, .mono)
            ]),
            OneViewReportProfileGroup(title: "ID numbers".translated(), fields: [
                f("Aadhaar no.", p.student_adhaar_number, .mono), f("Name as in Aadhaar", a?.adhaar_name),
                f("EMIS no.", p.emis_number, .mono), f("PEN", p.pen_number, .mono),
                f("APAAR ID", a?.student_apaar_no, .mono), f("GR no.", a?.gr_number, .mono),
                f("RTE no.", p.rte_number, .mono), f("STS no.", p.sts_number, .mono),
                f("Bhavishya Jyothi no.", p.bhavishya_jyothi_number, .mono),
                f("APL / BPL card no.", p.apl_bpl_card_number, .mono), f("School DISE no.", p.school_dise_number, .mono),
                f("Community certificate no.", p.community_certificate_number, .mono),
                f("Income certificate no.", p.income_certificate_number, .mono),
                f("Bank account no.", p.bank_account_number, .mono), f("Bank name", p.bank_name)
            ]),
            OneViewReportProfileGroup(title: "Health".translated(), fields: [
                f("Height", p.height), f("Weight", p.weight),
                f("Identification mark 1", p.mark_identification_a), f("Identification mark 2", p.mark_identification_b),
                f("Medical inspection", p.medical_inspection), f("Medical condition", p.medical_condition),
                f("Physically challenged", p.physically_challeged), f("Vaccination", p.vaccination)
            ]),
            OneViewReportProfileGroup(title: "Languages & interests".translated(), fields: [
                f("Mother tongue", a?.mother_language), f("Second language", a?.second_language),
                f("Achievements", p.acheivements), f("Hobbies", p.hobbies), f("Remarks", p.remarks)
            ]),
            OneViewReportProfileGroup(title: "Previous school".translated(), fields: [
                f("School & location", p.school_and_location), f("Class studied", p.class_previously),
                f("Year of study", p.year_of_study), f("Percentage / grade", p.percentage_or_grade),
                f("Leaving certificate no.", p.leaving_certificate_no, .mono)
            ])
        ]
    }

    /// "02/04/2015" (DD/MM/YYYY) → "2 Apr 2015"; "" when empty or not a date.
    private static func formatDate(_ text: String?) -> String {
        guard let text = text?.trimmingCharacters(in: .whitespaces), !text.isEmpty else { return "" }
        let input = DateFormatter()
        input.locale = Locale(identifier: "en_US_POSIX")
        input.dateFormat = "dd/MM/yyyy"
        guard let date = input.date(from: text) else { return text }
        let output = DateFormatter()
        output.dateFormat = "d MMM yyyy"
        return output.string(from: date)
    }
}
