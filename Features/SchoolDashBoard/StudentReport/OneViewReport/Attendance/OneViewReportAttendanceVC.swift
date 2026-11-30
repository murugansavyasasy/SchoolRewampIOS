//
//  OneViewReportAttendanceVC.swift
//  School Chimes
//
//  One View Report → Attendance. Loads two APIs side by side:
//    attendance-percentage (12) → term chips, present / absent card, "By term" card
//    leave-requests (10)        → leave summary tiles and one card per request
//  (working-days, API 11, is not used: the term chips come from attendance-percentage.)
//  Each part shows its own empty / error card (tap to retry). Pull to refresh reloads both.
//  Layout: OneViewReportAttendanceVC.xib (fixed header + table) and the OneViewReportAttendance*TVC XIBs.
//

import UIKit

final class OneViewReportAttendanceVC: UIViewController {

    // MARK: - Input (set before presenting)
    var studentId = ""
    var academicYearId = ""
    var isOlderYear = false
    var studentName = ""
    var classSection = ""

    // MARK: - Outlets
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!

    // MARK: - State
    private var attendanceState: OneViewReportLoadState<OneViewReportAttendancePercentageData>?
    private var leaveState: OneViewReportLoadState<OneViewReportLeaveRequestsData>?
    private var loading = Set<OneViewReportAPI>()
    /// Term picked in the chips; nil = All terms.
    private var selectedTerm: String?
    private var sections: [OneViewReportAttendanceSection] = []
    /// Bumped on refresh so answers of an older request are ignored.
    private var generation = 0
    private let refresh = UIRefreshControl()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        titleLabel.text = "Attendance".translated()
        subtitleLabel.text = [studentName, classSection].filter { !$0.isEmpty }.joined(separator: " · ")
        subtitleLabel.isHidden = subtitleLabel.text?.isEmpty ?? true
        backButton.accessibilityLabel = "Back".translated()
        setupTable()
        reloadAll()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // The loader lives on the window: never leave it behind when this screen goes away mid-load.
        hideActivityLoader()
    }

    private func setupTable() {
        for id in [OneViewReportAttendanceTermChipsTVC.id, OneViewReportAttendanceHeroTVC.id, OneViewReportExamCardTitleTVC.id,
                   OneViewReportAttendanceTermRowTVC.id, OneViewReportAttendanceLeaveStatsTVC.id,
                   OneViewReportAttendanceLeaveTVC.id, OneViewReportMessageTVC.id] {
            tableView.register(UINib(nibName: id, bundle: nil), forCellReuseIdentifier: id)
        }
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 100
        tableView.separatorStyle = .none
        tableView.contentInset = UIEdgeInsets(top: 16, left: 0, bottom: 18, right: 0)
        if #available(iOS 15.0, *) { tableView.sectionHeaderTopPadding = 0 }
        refresh.tintColor = OneViewReportExamColor.muted
        refresh.addTarget(self, action: #selector(reloadAll), for: .valueChanged)
        tableView.refreshControl = refresh
    }

    // MARK: - Data

    @objc private func reloadAll() {
        generation += 1
        load([.attendancePercentage, .leaveRequests])
    }

    private func load(_ apis: [OneViewReportAPI]) {
        let current = generation
        for api in apis {
            loading.insert(api)
            switch api {
            case .attendancePercentage:
                attendanceState = nil
                fetch(api, generation: current) { (vc, state: OneViewReportLoadState<OneViewReportAttendancePercentageData>) in
                    vc.attendanceState = state
                }
            case .leaveRequests:
                leaveState = nil
                fetch(api, generation: current) { (vc, state: OneViewReportLoadState<OneViewReportLeaveRequestsData>) in
                    vc.leaveState = state
                }
            default:
                loading.remove(api)
            }
        }
        rebuild()
    }

    private func fetch<T: Codable>(_ api: OneViewReportAPI, generation current: Int,
                                   store: @escaping (OneViewReportAttendanceVC, OneViewReportLoadState<T>) -> Void) {
        OneViewReportService.fetch(api, studentId: studentId, academicYearId: academicYearId,
                                   isOlderYear: isOlderYear) { [weak self] (state: OneViewReportLoadState<T>) in
            guard let self = self, current == self.generation else { return }
            self.loading.remove(api)
            store(self, state)
            if self.loading.isEmpty { self.refresh.endRefreshing() }
            // Show each part as soon as its own answer arrives.
            self.rebuild()
        }
    }

    private func rebuild() {
        var result: [OneViewReportAttendanceSection] = []

        switch attendanceState {
        case .loaded(let data)?:
            // Drop a picked term that is no longer in the data (e.g. after refresh).
            if let term = selectedTerm, !(data.terms ?? []).contains(where: { OneViewReportExamText.clean($0.name) == term }) {
                selectedTerm = nil
            }
            result += OneViewReportAttendanceBuilder.attendanceSections(data, selectedTerm: selectedTerm)
        case .empty?:
            result.append(OneViewReportAttendanceSection(rows: [.message(title: "Attendance".translated(),
                                                                         text: "No attendance marked yet.".translated(), retry: nil)]))
        case .failed(let error)?:
            result.append(OneViewReportAttendanceSection(rows: [.message(title: "Attendance".translated(), text: error, retry: .attendancePercentage)]))
        case nil:
            break
        }

        switch leaveState {
        case .loaded(let data)?:
            result += OneViewReportAttendanceBuilder.leaveSections(data)
        case .empty?:
            result.append(OneViewReportAttendanceSection(header: "Leave requests".translated(),
                                                         rows: [.message(title: "Leave requests".translated(), text: "No leave requests this year.".translated(), retry: nil)]))
        case .failed(let error)?:
            result.append(OneViewReportAttendanceSection(header: "Leave requests".translated(),
                                                         rows: [.message(title: "Leave requests".translated(), text: error, retry: .leaveRequests)]))
        case nil:
            break
        }

        sections = result
        // App loader until both APIs have answered (pull to refresh shows its own spinner).
        if !loading.isEmpty && !refresh.isRefreshing {
            showActivityLoader()
        } else {
            hideActivityLoader()
        }
        tableView.reloadData()
    }

    private func select(term: String?) {
        selectedTerm = term
        rebuild()
    }

    // MARK: - Actions

    @IBAction func backAct(_ sender: UIButton) {
        if let nav = navigationController, nav.viewControllers.first != self {
            nav.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }
}

// MARK: - Table

extension OneViewReportAttendanceVC: UITableViewDataSource, UITableViewDelegate {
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

    private func makeCell(_ row: OneViewReportAttendanceRow, at indexPath: IndexPath) -> UITableViewCell {
        switch row {
        case let .termChips(terms, selected):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportAttendanceTermChipsTVC.id, for: indexPath) as! OneViewReportAttendanceTermChipsTVC
            cell.configure(terms: terms, selected: selected)
            cell.onSelect = { [weak self] term in self?.select(term: term) }
            return cell
        case .hero(let hero):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportAttendanceHeroTVC.id, for: indexPath) as! OneViewReportAttendanceHeroTVC
            cell.configure(hero)
            return cell
        case .cardTitle(let title):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportExamCardTitleTVC.id, for: indexPath) as! OneViewReportExamCardTitleTVC
            cell.configure(title: title, subtitle: "", legend: [], showsDivider: false)
            return cell
        case .term(let item):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportAttendanceTermRowTVC.id, for: indexPath) as! OneViewReportAttendanceTermRowTVC
            cell.configure(item)
            return cell
        case .leaveStats(let stats):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportAttendanceLeaveStatsTVC.id, for: indexPath) as! OneViewReportAttendanceLeaveStatsTVC
            cell.configure(stats)
            return cell
        case .leave(let leave):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportAttendanceLeaveTVC.id, for: indexPath) as! OneViewReportAttendanceLeaveTVC
            cell.configure(leave)
            return cell
        case let .message(title, text, retry):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportMessageTVC.id, for: indexPath) as! OneViewReportMessageTVC
            cell.configure(title: title, message: text, canRetry: retry != nil)
            return cell
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if case let .message(_, _, retry?) = sections[indexPath.section].rows[indexPath.row] {
            load([retry])
        }
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        guard let title = sections[section].header else { return nil }
        let header = OneViewReportExamCellFactory.headerView(title)
        // Count on the right of "LEAVE REQUESTS".
        if let note = sections[section].headerNote, let titleLabel = header.subviews.first as? UILabel {
            let noteLabel = UILabel()
            noteLabel.translatesAutoresizingMaskIntoConstraints = false
            noteLabel.text = note
            noteLabel.font = .systemFont(ofSize: 13)
            noteLabel.textColor = OneViewReportExamColor.muted
            header.addSubview(noteLabel)
            NSLayoutConstraint.activate([
                noteLabel.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: -16),
                noteLabel.firstBaselineAnchor.constraint(equalTo: titleLabel.firstBaselineAnchor)
            ])
        }
        return header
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
