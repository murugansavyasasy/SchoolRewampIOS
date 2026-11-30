//
//  LibraryReceiptPresenter.swift
//  School Chimes
//
//  Generates a library payment receipt and shows the PDF.
//  Used by the fine report on both the school and parent sides.
//
//  API: lms/api/library-payment-details
//

import UIKit

enum LibraryReceiptPresenter {

    static func present(fine: LibraryFine, token: String, from viewController: UIViewController) {
        guard let paymentId = Int(fine.closure_id ?? ""), paymentId > 0 else {
            CustomAlert().showAlert(title: "",
                                    message: "Receipt is not available for this record.".translated(),
                                    on: viewController)
            return
        }

        if #available(iOS 15.0, *) { viewController.showActivityLoader() }

        LibraryService.shared.paymentReceipt(
            token: token,
            paymentId: paymentId,
            receiptId: Int(fine.closure_id ?? "") ?? 0
        ) { result in
            DispatchQueue.main.async {
                if #available(iOS 15.0, *) { viewController.hideActivityLoader() }

                switch result {
                case .success(let response):
                    guard response.status == true,
                          let urlString = response.data?.first,
                          let url = URL(string: urlString) else {
                        CustomAlert().showAlert(title: "",
                                                message: response.message ?? "Receipt could not be generated.".translated(),
                                                on: viewController)
                        return
                    }
                    let preview = PreviewImageVC(nibName: nil, bundle: nil)
                    preview.type = AttachmentTypeString.DOCUMENT
                    preview.selectedFileURL = url
                    preview.modalPresentationStyle = .fullScreen
                    viewController.present(preview, animated: true)

                case .failure(let error):
                    CustomAlert().showAlert(title: "",
                                            message: error.localizedDescription,
                                            on: viewController)
                }
            }
        }
    }
}
