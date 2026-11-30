//
//  OneViewReportExamDetailVC.swift
//  School Chimes
//
//  One View Report → Exam → one exam: result, you vs class (per subject) and the marks table.
//  Shows the exam handed over by OneViewReportExamVC (no extra API call).
//  Layout: OneViewReportExamDetailVC.xib (fixed header + table) and the OneViewReportExam*TVC XIBs.
//

import UIKit

final class OneViewReportExamDetailVC: UIViewController {

    // MARK: - Input (set before presenting)
    var exam: OneViewReportExamResult?
    var studentName = ""

    // MARK: - Outlets
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!

    private var sections: [OneViewReportExamSection] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        backButton.accessibilityLabel = "Back to exam overview".translated()
        let name = OneViewReportExamText.clean(exam?.exam_name)
        let term = OneViewReportExamText.clean(exam?.term_name)
        titleLabel.text = name.isEmpty ? "Exam".translated() : name
        subtitleLabel.text = [term.isEmpty ? "No term".translated() : term, studentName].filter { !$0.isEmpty }.joined(separator: " · ")

        OneViewReportExamCellFactory.register(in: tableView)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 60
        tableView.separatorStyle = .none
        tableView.contentInset = UIEdgeInsets(top: 16, left: 0, bottom: 18, right: 0)
        if #available(iOS 15.0, *) { tableView.sectionHeaderTopPadding = 0 }

        if let exam = exam {
            sections = OneViewReportExamBuilder.detailSections(for: exam)
        } else {
            sections = []
            tableView.setOneViewReportEmptyState(title: "Exam".translated(), message: "This exam is not available.".translated())
        }
        tableView.reloadData()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    @IBAction func backAct(_ sender: UIButton) {
        if let nav = navigationController, nav.viewControllers.first != self {
            nav.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }
}

extension OneViewReportExamDetailVC: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int { sections.count }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { sections[section].rows.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        OneViewReportExamCellFactory().cell(for: sections[indexPath.section], at: indexPath, in: tableView)
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat { .leastNonzeroMagnitude }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? { nil }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat { .leastNonzeroMagnitude }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? { nil }
}
