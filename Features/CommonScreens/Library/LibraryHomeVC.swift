//
//  LibraryHomeVC.swift
//  School Chimes
//
//  Library landing page (design: "Library module · Mobile app", page 1).
//  Shows how many books are out, one tile for the audience this login covers,
//  and links to the two reports.
//
//  The audience is fixed by the login — the school side passes `.staff` with
//  the staff token, the parent side passes `.students` with the child token —
//  so there is no student / staff switch anywhere in the module.
//
//  Layout: LibraryHomeVC.xib
//  API: lms/api/library/issued-book-list-staff
//       lms/api/library/issued-book-list-students
//

import UIKit

final class LibraryHomeVC: UIViewController {

    // MARK: - Configuration
    var audience: LibraryAudience = .staff
    var token: String = ""

    // MARK: - Outlets
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!

    @IBOutlet weak var statCardView: UIView!
    @IBOutlet weak var statCountLabel: UILabel!
    @IBOutlet weak var statUnitLabel: UILabel!
    @IBOutlet weak var statOverdueBadge: LibraryBadgeLabel!
    @IBOutlet weak var statBarOnLoanView: UIView!
    @IBOutlet weak var statBarOverdueView: UIView!
    @IBOutlet weak var statBarOverdueWidth: NSLayoutConstraint!
    @IBOutlet weak var statLegendOnLoanLabel: UILabel!
    @IBOutlet weak var statLegendOverdueLabel: UILabel!

    @IBOutlet weak var issuedTileView: UIView!
    @IBOutlet weak var issuedIconTileView: UIView!
    @IBOutlet weak var issuedIconImageView: UIImageView!
    @IBOutlet weak var issuedTitleLabel: UILabel!
    @IBOutlet weak var issuedDetailLabel: UILabel!
    @IBOutlet weak var issuedOverdueBadge: LibraryBadgeLabel!

    @IBOutlet weak var reportsCardView: UIView!
    @IBOutlet weak var transactionRowView: UIView!
    @IBOutlet weak var transactionIconTileView: UIView!
    @IBOutlet weak var fineRowView: UIView!
    @IBOutlet weak var fineIconTileView: UIView!

    // MARK: - Data
    private var members: [LibraryMember] = []

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        styleHeader()
        styleCards()
        showCounts(forEmptyState: true)
        loadBooks()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    // MARK: - Setup

    private func styleHeader() {
        titleLabel.text = MenuStringFile.selectedMenuName.isEmpty
            ? "Library".translated()
            : MenuStringFile.selectedMenuName
        subtitleLabel.text = "Books on loan, returns and fines".translated()

        statCardView.layer.cornerRadius = 16
        statCardView.backgroundColor = UIColor.white.withAlphaComponent(0.16)
        statBarOnLoanView.layer.cornerRadius = 4
        statBarOnLoanView.backgroundColor = UIColor.white.withAlphaComponent(0.45)
        statBarOverdueView.layer.cornerRadius = 4
        statBarOverdueView.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.85)
    }

    private func styleCards() {
        for card in [issuedTileView, reportsCardView] {
            card?.layer.cornerRadius = 14
            LibraryCardStyle.applyCard(to: card ?? UIView())
        }
        LibraryCardStyle.applyTile(to: issuedIconTileView, color: UIColor.backGroundClr)
        issuedIconTileView.layer.cornerRadius = 12
        issuedIconImageView.image = UIImage(systemName: audience.iconName)
        issuedIconImageView.tintColor = UIColor.backGroundClr
        issuedTitleLabel.text = audience.tileTitle

        for tile in [transactionIconTileView, fineIconTileView] {
            tile?.layer.cornerRadius = 10
            tile?.backgroundColor = UIColor.secondarySystemGroupedBackgroundLibraryTint
        }

        // Rows are plain views — Interface Builder cannot nest subviews in a
        // button — so taps come from gesture recognisers.
        addTap(#selector(openIssuedBooks), to: issuedTileView)
        addTap(#selector(openTransactionHistory), to: transactionRowView)
        addTap(#selector(openFineReport), to: fineRowView)
    }

    private func addTap(_ action: Selector, to view: UIView) {
        view.isUserInteractionEnabled = true
        view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: action))
    }

    // MARK: - Data

    private func loadBooks() {
        if #available(iOS 15.0, *) { showActivityLoader() }

        let handler: (Result<LibraryIssuedBooksResponse, Error>) -> Void = { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                if #available(iOS 15.0, *) { self.hideActivityLoader() }

                switch result {
                case .success(let response):
                    self.members = response.data ?? []
                    self.showCounts(forEmptyState: false)
                case .failure(let error):
                    // Surface the reason instead of silently showing zeroes.
                    self.members = []
                    self.showCounts(forEmptyState: false)
                    CustomAlert().showAlert(title: "",
                                            message: error.localizedDescription,
                                            on: self)
                }
            }
        }

        switch audience {
        case .staff:    LibraryService.shared.issuedBooksForStaff(token: token, completion: handler)
        case .students: LibraryService.shared.issuedBooksForStudents(token: token, completion: handler)
        }
    }

    /// Fills the stat card and the tile from the loaded members.
    private func showCounts(forEmptyState isPlaceholder: Bool) {
        let totalBooks = members.totalBooks
        let overdue = members.overdueBooks
        let onLoan = max(totalBooks - overdue, 0)

        statCountLabel.text = isPlaceholder ? "—" : "\(totalBooks)"
        statUnitLabel.text = (totalBooks == 1 ? "book" : "books").translated()

        statOverdueBadge.text = String(format: "%d overdue".translated(), overdue)
        statOverdueBadge.applyStyle(color: .systemOrange)
        statOverdueBadge.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.22)
        statOverdueBadge.textColor = .white
        statOverdueBadge.isHidden = overdue == 0

        statLegendOnLoanLabel.text = String(format: "%d on loan".translated(), onLoan)
        statLegendOverdueLabel.text = String(format: "%d overdue".translated(), overdue)
        statLegendOverdueLabel.isHidden = overdue == 0

        // The orange slice of the bar is sized by the overdue share.
        let share = totalBooks > 0 ? CGFloat(overdue) / CGFloat(totalBooks) : 0
        statBarOverdueWidth.constant = share == 0 ? 0 : max(share, 0.12) * statBarOnLoanView.superview!.bounds.width
        statBarOverdueView.isHidden = overdue == 0

        issuedDetailLabel.text = [
            String(format: totalBooks == 1 ? "%d book".translated() : "%d books".translated(), totalBooks),
            audience.memberCountText(members.count)
        ].joined(separator: " · ")

        if overdue > 0 {
            issuedOverdueBadge.text = String(format: "%d overdue".translated(), overdue)
            issuedOverdueBadge.applyStyle(color: .systemOrange)
        } else {
            issuedOverdueBadge.text = "None overdue".translated()
            issuedOverdueBadge.applyStyle(color: .systemGray)
        }
    }

    // MARK: - Actions

    @IBAction func backAction(_ sender: UIButton) {
        dismiss(animated: true)
    }

    @IBAction func openIssuedBooks(_ sender: Any) {
        let vc = LibraryIssuedBooksVC(nibName: nil, bundle: nil)
        vc.audience = audience
        vc.token = token
        vc.preloadedMembers = members.isEmpty ? nil : members
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }

    @IBAction func openTransactionHistory(_ sender: Any) {
        let vc = LibraryTransactionReportVC(nibName: nil, bundle: nil)
        vc.token = token
        vc.subtitle = reportSubtitle
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }

    @IBAction func openFineReport(_ sender: Any) {
        let vc = LibraryFineReportVC(nibName: nil, bundle: nil)
        vc.token = token
        vc.subtitle = reportSubtitle
        vc.audience = audience
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }

    /// School name for staff, child name for a parent.
    private var reportSubtitle: String {
        switch audience {
        case .staff:    return UserDefaultFileManager.get_staff_Details()?.school_name ?? ""
        case .students: return UserDefaultFileManager.get_child_Details()?.name ?? ""
        }
    }
}

// MARK: - Shared tint

extension UIColor {
    /// Light grey tile behind the report icons.
    static var secondarySystemGroupedBackgroundLibraryTint: UIColor {
        UIColor.separator.withAlphaComponent(0.18)
    }
}
