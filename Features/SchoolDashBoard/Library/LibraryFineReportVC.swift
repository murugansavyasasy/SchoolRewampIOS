//
//  LibraryFineReportVC.swift
//  School Chimes
//
//  Fine report (design page 8): a search box, the net-collected summary and
//  the list of payments, newest first.
//
//  The API returns amounts already formatted in the school's currency, so the
//  totals are parsed back out of those strings and re-formatted with the same
//  symbol. Search runs on the device; the API has no query parameter.
//
//  The token is handed in by the caller: staff token on the school side,
//  child token on the parent side.
//
//  Layout: LibraryFineReportVC.xib, LibraryFineCell.xib, LibrarySectionHeaderView.xib
//  APIs: lms/api/library/book-reports/fine-amount-report
//        lms/api/library-payment-details
//

import UIKit

final class LibraryFineReportVC: UIViewController {

    // MARK: - Configuration
    var token: String = ""
    var subtitle: String = ""
    var audience: LibraryAudience = .staff

    // MARK: - Outlets
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var searchContainerView: UIView!
    @IBOutlet weak var searchIconImageView: UIImageView!
    @IBOutlet weak var searchField: UITextField!

    @IBOutlet weak var summaryCardView: UIView!
    @IBOutlet weak var summaryCaptionLabel: UILabel!
    @IBOutlet weak var netCollectedLabel: UILabel!
    @IBOutlet weak var summaryDividerView: UIView!
    @IBOutlet weak var finesChargedCaptionLabel: UILabel!
    @IBOutlet weak var finesChargedValueLabel: UILabel!
    @IBOutlet weak var discountsCaptionLabel: UILabel!
    @IBOutlet weak var discountsValueLabel: UILabel!
    @IBOutlet weak var paymentCountLabel: UILabel!

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var emptyLabel: UILabel!

    // MARK: - Data
    private var fines: [LibraryFine] = []
    private var visibleFines: [LibraryFine] = []
    private let refreshControl = UIRefreshControl()

    /// Drives the currency formatting of the amounts. The API defaults it to 1.
    private var countryId: String? {
        let id = UserDefaults.standard.string(forKey: DefaultsKeys.countryId)
        return (id?.isEmpty == false) ? id : nil
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupHeader()
        setupSummaryCard()
        setupTable()
        reloadData()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    // MARK: - Setup

    private func setupHeader() {
        titleLabel.text = "Fine report".translated()
        searchField.placeholder = "Search student, staff or book".translated()
        searchField.addTarget(self, action: #selector(searchChanged), for: .editingChanged)
        searchField.delegate = self
        searchContainerView.layer.cornerRadius = 14
        searchIconImageView.tintColor = .secondaryLabel
    }

    private func setupSummaryCard() {
        summaryCardView.layer.cornerRadius = 16
        summaryCardView.backgroundColor = UIColor.libraryAvatarBackground
        summaryDividerView.backgroundColor = UIColor.white.withAlphaComponent(0.18)
        summaryCaptionLabel.text = "NET COLLECTED".translated()
        finesChargedCaptionLabel.text = "Fines charged".translated()
        discountsCaptionLabel.text = "Discounts given".translated()
    }

    private func setupTable() {
        tableView.register(UINib(nibName: LibraryFineCell.id, bundle: nil),
                           forCellReuseIdentifier: LibraryFineCell.id)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 220
        tableView.sectionHeaderHeight = UITableView.automaticDimension
        tableView.estimatedSectionHeaderHeight = 38
        // A grouped table reserves padding above the section header; the
        // "PAYMENTS" row should sit right under the summary card.
        if #available(iOS 15.0, *) { tableView.sectionHeaderTopPadding = 0 }
        tableView.contentInset.top = 0
        refreshControl.addTarget(self, action: #selector(reloadData), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }

    // MARK: - Data

    @objc private func reloadData() {
        if #available(iOS 15.0, *) { showActivityLoader() }
      
        
        LibraryService.shared.fineAmountReport(token: token) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                if #available(iOS 15.0, *) { self.hideActivityLoader() }
                self.refreshControl.endRefreshing()

                switch result {
                case .success(let response):
                    self.fines = response.data ?? []
                    self.applyFilters(emptyMessage: response.message)
                case .failure(let error):
                    self.fines = []
                    self.applyFilters(emptyMessage: error.localizedDescription)
                }
            }
        }
    }

    private func applyFilters(emptyMessage: String? = nil) {
        let query = (searchField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        visibleFines = query.isEmpty ? fines : fines.filter { $0.searchableText.contains(query) }

        updateSummary()
        tableView.reloadData()

        if visibleFines.isEmpty {
            let fallback = fines.isEmpty
                ? "No fine records found.".translated()
                : "No payments match this search.".translated()
            emptyLabel.text = (emptyMessage?.isEmpty == false && fines.isEmpty) ? emptyMessage : fallback
            emptyLabel.isHidden = false
        } else {
            emptyLabel.isHidden = true
        }
    }

    /// Net collected = fines charged − discounts given, over the visible rows.
    private func updateSummary() {
        let charged = visibleFines.reduce(0) { $0 + $1.fineValue }
        let discounts = visibleFines.reduce(0) { $0 + $1.discountValue }
        let symbol = LibraryCurrency.symbol(in: visibleFines.flatMap { [$0.fine_amount, $0.discount_amount] })

        netCollectedLabel.text = LibraryCurrency.format(max(charged - discounts, 0), symbol: symbol)
        finesChargedValueLabel.text = LibraryCurrency.format(charged, symbol: symbol)
        discountsValueLabel.text = LibraryCurrency.format(discounts, symbol: symbol)

        let count = visibleFines.count
        paymentCountLabel.text = String(format: count == 1 ? "%d payment".translated() : "%d payments".translated(), count)
    }

    // MARK: - Actions

    @IBAction func backAction(_ sender: UIButton) {
        dismiss(animated: true)
    }

    @objc private func searchChanged() {
        applyFilters()
    }
}

// MARK: - UITableViewDataSource / Delegate

extension LibraryFineReportVC: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        visibleFines.count
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        guard !visibleFines.isEmpty else { return nil }
        return LibrarySectionHeaderView.make(title: "PAYMENTS".translated(),
                                             detail: "Newest first".translated())
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: LibraryFineCell.id, for: indexPath)
        guard let fineCell = cell as? LibraryFineCell, indexPath.row < visibleFines.count else { return cell }

        let fine = visibleFines[indexPath.row]
        fineCell.configure(with: fine, audience: audience)
        fineCell.onReceiptTap = { [weak self] in
            guard let self else { return }
            LibraryReceiptPresenter.present(fine: fine, token: self.token, from: self)
        }
        return fineCell
    }
}

// MARK: - UITextFieldDelegate

extension LibraryFineReportVC: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
