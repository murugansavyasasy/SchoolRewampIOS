//
//  OneViewReportAttendanceTermChipsTVC.swift
//  School Chimes
//
//  Attendance: horizontally scrolling "All terms | Term 1 | Term 2" chips that pick
//  which attendance % the card below shows.
//  Layout: OneViewReportAttendanceTermChipsTVC.xib; chip cell: OneViewReportAttendanceTermChipCVC.swift / .xib
//

import UIKit

final class OneViewReportAttendanceTermChipsTVC: UITableViewCell {
    static let id = "OneViewReportAttendanceTermChipsTVC"

    @IBOutlet weak var chipsCollection: UICollectionView!

    /// nil = All terms.
    var onSelect: ((String?) -> Void)?
    /// Title of the first chip (other pages reuse these chips, e.g. "All").
    var allTitle = "All terms".translated() { didSet { chipsCollection.reloadData() } }

    private var terms: [String] = []
    private var selectedTerm: String?

    override func awakeFromNib() {
        super.awakeFromNib()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        chipsCollection.register(UINib(nibName: OneViewReportAttendanceTermChipCVC.id, bundle: nil),
                                 forCellWithReuseIdentifier: OneViewReportAttendanceTermChipCVC.id)
        chipsCollection.dataSource = self
        chipsCollection.delegate = self
        chipsCollection.contentInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        if let layout = chipsCollection.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        }
    }

    func configure(terms: [String], selected: String?) {
        self.terms = terms
        selectedTerm = selected
        chipsCollection.reloadData()
    }

    /// Index 0 is "All terms".
    private func term(at index: Int) -> String? { index == 0 ? nil : terms[index - 1] }
}

extension OneViewReportAttendanceTermChipsTVC: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        terms.count + 1
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: OneViewReportAttendanceTermChipCVC.id, for: indexPath) as! OneViewReportAttendanceTermChipCVC
        let term = term(at: indexPath.item)
        cell.configure(term ?? allTitle, isSelected: term == selectedTerm)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let term = term(at: indexPath.item)
        guard term != selectedTerm else { return }
        selectedTerm = term
        collectionView.reloadData()
        onSelect?(term)
    }
}
