//
//  OneViewReportPageVC.swift
//  School Chimes
//
//  Base class of the One View Report detail pages (Transport, Hostel, Certificates, Well-being):
//  fixed blue header (back, title, "name · class"), the list, the app loader and pull to refresh.
//  Subclasses give the title, register their cells, load their data and fill the table.
//  Each subclass has its own XIB with these outlets connected.
//

import UIKit

class OneViewReportPageVC: UIViewController {

    // MARK: - Input (set before presenting)
    var studentId = ""
    var academicYearId = ""
    var isOlderYear = false
    /// Fee category from the student list, sent to the fee APIs ("" = API default).
    var feeCategoryId = ""
    var studentName = ""
    var classSection = ""

    // MARK: - Outlets
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!

    let refresh = UIRefreshControl()
    /// Bumped on every reload so answers of an older request are ignored.
    private(set) var generation = 0

    /// Header title ("Transport", …).
    var pageTitle: String { "" }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        titleLabel.text = pageTitle
        subtitleLabel.text = [studentName, classSection].filter { !$0.isEmpty }.joined(separator: " · ")
        subtitleLabel.isHidden = subtitleLabel.text?.isEmpty ?? true
        backButton.accessibilityLabel = "Back".translated()

        tableView.register(UINib(nibName: OneViewReportMessageTVC.id, bundle: nil), forCellReuseIdentifier: OneViewReportMessageTVC.id)
        registerCells()
        tableView.dataSource = self as? UITableViewDataSource
        tableView.delegate = self as? UITableViewDelegate
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 100
        tableView.separatorStyle = .none
        tableView.contentInset = UIEdgeInsets(top: 16, left: 0, bottom: 18, right: 0)
        if #available(iOS 15.0, *) { tableView.sectionHeaderTopPadding = 0 }
        refresh.tintColor = OneViewReportExamColor.muted
        refresh.addTarget(self, action: #selector(pullToRefresh), for: .valueChanged)
        tableView.refreshControl = refresh

        reload()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // The loader lives on the window: never leave it behind when this screen goes away mid-load.
        hideActivityLoader()
    }

    // MARK: - For subclasses

    /// Register the page's cells (the message cell is already registered).
    func registerCells() {}

    /// Load (or reload) the page's data. Call `beginLoading()` first.
    func reload() {}

    /// Starts a new load: the app loader shows unless pull to refresh is running.
    @discardableResult
    func beginLoading() -> Int {
        generation += 1
        if !refresh.isRefreshing { showActivityLoader() }
        return generation
    }

    /// Ends a load started with `beginLoading()` (call once every API of the load has answered).
    func endLoading() {
        hideActivityLoader()
        refresh.endRefreshing()
    }

    /// Calls one API for this student and year; `completion` runs on the main queue only
    /// when no newer load has started meanwhile.
    func fetch<T: Codable>(_ api: OneViewReportAPI, generation current: Int, extraParams: [String: Any] = [:],
                           completion: @escaping (OneViewReportLoadState<T>) -> Void) {
        OneViewReportService.fetch(api, studentId: studentId, academicYearId: academicYearId,
                                   isOlderYear: isOlderYear, feeCategoryId: feeCategoryId, extraParams: extraParams) { [weak self] (state: OneViewReportLoadState<T>) in
            guard let self = self, current == self.generation else { return }
            completion(state)
        }
    }

    /// Error / empty card (OneViewReportMessageTVC).
    func messageCell(title: String, text: String, canRetry: Bool, at indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportMessageTVC.id, for: indexPath) as! OneViewReportMessageTVC
        cell.configure(title: title, message: text, canRetry: canRetry)
        return cell
    }

    /// Small uppercase title above a card, with an optional note on the right ("2 certificates").
    func sectionHeader(_ title: String, note: String? = nil) -> UIView {
        let header = OneViewReportExamCellFactory.headerView(title)
        guard let note = note, let titleLabel = header.subviews.first as? UILabel else { return header }
        let noteLabel = UILabel()
        noteLabel.translatesAutoresizingMaskIntoConstraints = false
        noteLabel.text = note
        noteLabel.font = .systemFont(ofSize: 12)
        noteLabel.textColor = OneViewReportExamColor.muted
        header.addSubview(noteLabel)
        NSLayoutConstraint.activate([
            noteLabel.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: -16),
            noteLabel.firstBaselineAnchor.constraint(equalTo: titleLabel.firstBaselineAnchor)
        ])
        return header
    }

    // MARK: - Actions

    @objc private func pullToRefresh() {
        reload()
    }

    @IBAction func backAct(_ sender: UIButton) {
        if let nav = navigationController, nav.viewControllers.first != self {
            nav.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }
}
