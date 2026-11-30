//
//  OneViewReportExamVC.swift
//  School Chimes
//
//  One View Report → Exam (API 9, exam-analytics), with two tabs:
//    Overview – latest exam, average / rank / vs class / trend, score trend chart, exam and term cards
//    Subjects – strongest / weakest / improving subjects, subjects across exams, subject analysis
//  Tapping an exam card opens OneViewReportExamDetailVC. Pull to refresh reloads.
//  Layout: OneViewReportExamVC.xib (fixed header + table) and the OneViewReportExam*TVC XIBs.
//

import UIKit

final class OneViewReportExamVC: UIViewController {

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
    private var data: OneViewReportExamAnalyticsData?
    private var selectedTab: OneViewReportExamTab = .overview
    /// Exam selected in the score trend chart (latest exam by default).
    private var trendIndex: Int?
    private var sections: [OneViewReportExamSection] = []
    private let refresh = UIRefreshControl()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        titleLabel.text = "Exam".translated()
        subtitleLabel.text = [studentName, classSection].filter { !$0.isEmpty }.joined(separator: " · ")
        subtitleLabel.isHidden = subtitleLabel.text?.isEmpty ?? true
        backButton.accessibilityLabel = "Back".translated()
        setupTable()
        load()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // The loader lives on the window: never leave it behind when this screen goes away mid-load.
        hideActivityLoader()
    }

    private func setupTable() {
        OneViewReportExamCellFactory.register(in: tableView)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 120
        tableView.separatorStyle = .none
        tableView.contentInset = UIEdgeInsets(top: 16, left: 0, bottom: 18, right: 0)
        if #available(iOS 15.0, *) { tableView.sectionHeaderTopPadding = 0 }
        refresh.tintColor = OneViewReportExamColor.muted
        refresh.addTarget(self, action: #selector(pullToRefresh), for: .valueChanged)
        tableView.refreshControl = refresh
    }

    // MARK: - Data

    @objc private func pullToRefresh() {
        load()
    }

    private func load() {
        if !refresh.isRefreshing {
            tableView.isHidden = true
            showActivityLoader()
        }
        OneViewReportService.fetch(.examAnalytics, studentId: studentId, academicYearId: academicYearId,
                                   isOlderYear: isOlderYear) { [weak self] (state: OneViewReportLoadState<OneViewReportExamAnalyticsData>) in
            guard let self = self else { return }
            self.hideActivityLoader()
            self.refresh.endRefreshing()
            switch state {
            case .loaded(let data):
                self.data = data
                self.trendIndex = nil
                self.rebuild()
            case .empty:
                self.showMessage(title: "Exam".translated(), text: "No exam results for this year yet.".translated(), canRetry: false)
            case .failed(let error):
                self.showMessage(title: "Exam".translated(), text: error, canRetry: true)
            }
        }
    }

    /// Whole-page empty / error state, centred on the screen (tap to retry when `canRetry`).
    private func showMessage(title: String, text: String, canRetry: Bool) {
        data = nil
        sections = []
        tableView.setOneViewReportEmptyState(title: title, message: text, onTap: canRetry ? { [weak self] in self?.load() } : nil)
        tableView.isHidden = false
        tableView.reloadData()
    }

    private func rebuild() {
        guard let data = data else { return }
        let builder = OneViewReportExamBuilder(data: data)
        if trendIndex == nil {
            trendIndex = max(builder.trendChart().labels.count - 1, 0)
        }
        sections = selectedTab == .overview ? builder.overviewSections() : builder.subjectsSections()
        tableView.setOneViewReportEmptyState(title: nil)
        tableView.isHidden = false
        tableView.reloadData()
    }

    private var factory: OneViewReportExamCellFactory {
        var factory = OneViewReportExamCellFactory()
        factory.selectedTab = selectedTab
        factory.selectedTrendIndex = trendIndex ?? 0
        factory.showsOlderBars = (data?.charts?.subject_by_exam?.series?.count ?? 0) > 1
        factory.onTab = { [weak self] tab in self?.select(tab) }
        factory.onTrendSelect = { [weak self] index in self?.trendIndex = index }
        return factory
    }

    private func select(_ newTab: OneViewReportExamTab) {
        guard newTab != selectedTab else { return }
        selectedTab = newTab
        rebuild()
        tableView.setContentOffset(CGPoint(x: 0, y: -tableView.adjustedContentInset.top), animated: false)
    }

    // MARK: - Actions

    @IBAction func backAct(_ sender: UIButton) {
        if let nav = navigationController, nav.viewControllers.first != self {
            nav.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }

    private func openDetail(_ exam: OneViewReportExamResult) {
        let vc = OneViewReportExamDetailVC(nibName: nil, bundle: nil)
        vc.exam = exam
        vc.studentName = studentName
        if let nav = navigationController {
            nav.pushViewController(vc, animated: true)
        } else {
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)
        }
    }
}

// MARK: - Table

extension OneViewReportExamVC: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int { sections.count }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { sections[section].rows.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        factory.cell(for: sections[indexPath.section], at: indexPath, in: tableView)
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        switch sections[indexPath.section].rows[indexPath.row] {
        case .examCard(let card):
            if let exam = card.exam { openDetail(exam) }
        case .message(_, _, true):
            load()   // a section's error card inside the page
        default:
            break
        }
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        sections[section].header.map { OneViewReportExamCellFactory.headerView($0) }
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
