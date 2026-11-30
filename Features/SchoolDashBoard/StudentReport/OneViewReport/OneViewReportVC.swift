//
//  OneViewReportVC.swift
//  School Chimes
//
//  Staff side: Student One View Report (header + sidebar summary).
//  Calls the 4 "student-one-view-report" summary APIs in parallel:
//    profile                       → header, family card
//    attendance-wellbeing-summary  → attendance card, well-being card
//    certificate-exam-summary      → latest exam + certificates cards
//    fee-summary                   → fee card (school, transport, hostel)
//  Each card shows its own empty / error state (tap to retry). Pull to refresh reloads all.
//  The academic year, older-record flag and fee category come from the student list.
//
//  Layout: OneViewReportVC.xib (fixed blue header + table of cards)
//          and the OneViewReport*TVC / *CVC cell XIBs.
//
//  Usage:
//      let vc = OneViewReportVC(nibName: nil, bundle: nil)
//      vc.studentId = student.id
//      vc.academicYearId = String(academicId)
//      vc.isOlderDetails = student.is_older_details ?? ""               // "1" = read the older record
//      vc.feeCategoryId = student.fee_category_id ?? ""
//      vc.studentName = student.name                                    // shown until the profile loads
//      vc.classSection = student.class_name + " - " + student.section_name
//      vc.modalPresentationStyle = .fullScreen
//      present(vc, animated: true)
//

import UIKit
import Kingfisher

final class OneViewReportVC: UIViewController {

    // MARK: - Input (set before presenting)
    var studentId = ""
    var academicYearId = ""
    /// Student list's `is_older_details` ("1" / "yes" / "true" = read the older / promoted record).
    var isOlderDetails = ""
    /// Student list's `fee_category_id`, sent to the fee APIs ("" = the API's default category).
    var feeCategoryId = ""
    var studentName = ""
    var classSection = ""

    // MARK: - Outlets (header – fixed, does not scroll)
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var avatarView: UIView!
    @IBOutlet weak var initialsLabel: UILabel!
    @IBOutlet weak var photoView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var infoLabel: UILabel!

    // MARK: - Outlets (content)
    @IBOutlet weak var tableView: UITableView!

    // MARK: - State
    private var profileState: OneViewReportLoadState<OneViewReportProfileData>?
    private var attendanceWellbeingState: OneViewReportLoadState<OneViewReportAttendanceWellbeingData>?
    private var certificateExamState: OneViewReportLoadState<OneViewReportCertificateExamData>?
    private var feeState: OneViewReportLoadState<OneViewReportFeeSummaryData>?
    private var loading = Set<OneViewReportAPI>()
    private var sections: [OneViewReportSection] = []
    /// Bumped when the screen is refreshed, so late answers for the old request are ignored.
    private var generation = 0
    private let refresh = UIRefreshControl()

    /// The student list says whether this year is read from the older / promoted record.
    private var isOlderYear: Bool {
        ["1", "yes", "true"].contains(isOlderDetails.trimmingCharacters(in: .whitespaces).lowercased())
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupHeader()
        setupTable()
        reloadAll()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // The loader lives on the window: never leave it behind when this screen goes away mid-load.
        hideActivityLoader()
    }

    private func setupHeader() {
        avatarView.layer.cornerRadius = 32
        avatarView.clipsToBounds = true
        initialsLabel.textColor = OneViewReportColor.brand
        backButton.accessibilityLabel = "Back".translated()
    }

    /// Fills the fixed header. `profile` is nil until the profile API answers;
    /// the name and class passed in by the caller are shown meanwhile.
    private func configureHeader(_ profile: OneViewReportProfile?) {
        let name = [profile?.name, studentName].compactMap { $0 }.first { !$0.isEmpty } ?? ""
        nameLabel.text = name.isEmpty ? "-" : name
        initialsLabel.text = name.split(separator: " ").prefix(2).compactMap { $0.first }.map(String.init).joined().uppercased()

        let classLine = [profile?.classSection, classSection].compactMap { $0 }.first { !$0.isEmpty } ?? ""
        let info = NSMutableAttributedString(string: classLine)
        if let admissionNo = profile?.admissionNo, !admissionNo.isEmpty {
            if info.length > 0 { info.append(NSAttributedString(string: " · ")) }
            info.append(NSAttributedString(string: "\("Adm. no.".translated()) "))
            info.append(NSAttributedString(string: admissionNo, attributes: [
                .font: UIFont.monospacedSystemFont(ofSize: 15, weight: .semibold)
            ]))
        }
        infoLabel.attributedText = info
        infoLabel.isHidden = info.length == 0

        let photo = profile?.photo ?? ""
        if let url = URL(string: photo), photo.hasPrefix("http") {
            photoView.isHidden = false
            photoView.kf.setImage(with: url)
        } else {
            photoView.kf.cancelDownloadTask()
            photoView.image = nil
            photoView.isHidden = true
        }
    }

    @IBAction func backAct(_ sender: UIButton) {
        close()
    }

    private func setupTable() {
        let cells = [OneViewReportQuickActionTVC.id, OneViewReportAttendanceTVC.id,
                     OneViewReportFeeTVC.id, OneViewReportExamCertificateTVC.id, OneViewReportWellbeingTVC.id,
                     OneViewReportFamilyTVC.id, OneViewReportMessageTVC.id]
        for id in cells {
            tableView.register(UINib(nibName: id, bundle: nil), forCellReuseIdentifier: id)
        }
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 220
        tableView.separatorStyle = .none
        tableView.backgroundColor = OneViewReportColor.background
        tableView.sectionHeaderTopPadding = 0
        refresh.tintColor = OneViewReportColor.muted
        refresh.addTarget(self, action: #selector(pullToRefresh), for: .valueChanged)
        tableView.refreshControl = refresh
        tableView.tableFooterView = emptyFooterView
    }

    // MARK: - Data

    @objc private func pullToRefresh() {
        reloadAll()
    }

    /// Reloads all 4 APIs (first load, pull to refresh, year change).
    private func reloadAll() {
        generation += 1
        loading = []
        load(OneViewReportAPI.overview)
    }

    private func load(_ apis: [OneViewReportAPI]) {
        let current = generation
        for api in apis {
            clearState(api)
            loading.insert(api)
        }
        rebuild()

        for api in apis {
            switch api {
            case .profile:
                request(api, generation: current) { $0.profileState = $1 }
            case .attendanceWellbeing:
                request(api, generation: current) { $0.attendanceWellbeingState = $1 }
            case .certificateExam:
                request(api, generation: current) { $0.certificateExamState = $1 }
            case .feeSummary:
                request(api, generation: current) { $0.feeState = $1 }
            case .examAnalytics, .leaveRequests, .attendancePercentage,
                 .transport, .hostel, .certificates, .accomplishments, .incidents,
                 .feeDetails, .receipts, .onlinePayments, .discounts:
                break   // loaded by their own pages
            }
        }
    }

    private func clearState(_ api: OneViewReportAPI) {
        switch api {
        case .profile: profileState = nil
        case .attendanceWellbeing: attendanceWellbeingState = nil
        case .certificateExam: certificateExamState = nil
        case .feeSummary: feeState = nil
        case .examAnalytics, .leaveRequests, .attendancePercentage,
             .transport, .hostel, .certificates, .accomplishments, .incidents,
             .feeDetails, .receipts, .onlinePayments, .discounts: break
        }
    }

    /// Calls one API, stores its result and refreshes the cards, unless the year changed meanwhile.
    private func request<T: Codable>(_ api: OneViewReportAPI, generation current: Int,
                                     store: @escaping (OneViewReportVC, OneViewReportLoadState<T>) -> Void) {
        fetch(api) { [weak self] (state: OneViewReportLoadState<T>) in
            guard let self = self, current == self.generation else { return }
            self.loading.remove(api)
            store(self, state)
            // Show each card as soon as its own answer arrives.
            self.rebuild()
            if self.loading.isEmpty { self.refresh.endRefreshing() }
        }
    }

    /// Calls one API for the selected student and year. The completion runs on the main queue.
    private func fetch<T: Codable>(_ api: OneViewReportAPI, completion: @escaping (OneViewReportLoadState<T>) -> Void) {
        OneViewReportService.fetch(api, studentId: studentId, academicYearId: academicYearId,
                                   isOlderYear: isOlderYear, feeCategoryId: feeCategoryId, completion: completion)
    }

    // MARK: - Rows

    private func rebuild() {
        var profile: OneViewReportProfile?
        if case .loaded(let data)? = profileState { profile = OneViewReportProfile(data) }

        var glance: [OneViewReportRow] = []
        let allEmpty = profileState?.isEmpty == true && attendanceWellbeingState?.isEmpty == true
            && certificateExamState?.isEmpty == true && feeState?.isEmpty == true

        if allEmpty {
            glance.append(.message(title: "No details".translated(),
                                   text: "No details found for this student in the selected academic year.".translated(),
                                   api: nil))
        } else {
            // Attendance
            switch attendanceWellbeingState {
            case .loaded(let r)?:
                let attendance = OneViewReportAttendance(r)
                glance.append(attendance.hasData
                              ? .attendance(attendance)
                              : .message(title: "Attendance".translated(), text: "No attendance marked yet.".translated(), api: nil))
            case .failed(let error)?:
                glance.append(.message(title: "Attendance & well-being".translated(), text: error, api: .attendanceWellbeing))
            case .empty?:
                glance.append(.message(title: "Attendance".translated(), text: "No attendance marked yet.".translated(), api: nil))
            case nil:
                break
            }

            // Fee
            switch feeState {
            case .loaded(let r)?:
                let fee = OneViewReportFee(r)
                glance.append(fee.hasData
                              ? .fee(fee)
                              : .message(title: "Fee".translated(), text: "No fee details for this year.".translated(), api: nil))
            case .failed(let error)?:
                glance.append(.message(title: "Fee".translated(), text: error, api: .feeSummary))
            case .empty?:
                glance.append(.message(title: "Fee".translated(), text: "No fee details for this year.".translated(), api: nil))
            case nil:
                break
            }

            // Latest exam + certificates
            switch certificateExamState {
            case .loaded(let r)?:
                glance.append(.examCertificate(OneViewReportExamCertificate(r)))
            case .failed(let error)?:
                glance.append(.message(title: "Exam & certificates".translated(), text: error, api: .certificateExam))
            case .empty?:
                glance.append(.message(title: "Exam & certificates".translated(), text: "No exams or certificates yet.".translated(), api: nil))
            case nil:
                break
            }

            // Well-being (same API as attendance; its error is already shown above)
            if case .loaded(let r)? = attendanceWellbeingState {
                glance.append(.wellbeing(OneViewReportWellbeing(r)))
            }

            // Family
            switch profileState {
            case .loaded?:
                if let profile = profile, profile.hasFamily {
                    glance.append(.family(profile))
                } else {
                    glance.append(.message(title: "Family".translated(), text: "No family details added.".translated(), api: nil))
                }
            case .failed(let error)?:
                glance.append(.message(title: "Profile & family".translated(), text: error, api: .profile))
            case .empty?, nil:
                break
            }
        }

        configureHeader(profile)
        sections = [
            OneViewReportSection(title: nil, rows: [.quickActions]),
            OneViewReportSection(title: "AT A GLANCE".translated(), rows: glance)
        ]

        tableView.reloadData()

        // App loader while any API is still loading (pull to refresh shows its own spinner).
        if !loading.isEmpty && !refresh.isRefreshing {
            showActivityLoader()
        } else {
            hideActivityLoader()
        }
    }

    /// Bottom spacing under the last card.
    private lazy var emptyFooterView = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: 24))

    // MARK: - Actions


    /// Opens the Profile page, handing over the profile already loaded here (it loads it itself otherwise).
    private func openProfile() {
        let vc = OneViewReportProfileVC(nibName: nil, bundle: nil)
        vc.studentId = studentId
        vc.academicYearId = academicYearId
        vc.isOlderYear = isOlderYear
        vc.studentName = studentName
        vc.classSection = classSection
        if case .loaded(let data)? = profileState { vc.profile = data }
        if let nav = navigationController {
            nav.pushViewController(vc, animated: true)
        } else {
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)
        }
    }

    /// Opens the Exam page (it loads exam-analytics itself). The header shows the profile's name / class when loaded.
    private func openExam() {
        let vc = OneViewReportExamVC(nibName: nil, bundle: nil)
        vc.studentId = studentId
        vc.academicYearId = academicYearId
        vc.isOlderYear = isOlderYear
        var header: OneViewReportProfile?
        if case .loaded(let data)? = profileState { header = OneViewReportProfile(data) }
        vc.studentName = [header?.name, studentName].compactMap { $0 }.first { !$0.isEmpty } ?? ""
        vc.classSection = [header?.classSection, classSection].compactMap { $0 }.first { !$0.isEmpty } ?? ""
        if let nav = navigationController {
            nav.pushViewController(vc, animated: true)
        } else {
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)
        }
    }

    /// Opens the Attendance page (it loads attendance-percentage and leave-requests itself).
    private func openAttendance() {
        let vc = OneViewReportAttendanceVC(nibName: nil, bundle: nil)
        vc.studentId = studentId
        vc.academicYearId = academicYearId
        vc.isOlderYear = isOlderYear
        var header: OneViewReportProfile?
        if case .loaded(let data)? = profileState { header = OneViewReportProfile(data) }
        vc.studentName = [header?.name, studentName].compactMap { $0 }.first { !$0.isEmpty } ?? ""
        vc.classSection = [header?.classSection, classSection].compactMap { $0 }.first { !$0.isEmpty } ?? ""
        if let nav = navigationController {
            nav.pushViewController(vc, animated: true)
        } else {
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)
        }
    }

    /// Opens a detail page (Transport, Hostel, Certificates, Well-being); each loads its own API.
    private func openPage(_ vc: OneViewReportPageVC) {
        vc.studentId = studentId
        vc.academicYearId = academicYearId
        vc.isOlderYear = isOlderYear
        vc.feeCategoryId = feeCategoryId
        var header: OneViewReportProfile?
        if case .loaded(let data)? = profileState { header = OneViewReportProfile(data) }
        vc.studentName = [header?.name, studentName].compactMap { $0 }.first { !$0.isEmpty } ?? ""
        vc.classSection = [header?.classSection, classSection].compactMap { $0 }.first { !$0.isEmpty } ?? ""
        if let nav = navigationController {
            nav.pushViewController(vc, animated: true)
        } else {
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)
        }
    }

    private func call(_ phone: String) {
        let digits = phone.filter { $0.isNumber || $0 == "+" }
        guard let url = URL(string: "tel://\(digits)"), UIApplication.shared.canOpenURL(url) else {
            view.makeToast("Calling is not available on this device.".translated())
            return
        }
        UIApplication.shared.open(url)
    }

    private func close() {
        if let nav = navigationController, nav.viewControllers.first != self {
            nav.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }
}

// MARK: - Table

extension OneViewReportVC: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int { sections.count }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { sections[section].rows.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch sections[indexPath.section].rows[indexPath.row] {
        case .quickActions:
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportQuickActionTVC.id, for: indexPath) as! OneViewReportQuickActionTVC
            cell.onSelect = { [weak self] action in
                switch action {
                case .profile: self?.openProfile()
                case .exam: self?.openExam()
                case .attendance: self?.openAttendance()
                case .transport: self?.openPage(OneViewReportTransportVC(nibName: nil, bundle: nil))
                case .hostel: self?.openPage(OneViewReportHostelVC(nibName: nil, bundle: nil))
                case .certificates: self?.openPage(OneViewReportCertificatesVC(nibName: nil, bundle: nil))
                case .wellbeing: self?.openPage(OneViewReportWellbeingVC(nibName: nil, bundle: nil))
                case .fee: self?.openPage(OneViewReportFeeVC(nibName: nil, bundle: nil))
                }
            }
            return cell
        case .attendance(let attendance):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportAttendanceTVC.id, for: indexPath) as! OneViewReportAttendanceTVC
            cell.configure(attendance)
            cell.onDetails = { [weak self] in self?.openAttendance() }
            return cell
        case .fee(let fee):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportFeeTVC.id, for: indexPath) as! OneViewReportFeeTVC
            cell.configure(fee)
            cell.onDetails = { [weak self] in self?.openPage(OneViewReportFeeVC(nibName: nil, bundle: nil)) }
            cell.onLine = { [weak self] line in
                switch line {
                case .transport: self?.openPage(OneViewReportTransportVC(nibName: nil, bundle: nil))
                case .hostel: self?.openPage(OneViewReportHostelVC(nibName: nil, bundle: nil))
                }
            }
            return cell
        case .examCertificate(let summary):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportExamCertificateTVC.id, for: indexPath) as! OneViewReportExamCertificateTVC
            cell.configure(summary)
            cell.onSelect = { [weak self] card in
                switch card {
                case .exam: self?.openExam()
                case .certificates: self?.openPage(OneViewReportCertificatesVC(nibName: nil, bundle: nil))
                }
            }
            return cell
        case .wellbeing(let wellbeing):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportWellbeingTVC.id, for: indexPath) as! OneViewReportWellbeingTVC
            cell.configure(wellbeing)
            cell.onDetails = { [weak self] in self?.openPage(OneViewReportWellbeingVC(nibName: nil, bundle: nil)) }
            return cell
        case .family(let profile):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportFamilyTVC.id, for: indexPath) as! OneViewReportFamilyTVC
            cell.configure(profile)
            cell.onProfile = { [weak self] in self?.openProfile() }
            cell.onCall = { [weak self] phone in self?.call(phone) }
            return cell
        case let .message(title, text, api):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportMessageTVC.id, for: indexPath) as! OneViewReportMessageTVC
            cell.configure(title: title, message: text, canRetry: api != nil)
            cell.setSpacing(top: 8, bottom: 8)   // same gaps as the overview's other cards
            return cell
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if case let .message(_, _, api?) = sections[indexPath.section].rows[indexPath.row] {
            load([api])
        }
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        guard let title = sections[section].title, !sections[section].rows.isEmpty else { return nil }
        let container = UIView()
        container.backgroundColor = OneViewReportColor.background
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = title
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        label.textColor = OneViewReportColor.muted
        label.accessibilityTraits = .header
        container.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 18),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -18),
            label.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -6)
        ])
        return container
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        guard sections[section].title != nil, !sections[section].rows.isEmpty else { return .leastNonzeroMagnitude }
        return UITableView.automaticDimension
    }

    func tableView(_ tableView: UITableView, estimatedHeightForHeaderInSection section: Int) -> CGFloat {
        sections[section].title == nil ? .leastNonzeroMagnitude : 40
    }
}
