//
//  MenuRedirect.swift
//  VsSchoolChimes
//
//  Created by Admin on 11/12/24.
//

import Foundation
import UIKit
@available(iOS 14.0, *)
class MenuRedirectHandler {
    static let shared = MenuRedirectHandler()
    static func createInstance() -> MenuRedirectHandler {
        return MenuRedirectHandler()
    }
    var getValue = 1
    var items : [String] = [ MenuStringFile.Communication,MenuStringFile.ImagePdf,MenuStringFile.VideoUpload,MenuStringFile.NoticeBoard,MenuStringFile.LeaveRequest,MenuStringFile.Assignment,MenuStringFile.OnlineMeeting,MenuStringFile.Homework,MenuStringFile.AttendanceMarking,MenuStringFile.MessagesFromManagement,MenuStringFile.InteractionWithStudent,MenuStringFile.LessonPlan,MenuStringFile.PTM,MenuStringFile.SchoolClassEvents,MenuStringFile.SchoolNeeds,MenuStringFile.VeryImportantInfo,MenuStringFile.AbsenteesReport,MenuStringFile.SchoolStrength,MenuStringFile.DailyCollection,MenuStringFile.StudentReport,MenuStringFile.FeePendingReport,MenuStringFile.MarkYourAttendance,MenuStringFile.StaffWiseAttendanceReport]
    
    var Imgitems: [MenuImage] = [
        // MenuImage(id: 0, name: "Communication"),
        MenuImage(id: 1, name: "Absentees Report"),
        MenuImage(id: 2, name: "assignment"),
        MenuImage(id: 3, name: "Attendance marking"),
        MenuImage(id: 4, name: "Attendance Report"),
        MenuImage(id: 5, name: "Certificate Request"),
        MenuImage(id: 6, name: "Class Timetable"),
        MenuImage(id: 7, name: "Communication"),
        MenuImage(id: 8, name: "Daily Collection"),
        MenuImage(id: 9, name: "CalssEvent"),
        MenuImage(id: 10, name: "ExamTest"),
        MenuImage(id: 11, name: "ExamTest"),
        MenuImage(id: 12, name: "Fee Details"),
        MenuImage(id: 13, name: "PTM"),
        MenuImage(id: 14, name: "Fee Pending Report"),
        MenuImage(id: 15, name: "Homework"),
        MenuImage(id: 16, name: "Interaction with Staff"),
        MenuImage(id: 17, name: "Interaction with student"),
        MenuImage(id: 18, name: "Request Leave"),
        MenuImage(id: 19, name: "Lesson Plan"),
        MenuImage(id: 20, name: "LSRW"),
        MenuImage(id: 21, name: "Mark Your Attendance"),
        MenuImage(id: 22, name: "Messages from management"),
        MenuImage(id: 23, name: "Notice Board"),
        MenuImage(id: 24, name: "Online Meeting"),
        MenuImage(id: 25, name: "PTM"),
        MenuImage(id: 26, name: "PTM"),
        MenuImage(id: 27, name: "QuizExam"),
        MenuImage(id: 28, name: "PTM"),
        MenuImage(id: 29, name: "CalssEvent"),
        MenuImage(id: 30, name: "School Needs"),
        MenuImage(id: 31, name: "School strength"),
        MenuImage(id: 32, name: "PTM"),
        MenuImage(id: 33, name: "Staff Wise Attendance Report"),
        MenuImage(id: 34, name: "PTM"),
        MenuImage(id: 35, name: "Student Report"),
        MenuImage(id: 36, name: "important"),
        MenuImage(id: 37, name: "Your Profile"),
        MenuImage(id: 38, name: "ExamTest" ),
        MenuImage(id: 39, name: "Attachements"),
        MenuImage(id: 40, name: "Rewards"),
        MenuImage(id: 41, name: "Exam Marks"),
        MenuImage(id: 194, name: "Finance"),
        MenuImage(id: 202, name: "Hostel Attendance"),
        MenuImage(id: 204, name: "Approve Staff Leave Request"),
        MenuImage(id: 203, name: "Apply Leave"),
        MenuImage(id: 205, name: "Live Bus Tracking"),
        MenuImage(id: 206, name: "DailyWeekly Test"),
        MenuImage(id: 207, name: "Parent Concerns"),
        MenuImage(id: Menu_id.discountReport, name: "finance"),
        // TODO: swap in a dedicated Library icon once design provides one.
        MenuImage(id: Menu_id.library, name: "Notice Board")


    ]
    
    var receiverItems : [String] = [ MenuStringFile.Communication,ReceiverMenuItems.Homework ,ReceiverMenuItems.ExamTest,ReceiverMenuItems.ExamMarks,ReceiverMenuItems.ImagePdf,ReceiverMenuItems.Video,ReceiverMenuItems.NoticeBoard,ReceiverMenuItems.Assignment,ReceiverMenuItems.OnlineMeeting,ReceiverMenuItems.AttendanceReport,ReceiverMenuItems.EventsHolidays,ReceiverMenuItems.RequestLeave,ReceiverMenuItems.FeeDetails,ReceiverMenuItems.InteractionWithStaff,ReceiverMenuItems.QuizExam,ReceiverMenuItems.LSRW,ReceiverMenuItems.ClassTimetable,ReceiverMenuItems.CertificateRequest,ReceiverMenuItems.PTM,ReceiverMenuItems.Map]
    
    var receiverImageItems : [String] = ["Communication","Homework" ,"ExamTest","Exam Marks","ImagePdf","Video","Notice Board","receiver_assignment","online_meeting","attendance_report","Events","Request Leave","Fee Details","Interaction with Staff","QuizExam","LSRW","Class Timetable","Certificate Request","PTM","MySchoolBus","DailyWeekly Test","Parent Concerns"]
    
    //MARK: COMMONPAGE FOR MULTIPLE SCHOOL LIST PAGE
    func SchoolListVc(from viewController: UIViewController) {
        let vc = SchoolListVC(nibName: nil, bundle: nil)
        vc.login_astype = 1
        vc.come_fromLogin = true
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    
    //MARK: SenderSideMenuViewContoller Starts
    func senderHomeWorkNavigate(from viewController: UIViewController) {
        let vc = SenderSideHomeWorkViewController(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func senderCommunicationNavigate(from viewController: UIViewController) {
        let vc = ComunicationVC(nibName: nil, bundle: nil)
//        let vc = CommonPagenationVc(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
        
    }
    func senderNoticeboardNavigate(from viewController: UIViewController) {
        let vc = SenderNoticeBoardVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func senderPtmNavigate(from viewController: UIViewController,PushNotiMsgId : String) {
        let vc = NewPtmVC(nibName: nil, bundle: nil)
        vc.pushNotiMsgId = PushNotiMsgId
        vc.modalPresentationStyle = .fullScreen
        let transition = CATransition()
        transition.duration = 0.3
        transition.type = .fade
        transition.subtype = .fromTop
        viewController.view.window?.layer.add(transition, forKey: kCATransition)
        viewController.present(vc, animated: false, completion: nil) // animated: false to avoid default animation
    }
    
    func senderEventNavigate(from viewController: UIViewController) {
        let vc = EventsVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func senderLeaveRequestNavigate(
        from viewController: UIViewController,
        PushnotiMsg_id : String) {
            let vc = SenderLeaveRqstVC(nibName: nil, bundle: nil)
            vc.modalPresentationStyle = .fullScreen
            viewController.present(vc, animated: true)
        }
    func SenderLSRWVCNavigate(from viewController: UIViewController){
        if #available(iOS 15.0, *) {
            let vc = LSRWVC(nibName: nil, bundle: nil)
            vc.modalPresentationStyle = .fullScreen
            viewController.present(vc, animated: true)
        }
    }
    func senderAssignmentNavigate(from viewController: UIViewController) {
        let vc = SenderAssignmentTextViewController(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
        
    }
    
    func senderOnlineNavigate(from viewController: UIViewController) {
        let vc = OnlineMeetingVC(nibName: nil, bundle: nil)
        vc.passvalue = 1
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func Senderchat(from viewController: UIViewController){
        let vc = IntractwithStudentVc(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func senderLessonplanNavigate(from viewController: UIViewController) {
        if #available(iOS 15.0, *) {
            let vc = LessonPlanVC(nibName: nil, bundle: nil)
            vc.modalPresentationStyle = .fullScreen
            viewController.present(vc, animated: true)
        }
    }
    
    func senderStudentreportNavigate(from viewController: UIViewController) {
        let vc = ReportStudentListVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
        
        
    }
    func senderMarkAttendence(from viewController: UIViewController) {
        let vc = MarkAttendenceVC (nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func senderMarkAttendanceNavigate(from viewController: UIViewController) {
        let vc = LocationViewController(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func senderAbsenteesReport(from viewController: UIViewController) {
        let vc = NewAbsenteesViewController(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func senderDiscountReportNavigate(from viewController: UIViewController) {
        let vc = DiscountReportVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }

    /// School side Library: staff issued books + the two reports.
    /// The audience is fixed here, so the module never shows a student / staff
    /// switch — the staff token decides what the API returns.
    func senderLibraryNavigate(from viewController: UIViewController) {
        let vc = LibraryHomeVC(nibName: nil, bundle: nil)
        vc.audience = .staff
        vc.token = UserDefaultFileManager.get_staff_Details()?.access_token ?? ""
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }

    /// Parent side Library: the child's issued books + the two reports.
    func receiverLibraryNavigate(from viewController: UIViewController) {
        let vc = LibraryHomeVC(nibName: nil, bundle: nil)
        vc.audience = .students
        vc.token = UserDefaultFileManager.get_child_Details()?.access_token ?? ""
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }

    func senderFeePendingNavigate(from viewController: UIViewController) {
        if #available(iOS 15.0, *) {
            let vc = PendingFeeReportViewController(nibName: nil, bundle: nil)
            vc.modalPresentationStyle = .fullScreen
            viewController.present(vc, animated: true)
        }
    }
    
    func senderSchoolStrength(from viewController: UIViewController) {
        let vc = SchoolStrengthVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
        
    }
    
    func senderMgmt(from viewController: UIViewController,Notification_MsgId : String) {
        let vc = MessageFromManagementViewController(nibName: nil, bundle: nil)
        vc.Pushnotification_msgId = Notification_MsgId
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
        
    }
    func senderQuiz(from viewController: UIViewController) {
        let vc = QuistionPagenationVc(nibName: nil, bundle: nil)
        vc.page1 = SenderQuizVc(nibName: nil, bundle: nil)
        vc.page2 = ReportsQuizVc(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
        
    }
    
    func senderLocationNavigate(from viewController: UIViewController) {
        let vc = LocationViewController(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func senderImportantInfoNavigate(from viewController: UIViewController) {
        let vc = ImportantInfoViewController(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    func senderSchoolNeedsNavigate(from viewController: UIViewController) {
        let vc = ImportantInfoViewController(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
        
    }
    func senderAttachment(from viewController: UIViewController) {
        let vc = SenderAttachmentVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
        
    }
    func senderDailyCollectionNavigate(from viewController: UIViewController) {
        if #available(iOS 15.0, *) {
            let vc = NewDailyCollectionViewController(nibName: nil, bundle: nil)
            vc.modalPresentationStyle = .fullScreen
            viewController.present(vc, animated: true)
        }
        
    }
    func StaffWiseAttendance(from viewController: UIViewController) {
        let vc = StaffWiseAttendaceVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func senderExamMarkNavigate(from viewController: UIViewController) {
        let vc = staffExamMarkVC(nibName: nil, bundle: nil)
//        let vc = EnterMarkVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    
    //MARK: ResiverSideMenuViewContoller Starts
    func receiverCommunicationNavigate(from viewController: UIViewController,PushNotiMsgId:String) {
        if #available(iOS 15.0, *) {
            let vc = ParentCommunicationVc(nibName: nil, bundle: nil)
            vc.clickedMessageId = PushNotiMsgId
            vc.modalPresentationStyle = .fullScreen
            viewController.present(vc, animated: true)
        }
    }
    
    func receiverPtmNavigate(from viewController: UIViewController) {
        let vc = PtmNavigationVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    func receiverFeeDetails(from viewController: UIViewController) {
        let vc = FeeDetails(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    func receiverPauckt(from viewController: UIViewController) {
        let vc = CustomTabVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    @available(iOS 14.0, *)
    func receiverNoticeBoardNavigate(from viewController: UIViewController,PushNotiMsgId:String) {
        let vc = ReciverNoticeBoardVC(nibName: nil, bundle: nil)
        vc.clickedMessageId = PushNotiMsgId
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func receiverAssignmentNavigate(from viewController: UIViewController,PushNotiMsgId:String) {
        let vc = AssignmentListVC(nibName: nil, bundle: nil)
        vc.clickedMessageId = PushNotiMsgId
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
        
    }
    
    
    func receiverExamTestNavigate(from viewController: UIViewController) {
        let vc = ExamDetailsVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func receiverLsrwNavigate(from viewController: UIViewController,PushNotiMsgId:String) {
        let vc = LsrwListShowViewController(nibName: nil, bundle: nil)
        vc.PushNotiMsgId = PushNotiMsgId
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func receiverclassTimeTable(from viewController: UIViewController) {
        let vc = TimetableVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: false)
    }
    
    func receiverchat(from viewController: UIViewController){
        let vc = InteractionVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        vc.passvalue = 1
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func receiverAttachment(from viewController: UIViewController,PushNotiMsgId:String){
        let vc = AttachmentsVc(nibName: nil, bundle: nil)
        vc.clickedMessageId = PushNotiMsgId
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    func receiverEvent(from viewController: UIViewController,PushNotiMsgId:String){
        let pageVC = EventResiverVC(nibName: nil, bundle: nil)  // Make sure your XIB is named PageVC.xib
        pageVC.clickedMessageId = PushNotiMsgId
        pageVC.modalPresentationStyle = .fullScreen
        viewController.present(pageVC, animated: true, completion: nil)
    }
    
    func receiverOnlineNavigate(from viewController: UIViewController) {
        let vc = OnlineMeetingVC(nibName: nil, bundle: nil)
        vc.passvalue = 2
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func resiverExamMark(from viewController: UIViewController){
        let vc = ExamDetailsVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    func receiverCertificateRequest(from viewController: UIViewController){
        let vc = certificateReqVc(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    
    func receiverHomework(from viewController: UIViewController,PushNotiMsgId:String){
        let vc = homeWorkVc(nibName: nil, bundle: nil)
        vc.clickedMessageId = PushNotiMsgId
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
    func receiverAttendancereport(
        from viewController: UIViewController,
        PushNotiMsgId:String){
            let vc = ReciverAttendanceReportVC(nibName: nil, bundle: nil)
            vc.pushNotiMsg_id = PushNotiMsgId
            vc.modalPresentationStyle = .fullScreen
            viewController.present(vc, animated: true)
        }
    func QuizExam(from viewController: UIViewController,PushNotiMsgId:String){
        let vc = QuizVC(nibName: nil, bundle: nil)
        vc.PushNotiMsgId = PushNotiMsgId
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }

    func staffApplyLeave(from viewContorller: UIViewController){
        let vc = ApplyLeaveReqVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewContorller.present(vc, animated: true)
    }
    
    func HostelManagment(from viewContorller: UIViewController){
        let vc = HostelListVc(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewContorller.present(vc, animated: true)
    }
    
    func StaffLeaveRequest(from viewContorller: UIViewController){
        let vc = SenderLeaveRqstVC(nibName: nil, bundle: nil)
        vc.isPrincipal = true
        vc.modalPresentationStyle = .fullScreen
        viewContorller.present(vc, animated: true)
    }
    func ResiverHostelManagment(from viewContorller: UIViewController){
        let vc = parentHostelDashboardVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewContorller.present(vc, animated: true)
    }
    
    func busTacking(from viewContorller: UIViewController){
        let vc = BusTrakingVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewContorller.present(vc, animated: true)
    }
    
    func Whereismybus(from viewContorller: UIViewController){
        let vc = whereismybusVc(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewContorller.present(vc, animated: true)
    }
    
    func buslist(from viewContorller: UIViewController,loginasType :Int,is_ownbustraking:Bool){
        let vc = busListVC(nibName: nil, bundle: nil)
        vc.loginasType = loginasType
        vc.is_wonBustracking = is_ownbustraking
        vc.modalPresentationStyle = .fullScreen
        viewContorller.present(vc, animated: true)
    }
   
    
    func notifiactionBusRedrect(from viewContorller: UIViewController){
        let vc = whereismybusVc(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewContorller.present(vc, animated: true)
    }
    
    func createClasstestVc(from viewContorller: UIViewController){
        let vc = CreateClassTestVc(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewContorller.present(vc, animated: true)
    }
    
    func resiverClassTestVc(from viewContorller: UIViewController){
        let vc = ParentClassTestVc(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewContorller.present(vc, animated: true)
    }
    
    func resiverconcernListVc(from viewContorller: UIViewController,is_comefromNoti:Bool){
        let vc = commonConcernVc(nibName: nil, bundle: nil)
        vc.page1 = addConcernVc()
        vc.page2 = concernListVc()
        vc.is_comefromNoti = is_comefromNoti
        vc.modalPresentationStyle = .fullScreen
        viewContorller.present(vc, animated: true)
        
       
    }
    func senderconcernListVc(from viewContorller: UIViewController){
        let vc = concernListVc()
        vc.loginAsType = 1
        vc.modalPresentationStyle = .fullScreen
        viewContorller.present(vc, animated: true)
    }
}

struct MenuImage{
    let id:Int
    let name:String
}
