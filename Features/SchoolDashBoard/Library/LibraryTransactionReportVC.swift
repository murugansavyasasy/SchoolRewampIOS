//
//  LibraryTransactionReportVC.swift
//  School Chimes
//
//  Transaction history (design page 5): search, status chips, and the
//  transactions grouped by the month they were issued in.
//
//  The status chips, the search and the grouping are applied on the device.
//  The date filter is server side and live: every change to the segment, the
//  toggle or either picker re-requests immediately.
//  `date_filter_type` only picks which column `from_date` / `to_date` apply
//  to, so the three always travel together; with the toggle off none are sent
//  and the API returns the full list.
//
//  The token is handed in by the caller: staff token on the school side,
//  child token on the parent side.
//
//  Layout: LibraryTransactionReportVC.xib, LibraryTransactionCell.xib,
//          LibrarySectionHeaderView.xib
//  API: lms/api/library/book-reports/transaction-history
//

import UIKit

final class LibraryTransactionReportVC: UIViewController {

    // MARK: - Configuration
    var token: String = ""
    var subtitle: String = ""

    // MARK: - Outlets
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var searchContainerView: UIView!
    @IBOutlet weak var searchIconImageView: UIImageView!
    @IBOutlet weak var searchField: UITextField!
    @IBOutlet weak var chipsStackView: UIStackView!
    @IBOutlet weak var filterButton: UIButton!
    /// Arranged subview of the stack below the header — hiding this collapses
    /// the space. Hiding the card inside it would not.
    @IBOutlet weak var filterPanelContainer: UIView!
    @IBOutlet weak var filterPanelView: UIView!
    @IBOutlet weak var dateFilterSegmentedControl: UISegmentedControl!
    @IBOutlet weak var dateRangeLabel: UILabel!
    @IBOutlet weak var dateRangeSwitch: UISwitch!
    @IBOutlet weak var dateRangeStack: UIStackView!
    @IBOutlet weak var fromCaptionLabel: UILabel!
    @IBOutlet weak var toCaptionLabel: UILabel!
    @IBOutlet weak var fromDatePicker: UIDatePicker!
    @IBOutlet weak var toDatePicker: UIDatePicker!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var emptyLabel: UILabel!

    // MARK: - Filters
    /// `nil` means "All".
    private var selectedStatus: LibraryTransactionStatus?
    private var chipButtons: [UIButton] = []
    /// Parallel to `chipButtons`; index 0 is "All" (nil).
    private var chipStatuses: [LibraryTransactionStatus?] = [nil]
    private var dateFilterType: LibraryDateFilterType = .created
    /// The range is only sent while the toggle is on.
    private var isDateRangeOn: Bool { dateRangeSwitch?.isOn == true }

    // MARK: - Data
    private var transactions: [LibraryTransaction] = []
    private var groups: [LibraryTransactionGroup] = []
    /// Responses from superseded requests are ignored.
    private var requestNumber = 0
    private let refreshControl = UIRefreshControl()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupHeader()
        rebuildChips()
        setupFilterPanel()
        setupTable()
        reloadData()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    // MARK: - Setup

    private func setupHeader() {
        titleLabel.text = "Transaction history".translated()
        searchField.placeholder = "Search book, barcode or borrower".translated()
        searchField.addTarget(self, action: #selector(searchChanged), for: .editingChanged)
        searchField.delegate = self
        searchContainerView.layer.cornerRadius = 14
        searchIconImageView.tintColor = .secondaryLabel
    }

    /// Chips are rebuilt from the response: "All" plus only the statuses the
    /// API actually returned, so there are never empty tabs.
    private func rebuildChips() {
        chipsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        chipStatuses = [nil] + presentStatuses

        chipButtons = chipStatuses.indices.map { index in
            let button = UIButton(type: .custom)
            button.tag = index
            button.layer.cornerRadius = 18
            button.layer.borderWidth = 1
            button.heightAnchor.constraint(equalToConstant: 36).isActive = true
            button.addTarget(self, action: #selector(chipTapped(_:)), for: .touchUpInside)
            chipsStackView.addArrangedSubview(button)
            return button
        }
        // Trailing spacer keeps the chips left aligned.
        chipsStackView.addArrangedSubview(UIView())
        updateChips()
    }

    /// Statuses present in the current response, in the API's own order.
    private var presentStatuses: [LibraryTransactionStatus] {
        LibraryTransactionStatus.allCases.filter { status in
            transactions.contains { $0.statusKind == status }
        }
    }

    private func setupFilterPanel() {
        // Open on arrival; the header icon closes it and opens it again.
        filterPanelContainer.isHidden = false
        filterPanelView.layer.cornerRadius = 14
        LibraryCardStyle.applyCard(to: filterPanelView)

        for (index, type) in LibraryDateFilterType.allCases.enumerated()
        where index < dateFilterSegmentedControl.numberOfSegments {
            dateFilterSegmentedControl.setTitle(type.title, forSegmentAt: index)
        }
        dateFilterSegmentedControl.selectedSegmentTintColor = UIColor.backGroundClr
        dateFilterSegmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.white,
                                                           .font: UIFont.systemFont(ofSize: 13, weight: .semibold)], for: .selected)
        dateFilterSegmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.label,
                                                           .font: UIFont.systemFont(ofSize: 13)], for: .normal)

        fromCaptionLabel.text = "From".translated()
        toCaptionLabel.text = "To".translated()
        // A month back to today is a sensible starting range.
        toDatePicker.date = Date()
        fromDatePicker.date = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
        toDatePicker.minimumDate = fromDatePicker.date

        dateRangeLabel.text = "Filter by date range".translated()
        dateRangeSwitch.onTintColor = UIColor.backGroundClr
        // Pickers only matter once the range is switched on.
        dateRangeStack.isHidden = !dateRangeSwitch.isOn
        updateFilterButtonState()
    }

    /// Tints the header icon while a date range is in force.
    private func updateFilterButtonState() {
        filterButton.tintColor = isDateRangeOn ? UIColor.systemOrange : .white
    }

    private func setupTable() {
        tableView.register(UINib(nibName: LibraryTransactionCell.id, bundle: nil),
                           forCellReuseIdentifier: LibraryTransactionCell.id)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 210
        tableView.sectionHeaderHeight = UITableView.automaticDimension
        tableView.estimatedSectionHeaderHeight = 38
        // A grouped table reserves padding above every section header; the
        // design has the first month sitting right under the chips.
        if #available(iOS 15.0, *) { tableView.sectionHeaderTopPadding = 0 }
        tableView.contentInset.top = 0
        refreshControl.addTarget(self, action: #selector(reloadData), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }

    // MARK: - Data

    @objc private func reloadData() {
        if #available(iOS 15.0, *) { showActivityLoader() }
        requestNumber += 1
        let currentRequest = requestNumber

        LibraryService.shared.transactionHistory(
            token: token,
            dateFilterType: dateFilterType,
            fromDate: isDateRangeOn ? fromDatePicker.date : nil,
            toDate: isDateRangeOn ? toDatePicker.date : nil
        ) { [weak self] result in
            DispatchQueue.main.async {
                guard let self, currentRequest == self.requestNumber else { return }
                if #available(iOS 15.0, *) { self.hideActivityLoader() }
                self.refreshControl.endRefreshing()

                switch result {
                case .success(let response):
                    self.transactions = response.data ?? []
                    self.applyFilters(emptyMessage: response.message)
                case .failure(let error):
                    self.transactions = []
                    self.applyFilters(emptyMessage: error.localizedDescription)
                }
            }
        }
    }

    /// Applies the chip + search, then buckets what is left by month.
    private func applyFilters(emptyMessage: String? = nil) {
        let query = (searchField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        let filtered = transactions.filter { item in
            if let selectedStatus, item.statusKind != selectedStatus { return false }
            return query.isEmpty || item.searchableText.contains(query)
        }
        groups = filtered.groupedByIssuedMonth()

        // A status that vanished from the response must not stay selected.
        if let selectedStatus, !presentStatuses.contains(selectedStatus) {
            self.selectedStatus = nil
        }
        rebuildChips()
        tableView.reloadData()

        if filtered.isEmpty {
            let fallback = transactions.isEmpty
                ? "No library transactions found.".translated()
                : "No transactions match this filter.".translated()
            emptyLabel.text = (emptyMessage?.isEmpty == false && transactions.isEmpty) ? emptyMessage : fallback
            emptyLabel.isHidden = false
        } else {
            emptyLabel.isHidden = true
        }
    }

    private func updateChips() {
        for button in chipButtons {
            guard button.tag < chipStatuses.count else { continue }
            let status = chipStatuses[button.tag]
            let count = status == nil
                ? transactions.count
                : transactions.filter { $0.statusKind == status }.count
            let isSelected = status == selectedStatus

            let title = NSMutableAttributedString(
                string: status?.title ?? "All".translated(),
                attributes: [.foregroundColor: isSelected ? UIColor.white : UIColor.label,
                             .font: UIFont.systemFont(ofSize: 14, weight: .semibold)]
            )
            title.append(NSAttributedString(
                string: "  \(count)",
                attributes: [.foregroundColor: isSelected ? UIColor.white.withAlphaComponent(0.7) : UIColor.secondaryLabel,
                             .font: UIFont.systemFont(ofSize: 14)]
            ))
            button.setAttributedTitle(title, for: .normal)
            button.backgroundColor = isSelected ? UIColor.libraryAvatarBackground : .secondarySystemGroupedBackground
            button.layer.borderColor = isSelected
                ? UIColor.clear.cgColor
                : UIColor.separator.withAlphaComponent(0.35).cgColor
            button.contentEdgeInsets = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        }
    }

    // MARK: - Actions

    @IBAction func backAction(_ sender: UIButton) {
        dismiss(animated: true)
    }

    @IBAction func toggleFilterPanel(_ sender: UIButton) {
        UIView.animate(withDuration: 0.2) {
            self.filterPanelContainer.isHidden.toggle()
            self.view.layoutIfNeeded()
        }
    }

    @IBAction func dateTypeChanged(_ sender: UISegmentedControl) {
        dateFilterType = LibraryDateFilterType.allCases[sender.selectedSegmentIndex]
        reloadData()
    }

    @IBAction func dateSwitchChanged(_ sender: UISwitch) {
        UIView.animate(withDuration: 0.2) {
            self.dateRangeStack.isHidden = !sender.isOn
            self.view.layoutIfNeeded()
        }
        updateFilterButtonState()
        reloadData()
    }

    @IBAction func dateChanged(_ sender: UIDatePicker) {
        // to_date can never be before from_date
        toDatePicker.minimumDate = fromDatePicker.date
        if toDatePicker.date < fromDatePicker.date { toDatePicker.date = fromDatePicker.date }
        reloadData()
    }

    @objc private func chipTapped(_ sender: UIButton) {
        guard sender.tag < chipStatuses.count else { return }
        selectedStatus = chipStatuses[sender.tag]
        applyFilters()
    }

    @objc private func searchChanged() {
        applyFilters()
    }
}

// MARK: - UITableViewDataSource / Delegate

extension LibraryTransactionReportVC: UITableViewDataSource, UITableViewDelegate {

    func numberOfSections(in tableView: UITableView) -> Int { groups.count }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        groups[section].transactions.count
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let group = groups[section]
        let count = group.transactions.count
        let detail = String(format: count == 1 ? "%d transaction".translated() : "%d transactions".translated(), count)
        return LibrarySectionHeaderView.make(title: group.title, detail: detail)
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: LibraryTransactionCell.id, for: indexPath)
        if let cell = cell as? LibraryTransactionCell {
            cell.configure(with: groups[indexPath.section].transactions[indexPath.row])
        }
        return cell
    }
}

// MARK: - UITextFieldDelegate

extension LibraryTransactionReportVC: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
