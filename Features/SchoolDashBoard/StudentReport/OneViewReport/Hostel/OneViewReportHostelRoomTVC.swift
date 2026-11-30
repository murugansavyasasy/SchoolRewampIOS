//
//  OneViewReportHostelRoomTVC.swift
//  School Chimes
//
//  Hostel: Room / Bed / Floor tiles inside the room card (part of a multi-row card).
//  Layout: OneViewReportHostelRoomTVC.xib
//

import UIKit

final class OneViewReportHostelRoomTVC: OneViewReportExamCardRowTVC {
    static let id = "OneViewReportHostelRoomTVC"

    @IBOutlet weak var roomTile: UIView!
    @IBOutlet weak var roomCaption: UILabel!
    @IBOutlet weak var roomValue: UILabel!
    @IBOutlet weak var bedTile: UIView!
    @IBOutlet weak var bedCaption: UILabel!
    @IBOutlet weak var bedValue: UILabel!
    @IBOutlet weak var floorTile: UIView!
    @IBOutlet weak var floorCaption: UILabel!
    @IBOutlet weak var floorValue: UILabel!

    override var middlePadding: CGFloat { 14 }

    override func awakeFromNib() {
        super.awakeFromNib()
        for tile in [roomTile, bedTile, floorTile] {
            tile?.backgroundColor = OneViewReportExamColor.readout
            tile?.layer.cornerRadius = 14
            tile?.isAccessibilityElement = true
        }
        roomCaption.text = "Room".translated()
        bedCaption.text = "Bed".translated()
        floorCaption.text = "Floor".translated()
        // Room and bed numbers in a fixed-width font, as in the design.
        roomValue.font = .monospacedSystemFont(ofSize: 18, weight: .semibold)
        bedValue.font = .monospacedSystemFont(ofSize: 18, weight: .semibold)
    }

    func configure(room: String, bed: String, floor: String) {
        roomValue.text = room.isEmpty ? "—" : room
        bedValue.text = bed.isEmpty ? "—" : bed
        floorValue.text = floor.isEmpty ? "—" : floor
        roomTile.accessibilityLabel = "\(roomCaption.text ?? ""), \(roomValue.text ?? "")"
        bedTile.accessibilityLabel = "\(bedCaption.text ?? ""), \(bedValue.text ?? "")"
        floorTile.accessibilityLabel = "\(floorCaption.text ?? ""), \(floorValue.text ?? "")"
    }
}
