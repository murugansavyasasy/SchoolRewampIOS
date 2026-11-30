//
//  LibraryIssuedBooksVC.swift
//  School Chimes
//
//  Issued books list (design pages 2 and 3). One screen for both sides — the
//  audience is fixed by the login, so there is no student / staff switch:
//    • school side  → `.staff`    with the staff token
//    • parent side  → `.students` with the child token
//
//  Search and the All / Overdue / Due in 7 days chips filter the loaded list
//  on the device; the API has no parameters for either.
//
//  Layout: LibraryIssuedBooksVC.xib, LibraryBorrowerCell.xib, LibraryBookRowView.xib
//  API: lms/api/library/issued-book-list-staff
//       lms/api/library/issued-book-list-students
//

import UIKit

final class LibraryIssuedBooksVC: UIViewController {

    // MARK: - Configuration
    var audience: LibraryAudience = .staff
    var token: String = ""
    /// Handed over by the home screen so the list does not reload what it already has.
    var preloadedMembers: [LibraryMember]?

    // MARK: - Outlets
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var searchContainerView: UIView!
    @IBOutlet weak var searchIconImageView: UIImageView!
    @IBOutlet weak var searchField: UITextField!
    @IBOutlet weak var chipsStackView: UIStackView!
    @IBOutlet weak var summaryLabel: UILabel!
    @IBOutlet weak var sortLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var emptyLabel: UILabel!

    // MARK: - Filters
    private enum Filter: Int, CaseIterable {
        case all, overdue, dueSoon

        var title: String {
            switch self {
            case .all:     return "All".translated()
            case .overdue: return "Overdue".translated()
            case .dueSoon: return "Due in 7 days".translated()
            }
        }
    }

    private var selectedFilter: Filter = .all
    private var chipButtons: [UIButton] = []

    // MARK: - Data
    private var members: [LibraryMember] = []
    private var visibleMembers: [LibraryMember] = []
    private let refreshControl = UIRefreshControl()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupHeader()
        setupChips()
        setupTable()

        if let preloadedMembers {
            members = preloadedMembers
            applyFilters()
        } else {
            reloadData()
        }
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    // MARK: - Setup

    private func setupHeader() {
        titleLabel.text = "Issued books".translated()
        searchField.placeholder = audience.searchPlaceholder
        searchField.addTarget(self, action: #selector(searchChanged), for: .editingChanged)
        searchField.returnKeyType = .search
        searchField.delegate = self
        searchContainerView.layer.cornerRadius = 14
        searchIconImageView.tintColor = .secondaryLabel
        sortLabel.text = "Most urgent first".translated()
    }

    private func setupChips() {
        chipButtons = Filter.allCases.map { filter in
            // .custom, not .system — a system button repaints attributed titles
            // with its tint and the unselected chips would come out blue.
            let button = UIButton(type: .custom)
            button.tag = filter.rawValue
            button.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
            button.layer.cornerRadius = 18
            button.layer.borderWidth = 1
            button.heightAnchor.constraint(equalToConstant: 36).isActive = true
            button.addTarget(self, action: #selector(chipTapped(_:)), for: .touchUpInside)
            chipsStackView.addArrangedSubview(button)
            return button
        }
        // Trailing spacer keeps the chips left aligned.
        chipsStackView.addArrangedSubview(UIView())
        // Title them straight away — otherwise they are zero-width circles
        // until the first response lands.
        updateChips()
    }

    private func setupTable() {
        tableView.register(UINib(nibName: LibraryBorrowerCell.id, bundle: nil),
                           forCellReuseIdentifier: LibraryBorrowerCell.id)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 180
        refreshControl.addTarget(self, action: #selector(reloadData), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }

    // MARK: - Data

    @objc private func reloadData() {
        if #available(iOS 15.0, *) { showActivityLoader() }

        let handler: (Result<LibraryIssuedBooksResponse, Error>) -> Void = { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                if #available(iOS 15.0, *) { self.hideActivityLoader() }
                self.refreshControl.endRefreshing()

                switch result {
                case .success(let response):
                    self.members = response.data ?? []
                    self.applyFilters(emptyMessage: response.message)
                case .failure(let error):
                    self.members = []
                    self.applyFilters(emptyMessage: error.localizedDescription)
                }
            }
        }

        switch audience {
        case .staff:    LibraryService.shared.issuedBooksForStaff(token: token, completion: handler)
        case .students: LibraryService.shared.issuedBooksForStudents(token: token, completion: handler)
        }
    }

    /// Applies the chip and the search text, then sorts the most urgent first.
    private func applyFilters(emptyMessage: String? = nil) {
        let query = (searchField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        visibleMembers = members.compactMap { member in
            // Keep only the books the chip asks for.
            let books = member.books.filter { book in
                switch selectedFilter {
                case .all:     return true
                case .overdue: return book.dueState.isOverdue
                case .dueSoon: return book.dueState.isDueSoon
                }
            }
            guard !books.isEmpty else { return nil }

            guard !query.isEmpty else { return member.replacingBooks(books) }

            // A member matches on their own details, or on any book title / ref.
            let memberHit = [member.displayName, member.displayIdentifier, member.displayClassSection]
                .contains { $0.lowercased().contains(query) }
            if memberHit { return member.replacingBooks(books) }

            let matchingBooks = books.filter { book in
                [book.displayName, (book.book_ref ?? "").libraryCleaned]
                    .contains { $0.lowercased().contains(query) }
            }
            return matchingBooks.isEmpty ? nil : member.replacingBooks(matchingBooks)
        }
        .sorted { $0.mostUrgentDueDays < $1.mostUrgentDueDays }

        updateChips()
        updateSummary()
        tableView.reloadData()

        if visibleMembers.isEmpty {
            let fallback = members.isEmpty
                ? String(format: "No books are issued to %@ right now.".translated(), audience.tileTitle.lowercased())
                : "No books match this filter.".translated()
            emptyLabel.text = (emptyMessage?.isEmpty == false && members.isEmpty) ? emptyMessage : fallback
            emptyLabel.isHidden = false
        } else {
            emptyLabel.isHidden = true
        }
    }

    private func updateChips() {
        for button in chipButtons {
            guard let filter = Filter(rawValue: button.tag) else { continue }
            let count: Int
            switch filter {
            case .all:     count = members.totalBooks
            case .overdue: count = members.overdueBooks
            case .dueSoon: count = members.dueSoonBooks
            }

            let isSelected = filter == selectedFilter
            let title = NSMutableAttributedString(
                string: filter.title,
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

    private func updateSummary() {
        let memberText = audience.memberCountText(visibleMembers.count)
        let bookCount = visibleMembers.totalBooks
        let bookText = String(format: bookCount == 1 ? "%d book".translated() : "%d books".translated(), bookCount)
        summaryLabel.text = memberText + " · " + bookText
        sortLabel.isHidden = visibleMembers.isEmpty
    }

    // MARK: - Actions

    @IBAction func backAction(_ sender: UIButton) {
        dismiss(animated: true)
    }

    @objc private func chipTapped(_ sender: UIButton) {
        selectedFilter = Filter(rawValue: sender.tag) ?? .all
        applyFilters()
    }

    @objc private func searchChanged() {
        applyFilters()
    }
}

// MARK: - UITableViewDataSource / Delegate

extension LibraryIssuedBooksVC: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        visibleMembers.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: LibraryBorrowerCell.id, for: indexPath)
        if let cell = cell as? LibraryBorrowerCell, indexPath.row < visibleMembers.count {
            cell.configure(with: visibleMembers[indexPath.row], audience: audience)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard indexPath.row < visibleMembers.count else { return }
        let vc = LibraryBorrowerDetailVC(nibName: nil, bundle: nil)
        // The detail page shows every book, not just the filtered ones.
        let member = visibleMembers[indexPath.row]
        vc.member = members.first { $0.displayName == member.displayName } ?? member
        vc.audience = audience
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }
}

// MARK: - UITextFieldDelegate

extension LibraryIssuedBooksVC: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

// MARK: - Helpers

private extension LibraryMember {
    /// Copy of the member carrying only the books that passed the filter.
    func replacingBooks(_ books: [LibraryBook]) -> LibraryMember {
        LibraryMember(staff_id: staff_id,
                      empid: empid,
                      staff_name: staff_name,
                      student_id: student_id,
                      admission_no: admission_no,
                      student_name: student_name,
                      class_name: class_name,
                      section_name: section_name,
                      no_of_books: books.count,
                      book_details: books)
    }
}
