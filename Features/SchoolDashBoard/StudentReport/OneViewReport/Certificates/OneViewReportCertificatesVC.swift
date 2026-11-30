//
//  OneViewReportCertificatesVC.swift
//  School Chimes
//
//  One View Report → Certificates (API 15, certificates – every year of the student):
//  summary card (count and "Bonafide × 3" chips) and the certificates grouped by year.
//  View opens the certificate in the app's file viewer (ImageShowVc).
//  Layout: OneViewReportCertificatesVC.xib (see OneViewReportPageVC),
//          OneViewReportCertificateSummaryTVC.xib, OneViewReportCertificateRowTVC.xib
//

import UIKit

struct OneViewReportCertificateItem {
    let name: String
    /// "1 Aug 2026"
    let date: String
    /// "" when no file was uploaded.
    let url: String
}

final class OneViewReportCertificatesVC: OneViewReportPageVC {

    private enum Row {
        case summary(count: String, label: String, types: [String])
        case certificate(OneViewReportCertificateItem)
    }

    private struct Section {
        var header: String?
        var note: String?
        let rows: [Row]
    }

    private var sections: [Section] = []

    override var pageTitle: String { "Certificates".translated() }

    override func registerCells() {
        for id in [OneViewReportCertificateSummaryTVC.id, OneViewReportCertificateRowTVC.id] {
            tableView.register(UINib(nibName: id, bundle: nil), forCellReuseIdentifier: id)
        }
    }

    override func reload() {
        let current = beginLoading()
        fetch(.certificates, generation: current) { [weak self] (state: OneViewReportLoadState<OneViewReportCertificatesData>) in
            self?.endLoading()
            self?.show(state)
        }
    }

    private func show(_ state: OneViewReportLoadState<OneViewReportCertificatesData>) {
        typealias T = OneViewReportExamText
        tableView.setOneViewReportEmptyState(title: nil)
        switch state {
        case .loaded(let data) where !(data.certificates ?? []).isEmpty:
            let certificates = data.certificates ?? []
            let count = T.clean(data.count).isEmpty ? "\(certificates.count)" : T.clean(data.count)

            // "Bonafide × 3" per certificate name, in the order they first appear.
            var names: [String] = []
            var counts: [String: Int] = [:]
            for c in certificates {
                let name = T.clean(c.certificate_name).isEmpty ? "Certificate".translated() : T.clean(c.certificate_name)
                if counts[name] == nil { names.append(name) }
                counts[name, default: 0] += 1
            }
            var result = [Section(rows: [.summary(count: count,
                                                  label: (count == "1" ? "certificate issued" : "certificates issued").translated(),
                                                  types: names.map { "\($0) × \(counts[$0] ?? 0)" })])]

            // Group by the year in created_date (DD/MM/YYYY), keeping the API order (newest first).
            var years: [String] = []
            var grouped: [String: [OneViewReportCertificateItem]] = [:]
            for c in certificates {
                let parts = T.clean(c.created_date).split(separator: "/")
                let year = parts.count == 3 ? String(parts[2]) : "No date".translated()
                if grouped[year] == nil { years.append(year) }
                grouped[year, default: []].append(OneViewReportCertificateItem(
                    name: T.clean(c.certificate_name).isEmpty ? "Certificate".translated() : T.clean(c.certificate_name),
                    date: Self.format(c.created_date),
                    url: T.clean(c.certificate_url)))
            }
            for year in years {
                let items = grouped[year] ?? []
                result.append(Section(header: year,
                                      note: items.count == 1 ? "1 \("certificate".translated())" : "\(items.count) \("certificates".translated())",
                                      rows: items.map { .certificate($0) }))
            }
            sections = result
        case .loaded, .empty:
            // Nothing else on the page: the empty state sits in the middle of the screen.
            sections = []
            tableView.setOneViewReportEmptyState(title: "Certificates".translated(), message: "No certificates issued yet.".translated())
        case .failed(let error):
            sections = []
            tableView.setOneViewReportEmptyState(title: "Certificates".translated(), message: error) { [weak self] in self?.reload() }
        }
        tableView.reloadData()
    }

    /// "01/08/2026" → "1 Aug 2026"
    private static func format(_ text: String?) -> String {
        let input = DateFormatter()
        input.locale = Locale(identifier: "en_US_POSIX")
        input.dateFormat = "dd/MM/yyyy"
        let raw = OneViewReportExamText.clean(text)
        guard let date = input.date(from: raw) else { return raw }
        let output = DateFormatter()
        output.dateFormat = "d MMM yyyy"
        return output.string(from: date)
    }

    // MARK: - View

    /// Opens the certificate in the app's file viewer (ImageShowVc), the same way exam progress cards are opened.
    private func openFile(_ item: OneViewReportCertificateItem) {
        guard !item.url.isEmpty else {
            view.makeToast("This file is not available.".translated())
            return
        }
        let vc = ImageShowVc(nibName: nil, bundle: nil)
        let fileType = URL(string: item.url)?.pathExtension.lowercased() ?? ""
        vc.fileURL = [FilePath(url: item.url, type: fileType.isEmpty ? "pdf" : fileType)]
        vc.index = 0
        vc.subjectName = item.name
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }
}

extension OneViewReportCertificatesVC: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int { sections.count }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { sections[section].rows.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let rows = sections[indexPath.section].rows
        switch rows[indexPath.row] {
        case let .summary(count, label, types):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportCertificateSummaryTVC.id, for: indexPath) as! OneViewReportCertificateSummaryTVC
            cell.configure(count: count, label: label, types: types)
            return cell
        case .certificate(let item):
            let cell = tableView.dequeueReusableCell(withIdentifier: OneViewReportCertificateRowTVC.id, for: indexPath) as! OneViewReportCertificateRowTVC
            cell.configure(item)
            cell.setCardPosition(isFirst: indexPath.row == 0, isLast: indexPath.row == rows.count - 1)
            cell.onView = { [weak self] in self?.openFile(item) }
            return cell
        }
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        sections[section].header.map { sectionHeader($0, note: sections[section].note) }
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        sections[section].header == nil ? .leastNonzeroMagnitude : UITableView.automaticDimension
    }

    func tableView(_ tableView: UITableView, estimatedHeightForHeaderInSection section: Int) -> CGFloat {
        sections[section].header == nil ? .leastNonzeroMagnitude : 30
    }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat { .leastNonzeroMagnitude }
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? { nil }
}
