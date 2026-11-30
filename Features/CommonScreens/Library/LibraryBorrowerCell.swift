//
//  LibraryBorrowerCell.swift
//  School Chimes
//
//  Borrower card for the issued-books list (design page 2 / 3): a header row
//  with the avatar, name and book count, then the member's books attached
//  underneath inside the same card.
//
//  Layout: LibraryBorrowerCell.xib, LibraryBookRowView.xib
//

import UIKit

// MARK: - Book row

/// One book inside a borrower card. Loaded from its own xib and stacked into
/// `LibraryBorrowerCell.booksStackView`.
final class LibraryBookRowView: UIView {

    @IBOutlet var contentView: UIView!
    @IBOutlet weak var spineView: UIView!
    @IBOutlet weak var spineInitialsLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var refLabel: UILabel!
    @IBOutlet weak var dueLabel: UILabel!
    @IBOutlet weak var statusBadgeLabel: LibraryBadgeLabel!

    static func make(with book: LibraryBook) -> LibraryBookRowView {
        let nib = UINib(nibName: "LibraryBookRowView", bundle: nil)
        let view = LibraryBookRowView()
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

        spineView.backgroundColor = UIColor.backGroundClr.withAlphaComponent(0.12)
        spineInitialsLabel.textColor = UIColor.backGroundClr
        // The small line under the initials reads as a book spine.
        spineView.subviews
            .first { $0 !== spineInitialsLabel }?
            .backgroundColor = UIColor.backGroundClr.withAlphaComponent(0.45)
    }

    private func configure(with book: LibraryBook) {
        let name = book.displayName
        nameLabel.text = name
        spineInitialsLabel.text = String(name.prefix(2)).uppercased()

        let ref = (book.book_ref ?? "").libraryCleaned
        refLabel.text = ref
        refLabel.isHidden = ref.isEmpty

        let due = LibraryDate.display(book.validity_date)
        dueLabel.text = String(format: "Due %@".translated(), due)

        let state = book.dueState
        if state.isHighlighted {
            statusBadgeLabel.text = state.text
            statusBadgeLabel.applyStyle(color: state.isOverdue ? .systemRed : .systemOrange)
            statusBadgeLabel.isHidden = false
        } else {
            // Calm states read better as plain grey text next to the due date.
            statusBadgeLabel.text = state.text
            statusBadgeLabel.textColor = .secondaryLabel
            statusBadgeLabel.backgroundColor = .clear
            statusBadgeLabel.isHidden = state.text.isEmpty
        }
    }
}

// MARK: - Borrower cell

final class LibraryBorrowerCell: UITableViewCell {

    static let id = "LibraryBorrowerCell"

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var avatarView: UIView!
    @IBOutlet weak var initialsLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var countBadgeLabel: LibraryBadgeLabel!
    @IBOutlet weak var chevronImageView: UIImageView!
    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var booksStackView: UIStackView!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        LibraryCardStyle.applyCard(to: cardView)
        avatarView.backgroundColor = UIColor.libraryAvatarBackground
        countBadgeLabel.applyStyle(color: UIColor.backGroundClr)
        dividerView.backgroundColor = UIColor.separator.withAlphaComponent(0.35)
    }

    func configure(with member: LibraryMember, audience: LibraryAudience) {
        let name = member.displayName
        nameLabel.text = name
        initialsLabel.text = LibraryCardStyle.initials(from: name)

        let identifier = member.displayIdentifier
        let details = [
            identifier.isEmpty ? audience.identifierCaption + " —" : identifier,
            member.displayClassSection
        ].filter { !$0.isEmpty }
        subtitleLabel.text = details.joined(separator: " · ")

        let count = member.books.count
        countBadgeLabel.text = String(format: count == 1 ? "%d book".translated() : "%d books".translated(), count)

        // Rebuild the attached book rows for this member.
        booksStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for book in member.books {
            booksStackView.addArrangedSubview(LibraryBookRowView.make(with: book))
        }
        let hasBooks = !member.books.isEmpty
        booksStackView.isHidden = !hasBooks
        dividerView.isHidden = !hasBooks
    }
}

// MARK: - Shared colours

extension UIColor {
    /// Dark navy circle behind the borrower initials, as in the design.
    static var libraryAvatarBackground: UIColor {
        UIColor(red: 0.08, green: 0.11, blue: 0.19, alpha: 1)
    }
}
