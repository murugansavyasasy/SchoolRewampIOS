//
//  LibraryBorrowerDetailVC.swift
//  School Chimes
//
//  Borrower page (design page 4): who the books are issued to, then a card per
//  book on loan with its dates and the full book record.
//
//  Everything here comes from the issued-book list payload — there is no
//  separate detail endpoint, so the screen takes the member it was handed.
//
//  Layout: LibraryBorrowerDetailVC.xib
//

import UIKit

final class LibraryBorrowerDetailVC: UIViewController {

    // MARK: - Input
    var member: LibraryMember?
    var audience: LibraryAudience = .staff

    // MARK: - Outlets
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!

    @IBOutlet weak var profileCardView: UIView!
    @IBOutlet weak var avatarView: UIView!
    @IBOutlet weak var initialsLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var roleBadgeLabel: LibraryBadgeLabel!
    @IBOutlet weak var profileDividerView: UIView!
    @IBOutlet weak var identifierCaptionLabel: UILabel!
    @IBOutlet weak var identifierValueLabel: UILabel!
    @IBOutlet weak var classCaptionLabel: UILabel!
    @IBOutlet weak var classValueLabel: UILabel!

    @IBOutlet weak var booksCaptionLabel: UILabel!
    @IBOutlet weak var booksStackView: UIStackView!

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        titleLabel.text = "Borrower".translated()
        styleProfileCard()
        fillProfile()
        fillBooks()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    // MARK: - Setup

    private func styleProfileCard() {
        profileCardView.layer.cornerRadius = 14
        LibraryCardStyle.applyCard(to: profileCardView)
        avatarView.backgroundColor = UIColor.libraryAvatarBackground
        avatarView.layer.cornerRadius = 32
        profileDividerView.backgroundColor = UIColor.separator.withAlphaComponent(0.35)
        identifierCaptionLabel.text = audience.identifierCaption
        classCaptionLabel.text = "Class & section".translated()
    }

    private func fillProfile() {
        let name = member?.displayName ?? "—"
        nameLabel.text = name
        initialsLabel.text = LibraryCardStyle.initials(from: name)

        roleBadgeLabel.text = audience.roleTitle
        roleBadgeLabel.applyStyle(color: UIColor.backGroundClr)

        let identifier = member?.displayIdentifier ?? ""
        identifierValueLabel.text = identifier.isEmpty ? "—" : identifier

        let classSection = member?.displayClassSection ?? ""
        classValueLabel.text = classSection.isEmpty ? "—" : classSection
    }

    private func fillBooks() {
        let books = member?.books ?? []
        booksCaptionLabel.text = String(format: "BOOKS ON LOAN · %d".translated(), books.count)

        booksStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for book in books {
            booksStackView.addArrangedSubview(LibraryBookDetailCardView.make(with: book))
        }
        if books.isEmpty {
            booksStackView.addArrangedSubview(makeEmptyLabel())
        }
    }

    private func makeEmptyLabel() -> UILabel {
        let label = UILabel()
        label.text = "No books on loan.".translated()
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        return label
    }

    // MARK: - Actions

    @IBAction func backAction(_ sender: UIButton) {
        dismiss(animated: true)
    }
}

// MARK: - Book card

/// Full book card used on the borrower page: cover, chips, the issued / due /
/// time-left strip and the record rows.
final class LibraryBookDetailCardView: UIView {

    @IBOutlet var contentView: UIView!
    @IBOutlet weak var coverView: UIView!
    @IBOutlet weak var coverInitialsLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var refLabel: UILabel!
    @IBOutlet weak var chipsStackView: UIStackView!
    @IBOutlet weak var datesStripView: UIView!
    @IBOutlet weak var issuedValueLabel: UILabel!
    @IBOutlet weak var dueValueLabel: UILabel!
    @IBOutlet weak var timeLeftValueLabel: UILabel!
    @IBOutlet weak var detailsCaptionLabel: UILabel!
    @IBOutlet weak var detailsStackView: UIStackView!

    static func make(with book: LibraryBook) -> LibraryBookDetailCardView {
        let nib = UINib(nibName: "LibraryBookDetailCardView", bundle: nil)
        let view = LibraryBookDetailCardView()
        nib.instantiate(withOwner: view, options: nil)
        view.embedContentView()
        view.configure(with: book)
        return view
    }

    private func embedContentView() {
        contentView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(contentView)
        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: topAnchor),
            contentView.bottomAnchor.constraint(equalTo: bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
        contentView.layer.cornerRadius = 14
        LibraryCardStyle.applyCard(to: contentView)
        coverView.backgroundColor = UIColor.libraryAvatarBackground
        coverView.layer.cornerRadius = 8
        datesStripView.layer.cornerRadius = 10
        datesStripView.backgroundColor = UIColor.separator.withAlphaComponent(0.14)
    }

    private func configure(with book: LibraryBook) {
        let name = book.displayName
        nameLabel.text = name
        coverInitialsLabel.text = String(name.prefix(2)).uppercased()

        let ref = (book.book_ref ?? "").libraryCleaned
        refLabel.text = ref
        refLabel.isHidden = ref.isEmpty

        chipsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for value in [book.category_name, book.language_name] {
            let cleaned = (value ?? "").libraryCleaned
            guard !cleaned.isEmpty else { continue }
            chipsStackView.addArrangedSubview(LibraryCardStyle.makeChip(text: cleaned))
        }
        chipsStackView.addArrangedSubview(UIView())
        chipsStackView.isHidden = chipsStackView.arrangedSubviews.count <= 1

        issuedValueLabel.text = LibraryDate.display(book.issued_on)
        dueValueLabel.text = LibraryDate.display(book.validity_date)

        let state = book.dueState
        timeLeftValueLabel.text = state.text.isEmpty ? "—" : state.text
        timeLeftValueLabel.textColor = state.isOverdue ? .systemRed
            : state.isDueSoon ? .systemOrange
            : UIColor.backGroundClr

        detailsCaptionLabel.text = "BOOK DETAILS".translated()
        detailsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let rows: [(String, String?)] = [
            ("Book ID".translated(), book.book_id),
            ("Category".translated(), book.category_name),
            ("Language".translated(), book.language_name),
            ("Shelf no.".translated(), book.shelf_number),
            ("Author".translated(), book.author),
            ("Publisher".translated(), book.publisher),
            ("Edition".translated(), book.edition),
            ("Classification".translated(), book.classification),
            ("Book cost".translated(), book.book_cost)
        ]
        for (index, row) in rows.enumerated() {
            if index > 0 { detailsStackView.addArrangedSubview(makeDivider()) }
            detailsStackView.addArrangedSubview(makeDetailRow(caption: row.0, value: row.1))
        }
    }

    private func makeDetailRow(caption: String, value: String?) -> UIView {
        let captionLabel = UILabel()
        captionLabel.text = caption
        captionLabel.font = .systemFont(ofSize: 15)
        captionLabel.textColor = .secondaryLabel

        let valueLabel = UILabel()
        let cleaned = (value ?? "").libraryCleaned
        valueLabel.text = cleaned.isEmpty ? "—" : cleaned
        valueLabel.font = .systemFont(ofSize: 15, weight: cleaned.isEmpty ? .regular : .semibold)
        valueLabel.textColor = cleaned.isEmpty ? .tertiaryLabel : .label
        valueLabel.textAlignment = .right
        valueLabel.numberOfLines = 2
        valueLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        let row = UIStackView(arrangedSubviews: [captionLabel, valueLabel])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 12
        row.isLayoutMarginsRelativeArrangement = true
        row.layoutMargins = UIEdgeInsets(top: 12, left: 0, bottom: 12, right: 0)
        return row
    }

    private func makeDivider() -> UIView {
        let divider = UIView()
        divider.backgroundColor = UIColor.separator.withAlphaComponent(0.3)
        divider.heightAnchor.constraint(equalToConstant: 1).isActive = true
        return divider
    }
}
