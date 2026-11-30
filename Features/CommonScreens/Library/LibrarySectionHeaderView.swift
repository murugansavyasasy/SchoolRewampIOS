//
//  LibrarySectionHeaderView.swift
//  School Chimes
//
//  "JUNE 2026 · 1 transaction" header above each month in the transaction
//  report, and the "PAYMENTS · Newest first" header of the fine report.
//
//  Layout: LibrarySectionHeaderView.xib
//

import UIKit

final class LibrarySectionHeaderView: UIView {

    @IBOutlet var contentView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var detailLabel: UILabel!

    static func make(title: String, detail: String) -> LibrarySectionHeaderView {
        let nib = UINib(nibName: "LibrarySectionHeaderView", bundle: nil)
        let view = LibrarySectionHeaderView()
        nib.instantiate(withOwner: view, options: nil)
        view.embedContentView()
        view.titleLabel.text = title
        view.detailLabel.text = detail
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
    }
}
