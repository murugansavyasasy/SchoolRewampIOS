//
//  LibraryService.swift
//  School Chimes
//
//  Thin wrapper over the five Library endpoints so the staff and parent
//  screens share one place for urls, parameters and token handling.
//  https://apiv8.schoolchimes.net/lms/api-docs/#/Library
//
//  Every method calls the live API — `school_id`, `staff_id` and `child_id`
//  are taken from the token, so the caller only decides which token to send:
//  the staff token on the school side, the child token on the parent side.
//

import Foundation

final class LibraryService {

    static let shared = LibraryService()
    private init() {}

    /// Dates are sent to the transaction report in `dd/MM/yyyy`.
    static let requestDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter
    }()

    // MARK: - Issued books

    /// Books currently issued to students, for the selected academic year.
    /// Called with the child token on the parent side — the API scopes the
    /// result from the token.
    func issuedBooksForStudents(
        token: String,
        completion: @escaping (Result<LibraryIssuedBooksResponse, Error>) -> Void
    ) {
        APIService.shared.makeApi(
            url: ServiceUrl.lms_api_library_issued_book_list_students,
            parameters: nil,
            type: ApitTypeSringFile.GET,
            token: token,
            isBaseUrl: false,
            completionHandler: completion
        )
    }

    /// Books currently issued to staff members, for the selected academic year.
    func issuedBooksForStaff(
        token: String,
        completion: @escaping (Result<LibraryIssuedBooksResponse, Error>) -> Void
    ) {
        APIService.shared.makeApi(
            url: ServiceUrl.lms_api_library_issued_book_list_staff,
            parameters: nil,
            type: ApitTypeSringFile.GET,
            token: token,
            isBaseUrl: false,
            completionHandler: completion
        )
    }

    // MARK: - Reports

    /// Library transaction report. `fromDate` and `toDate` must be sent together
    /// or not at all — pass `nil` for both to get the full list.
    func transactionHistory(
        token: String,
        dateFilterType: LibraryDateFilterType = .created,
        fromDate: Date? = nil,
        toDate: Date? = nil,
        completion: @escaping (Result<LibraryTransactionResponse, Error>) -> Void
    ) {
        var parameters: [String: Any] = ["date_filter_type": dateFilterType.rawValue]
        if let fromDate, let toDate {
            parameters["from_date"] = Self.requestDateFormatter.string(from: fromDate)
            parameters["to_date"] = Self.requestDateFormatter.string(from: toDate)
        }

        APIService.shared.makeApi(
            url: ServiceUrl.lms_api_library_transaction_history,
            parameters: parameters,
            type: ApitTypeSringFile.GET,
            token: token,
            isBaseUrl: false,
            completionHandler: completion
        )
    }

    /// Fine amount report. `countryId` only decides the currency formatting of
    /// the amounts; the API defaults it to 1.
    func fineAmountReport(
        token: String,
        countryId: String? = nil,
        completion: @escaping (Result<LibraryFineResponse, Error>) -> Void
    ) {
//        var parameters: [String: Any] = [:]
//        if let countryId, !countryId.isEmpty {
//            parameters["country_id"] = countryId
//        }

        APIService.shared.makeApi(
            url: ServiceUrl.lms_api_library_fine_amount_report,
            parameters: ["country_id" : UserDefaultFileManager.getCountryDetails()?.id ?? ""],
            type: ApitTypeSringFile.GET,
            token: token,
            isBaseUrl: false,
            completionHandler: completion
        )
    }

    // MARK: - Receipt

    /// Generates the payment receipt PDF for a library payment and returns its url.
    /// - Parameters:
    ///   - paymentId: `closure_id` from the fine report.
    ///   - receiptId: `receipt_id` from the fine report; 0 when there is none.
    func paymentReceipt(
        token: String,
        paymentId: Int,
        receiptId: Int = 0,
        completion: @escaping (Result<LibraryPaymentDetailsResponse, Error>) -> Void
    ) {
        APIService.shared.makeApi(
            url: ServiceUrl.lms_api_library_payment_details,
            parameters: ["id": paymentId],
            type: ApitTypeSringFile.GET,
            token: token,
            isBaseUrl: false,
            completionHandler: completion
        )
    }
}
