//
//  LibraryCells.swift
//  School Chimes
//
//  Report cells plus the badge / card styling shared across the module.
//  The issued-books screens use LibraryBorrowerCell instead.
//  Layout: LibraryTransactionCell.xib, LibraryFineCell.xib
//

import UIKit

// MARK: - Badge label

/// Label with padding, used for the status / count pills in the xibs.
final class LibraryBadgeLabel: UILabel {

    var textInsets = UIEdgeInsets(top: 4, left: 9, bottom: 4, right: 9)

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: textInsets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + textInsets.left + textInsets.right,
                      height: size.height + textInsets.top + textInsets.bottom)
    }

    /// Tinted pill: coloured text on a soft wash of the same colour.
    func applyStyle(color: UIColor) {
        textColor = color
        backgroundColor = color.withAlphaComponent(0.12)
        layer.cornerRadius = 10
        clipsToBounds = true
    }

    /// Solid pill — used for "Lost", which the design shows filled.
    func applySolidStyle(color: UIColor) {
        textColor = .white
        backgroundColor = color
        layer.cornerRadius = 10
        clipsToBounds = true
    }
}

// MARK: - Shared styling

enum LibraryCardStyle {

    /// Soft card: hairline border plus a very light shadow so rows lift off the
    /// grey background. The corner radius comes from the xib.
    static func applyCard(to view: UIView) {
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.separator.withAlphaComponent(0.25).cgColor
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.05
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        view.layer.masksToBounds = false
    }

    /// Rounded tinted square behind an icon or initials.
    static func applyTile(to view: UIView, color: UIColor) {
        view.backgroundColor = color.withAlphaComponent(0.12)
        view.layer.masksToBounds = true
    }

    /// Light grey strip behind the date / amount grids.
    static func applyStrip(to view: UIView) {
        view.backgroundColor = UIColor.separator.withAlphaComponent(0.14)
    }

    /// Fills a value label, falling back to a dash when the API sent nothing.
    static func setValue(_ value: String?, on label: UILabel?) {
        let cleaned = (value ?? "").libraryCleaned
        label?.text = cleaned.isEmpty ? "—" : cleaned
        label?.textColor = cleaned.isEmpty ? .tertiaryLabel : .label
    }

    /// Badge colour per API status value.
    static func color(for status: LibraryTransactionStatus) -> UIColor {
        switch status {
        case .lost:     return UIColor.libraryAvatarBackground
        case .returned: return .systemGreen
        case .renewed:  return .systemBlue
        case .scrapped: return .systemRed
        case .others:   return .systemGray
        }
    }

    /// Grey chip used for category / language on the borrower page.
    static func makeChip(text: String) -> LibraryBadgeLabel {
        let chip = LibraryBadgeLabel()
        chip.text = text
        chip.font = .systemFont(ofSize: 11, weight: .medium)
        chip.textAlignment = .center
        chip.textInsets = UIEdgeInsets(top: 3, left: 8, bottom: 3, right: 8)
        chip.applyStyle(color: .systemGray)
        chip.layer.cornerRadius = 8
        return chip
    }

    /// Up to two initials, e.g. "ANTONY S SHYAM" → "AS".
    static func initials(from name: String) -> String {
        let words = name.split(separator: " ").filter { $0.first?.isLetter == true }
        let letters = words.prefix(2).compactMap { $0.first }
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }
}

// MARK: - Transaction row

/// One row of the transaction report (design page 5).
final class LibraryTransactionCell: UITableViewCell {

    static let id = "LibraryTransactionCell"

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var tileView: UIView!
    @IBOutlet weak var tileInitialsLabel: UILabel!
    @IBOutlet weak var tileLineView: UIView!
    @IBOutlet weak var bookNameLabel: UILabel!
    @IBOutlet weak var bookNoLabel: UILabel!
    @IBOutlet weak var statusBadgeLabel: LibraryBadgeLabel!
    @IBOutlet weak var personIconImageView: UIImageView!
    @IBOutlet weak var borrowerLabel: UILabel!
    @IBOutlet weak var datesStripView: UIView!
    @IBOutlet weak var issuedValueLabel: UILabel!
    @IBOutlet weak var dueValueLabel: UILabel!
    @IBOutlet weak var returnedValueLabel: UILabel!
    @IBOutlet weak var footerRow: UIStackView!
    @IBOutlet weak var footerIconImageView: UIImageView!
    @IBOutlet weak var footerLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        LibraryCardStyle.applyCard(to: cardView)
        LibraryCardStyle.applyTile(to: tileView, color: UIColor.backGroundClr)
        LibraryCardStyle.applyStrip(to: datesStripView)
        tileInitialsLabel.textColor = UIColor.backGroundClr
        tileLineView.backgroundColor = UIColor.backGroundClr.withAlphaComponent(0.45)
    }

    func configure(with item: LibraryTransaction) {
        let name = item.displayBookName
        bookNameLabel.text = name
        tileInitialsLabel.text = String(name.prefix(2)).uppercased()

        let identifiers = [(item.book_no ?? "").libraryCleaned,
                           (item.barcode_number ?? "").libraryCleaned].filter { !$0.isEmpty }
        bookNoLabel.text = identifiers.joined(separator: "  ·  ")
        bookNoLabel.isHidden = identifiers.isEmpty

        let status = item.statusKind
        statusBadgeLabel.text = status.title
        // "Lost" is filled in the design; the rest are tinted.
        if status == .lost {
            statusBadgeLabel.applySolidStyle(color: LibraryCardStyle.color(for: status))
        } else {
            statusBadgeLabel.applyStyle(color: LibraryCardStyle.color(for: status))
        }

        // "APSAR M  Student · SS-348 · PrKG – A6" — the name reads darker than
        // the details behind it, as in the design.
        let borrower = NSMutableAttributedString(
            string: item.displayIssuedTo,
            attributes: [.font: UIFont.systemFont(ofSize: 14, weight: .semibold),
                         .foregroundColor: UIColor.label]
        )
        let extras = [(item.issued_to_type ?? "").libraryCleaned.translated(),
                      (item.adm_no_emp_id ?? "").libraryCleaned,
                      item.displayClassSection].filter { !$0.isEmpty }
        if !extras.isEmpty {
            borrower.append(NSAttributedString(
                string: "  " + extras.joined(separator: " · "),
                attributes: [.font: UIFont.systemFont(ofSize: 14),
                             .foregroundColor: UIColor.secondaryLabel]
            ))
        }
        borrowerLabel.attributedText = borrower

        issuedValueLabel.text = LibraryDate.display(item.issued_on)
        dueValueLabel.text = LibraryDate.display(item.due_date)
        returnedValueLabel.text = LibraryDate.display(item.return_date)

        // The footer carries the renewal note, or the remarks when there is no renewal.
        let renewed = (item.renew_date ?? "").libraryCleaned
        let remarks = (item.remarks ?? "").libraryCleaned
        if !renewed.isEmpty {
            footerIconImageView.image = UIImage(systemName: "arrow.triangle.2.circlepath")
            footerLabel.text = String(format: "Renewed on %@".translated(), LibraryDate.display(item.renew_date))
            footerRow.isHidden = false
        } else if !remarks.isEmpty {
            footerIconImageView.image = UIImage(systemName: "text.bubble")
            footerLabel.text = remarks
            footerRow.isHidden = false
        } else {
            footerRow.isHidden = true
        }
    }
}

// MARK: - Fine row

/// One payment in the fine report (design page 8).
final class LibraryFineCell: UITableViewCell {

    static let id = "LibraryFineCell"

    /// Fired when "View receipt" is tapped.
    var onReceiptTap: (() -> Void)?

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var avatarView: UIView!
    @IBOutlet weak var initialsLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var paidDateLabel: UILabel!
    @IBOutlet weak var tileView: UIView!
    @IBOutlet weak var tileInitialsLabel: UILabel!
    @IBOutlet weak var bookNameLabel: UILabel!
    @IBOutlet weak var bookNoLabel: UILabel!
    @IBOutlet weak var strip: UIView!
    @IBOutlet weak var fineValueLabel: UILabel!
    @IBOutlet weak var discountValueLabel: UILabel!
    @IBOutlet weak var paidAmountLabel: UILabel!
    @IBOutlet weak var footerLabel: UILabel!
    @IBOutlet weak var receiptButton: UIButton!

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        LibraryCardStyle.applyCard(to: cardView)
        LibraryCardStyle.applyStrip(to: strip)
        LibraryCardStyle.applyTile(to: tileView, color: UIColor.backGroundClr)
        tileInitialsLabel.textColor = UIColor.backGroundClr
        avatarView.backgroundColor = UIColor.libraryAvatarBackground
        receiptButton.setTitle("View receipt".translated(), for: .normal)
        receiptButton.setTitleColor(UIColor.backGroundClr, for: .normal)
    }

    @IBAction func receiptAction(_ sender: UIButton) {
        onReceiptTap?()
    }

    func configure(with fine: LibraryFine, audience: LibraryAudience) {
        let name = fine.displayName
        nameLabel.text = name
        initialsLabel.text = LibraryCardStyle.initials(from: name)

        let details = [audience.roleTitle,
                       (fine.adm_no_emp_id ?? "").libraryCleaned,
                       fine.displayClassSection].filter { !$0.isEmpty }
        subtitleLabel.text = details.joined(separator: " · ")

        paidDateLabel.text = LibraryDate.display(fine.paid_date)

        let book = fine.displayBookName
        bookNameLabel.text = book
        tileInitialsLabel.text = String(book.prefix(2)).uppercased()
        let bookNo = [(fine.book_no ?? "").libraryCleaned,
                      (fine.barcode_number ?? "").libraryCleaned].filter { !$0.isEmpty }
        bookNoLabel.text = bookNo.joined(separator: "  ·  ")
        bookNoLabel.isHidden = bookNo.isEmpty

        // Fine and Discount are shown exactly as the API sends them — no sign
        // or rounding added. Only "Paid" is derived, because the API has no
        // such field.
        let symbol = LibraryCurrency.symbol(in: [fine.fine_amount, fine.discount_amount])
        LibraryCardStyle.setValue(fine.fine_amount, on: fineValueLabel)
        LibraryCardStyle.setValue(fine.discount_amount, on: discountValueLabel)
        discountValueLabel.textColor = fine.discountValue > 0 ? .systemGreen : .label
        paidAmountLabel.text = LibraryCurrency.format(fine.paidValue, symbol: symbol)

        let closure = (fine.closure_id ?? "").libraryCleaned
        let receipt = (fine.receipt_id ?? "").libraryCleaned
        let hasReceipt = !receipt.isEmpty && receipt != "0"
        footerLabel.text = [
            closure.isEmpty ? nil : String(format: "Closure #%@".translated(), closure),
            hasReceipt ? String(format: "Receipt #%@".translated(), receipt) : "No receipt".translated()
        ].compactMap { $0 }.joined(separator: " · ")

        receiptButton.isHidden = !fine.canGenerateReceipt
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onReceiptTap = nil
    }
}
