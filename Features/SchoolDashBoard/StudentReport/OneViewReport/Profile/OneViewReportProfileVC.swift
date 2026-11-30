//
//  OneViewReportProfileVC.swift
//  School Chimes
//
//  One View Report → Profile: every profile field (API 1, profile) grouped into cards.
//  Empty fields are hidden by default; sections with nothing filled are listed in the
//  "Not filled in yet" card. "Show empty fields" shows every field with "—".
//
//  Opened from the One View Report screen with the profile it already loaded;
//  when `profile` is nil the page loads it itself.
//  Layout: OneViewReportProfileVC.xib (fixed header + table) and the OneViewReportProfile*TVC XIBs.
//

import UIKit

final class OneViewReportProfileVC: UIViewController {

    // MARK: - Input (set before presenting)
    var studentId = ""
    var academicYearId = ""
    var isOlderYear = false
    /// Shown in the header until the profile is available.
    var studentName = ""
    var classSection = ""
    /// Profile already loaded by the One View Report screen (optional).
    var profile: OneViewReportProfileData?

    // MARK: - Outlets
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!

    // MARK: - State
    private var showEmpty = false
    private var sections: [[OneViewReportProfileRow]] = []

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        titleLabel.text = "Profile".translated()
        backButton.accessibilityLabel = "Back".translated()
        setupTable()
        updateSubtitle()

        if profile != nil {
            rebuild()
        } else {
            load()
        }
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // The loader lives on the window: never leave it behind when this screen goes away mid-load.
        hideActivityLoader()
    }

    private func setupTable() {
        for id in [OneViewReportProfileToggleTVC.id, OneViewReportProfileTitleTVC.id,
                   OneViewReportProfileFieldTVC.id, OneViewReportProfileHiddenTVC.id] {
            tableView.register(UINib(nibName: id, bundle: nil), forCellReuseIdentifier: id)
        }
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 52
        tableView.separatorStyle = .none
        tableView.contentInset = UIEdgeInsets(top: 16, left: 0, bottom: 18, right: 0)
        if #available(iOS 15.0, *) { tableView.sectionHeaderTopPadding = 0 }
    }

    // MARK: - Data

    private func load() {
        tableView.isHidden = true
        showActivityLoader()
        OneViewReportService.fetch(.profile, studentId: studentId, academicYearId: academicYearId,
                                   isOlderYear: isOlderYear) { [weak self] (state: OneViewReportLoadState<OneViewReportProfileData>) in
            guard let self = self else { return }
            self.hideActivityLoader()
            switch state {
            case .loaded(let data):
                self.profile = data
                self.updateSubtitle()
                self.rebuild()
            case .empty:
                self.showMessage(title: "Profile".translated(), text: "No profile details found for this student.".translated(), canRetry: false)
            case .failed(let error):
                self.showMessage(title: "Profile".translated(), text: error, canRetry: true)
            }
        }
    }

    /// Whole-page empty / error state, centred on the screen (tap to retry when `canRetry`).
    private func showMessage(title: String, text: String, canRetry: Bool) {
        sections = []
        tableView.setOneViewReportEmptyState(title: title, message: text, onTap: canRetry ? { [weak self] in self?.load() } : nil)
        tableView.isHidden = false
        tableView.reloadData()
    }

    private func updateSubtitle() {
        let header = profile.map(OneViewReportProfile.init)
        let name = [header?.name, studentName].compactMap { $0 }.first { !$0.isEmpty } ?? ""
        let cls = [header?.classSection, classSection].compactMap { $0 }.first { !$0.isEmpty } ?? ""
        subtitleLabel.text = [name, cls].filter { !$0.isEmpty }.joined(separator: " · ")
        subtitleLabel.isHidden = subtitleLabel.text?.isEmpty ?? true
    }

    /// Builds the table: switch card, one card per section, then the "Not filled in yet" card.
    private func rebuild() {
        guard let profile = profile else { return }
        let groups = OneViewReportProfileGroup.groups(from: profile)
        let total = groups.reduce(0) { $0 + $1.fields.count }
        let filled = groups.reduce(0) { $0 + $1.filledFields.count }

        var result: [[OneViewReportProfileRow]] = [[.toggle(filled: filled, total: total, isOn: showEmpty)]]
        var hidden: [OneViewReportProfileHiddenGroup] = []

        for group in groups {
            var fields = showEmpty ? group.fields : group.filledFields
            if fields.isEmpty {
                if !showEmpty {
                    hidden.append(OneViewReportProfileHiddenGroup(title: group.title, count: group.fields.count))
                    continue
                }
                // A section without any rows (e.g. no siblings) still shows one "—" line.
                fields = [OneViewReportProfileField(label: "Not added".translated(), value: "")]
            }
            var rows: [OneViewReportProfileRow] = [.groupTitle(group.title)]
            for (index, field) in fields.enumerated() {
                rows.append(.field(field, isLast: index == fields.count - 1))
            }
            result.append(rows)
        }
        if !hidden.isEmpty {
            result.append([.hidden(hidden)])
        }

        sections = result
        tableView.setOneViewReportEmptyState(title: nil)
        tableView.isHidden = false
        tableView.reloadData()
    }

    // MARK: - Actions

    @IBAction func backAct(_ sender: UIButton) {
        if let nav = navigationController, nav.viewControllers.first != self {
            nav.popViewController(animated: true)
        } else {
            dismiss(animated: true)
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
}

// MARK: - Table

extension OneViewReportProfileVC: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int { sections.count }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { sections[section].count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch sections[indexPath.section][indexPath.row] {
        case let .toggle(filled, total, isOn):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportProfileToggleTVC.id, for: indexPath) as! OneViewReportProfileToggleTVC
            cell.configure(filled: filled, total: total, isOn: isOn)
            cell.onToggle = { [weak self] isOn in
                self?.showEmpty = isOn
                self?.rebuild()
            }
            return cell
        case .groupTitle(let title):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportProfileTitleTVC.id, for: indexPath) as! OneViewReportProfileTitleTVC
            cell.configure(title)
            return cell
        case let .field(field, isLast):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportProfileFieldTVC.id, for: indexPath) as! OneViewReportProfileFieldTVC
            cell.configure(field, isLast: isLast)
            cell.onCall = { [weak self] phone in self?.call(phone) }
            return cell
        case .hidden(let groups):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportProfileHiddenTVC.id, for: indexPath) as! OneViewReportProfileHiddenTVC
            cell.configure(groups)
            return cell
        }
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat { .leastNonzeroMagnitude }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat { .leastNonzeroMagnitude }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? { nil }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? { nil }
}
