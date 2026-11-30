//
//  OneViewReportService.swift
//  School Chimes
//
//  Calls the student-one-view-report APIs. Shared by the One View Report screen
//  and its detail pages (Profile, …) so every page sends the same parameters.
//

import Foundation

enum OneViewReportService {

    /// Calls one API and decodes `data[0]` as `T`. The completion runs on the main queue.
    /// - Parameter isOlderYear: true when the year is read from the older / promoted record.
    /// - Parameter feeCategoryId: sent as `fee_category_id` to fee-summary / fee-details ("" = API default).
    static func fetch<T: Codable>(_ api: OneViewReportAPI,
                                  studentId: String,
                                  academicYearId: String,
                                  isOlderYear: Bool,
                                  feeCategoryId: String = "",
                                  extraParams: [String: Any] = [:],
                                  completion: @escaping (OneViewReportLoadState<T>) -> Void) {
        var params: [String: Any] = [
            "student_id": studentId,
            "academic_year_id": academicYearId,
            "is_older_details" : "0",
            "country_id": UserDefaultFileManager.getCountryDetails()?.id ?? 0
        ]
        if api.usesStudentType {
            params["student_type"] = OneViewReportAPI.feeStudentType
            if !feeCategoryId.isEmpty { params["fee_category_id"] = feeCategoryId }
        }
        if api.usesOlderDetails && isOlderYear { params["is_older_details"] = 1 }
        extraParams.forEach { params[$0.key] = $0.value }

        APIService.shared.makeApi(
            url: api.path,
            parameters: params,
            type: ApitTypeSringFile.GET,
            token: UserDefaultFileManager.get_staff_Details()?.access_token ?? "",
            isBaseUrl: false
        ) { (result: Result<OneViewReportResponse<T>, Error>) in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    if response.status == true, let data = response.data?.first {
                        completion(.loaded(data))
                    } else if response.status == true {
                        completion(.empty)
                    } else {
                        completion(.failed(response.message ?? "Something went wrong. Please try again.".translated()))
                    }
                case .failure(let error):
                    completion(.failed(error.localizedDescription))
                }
            }
        }
    }
}
