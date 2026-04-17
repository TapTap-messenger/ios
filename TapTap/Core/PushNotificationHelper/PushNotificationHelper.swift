//
//  PushNotificationHelper.swift
//  TapTap
//
//  Created by cqlm2 on 05/08/25.
//

import Foundation
import UIKit

// MARK: - User Notifications Delegate
extension AppDelegate: UNUserNotificationCenterDelegate {
    
    class var sharedDelegate: AppDelegate {
        return (UIApplication.shared.delegate as? AppDelegate)!
    }
    
    //MARK: - register for push notifications
    func registerForPushNotifications() {
        UNUserNotificationCenter.current().delegate = self
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) {
            (granted, error) in
            // 1. Check if permission granted
            guard granted else { return }
            // 2. Attempt registration for remote notifications on the main thread
            DispatchQueue.main.async {
                UIApplication.shared.registerForRemoteNotifications()
            }
        }
    }
    
    //MARK: - Notification work and device token
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        // 1. Convert device token to string
        let tokenParts = deviceToken.map { data -> String in
            return String(format: "%02.2hhx", data)
        }
        let token = tokenParts.joined()
        voipRegistration()
        // 2. Print device token to use for PNs payloads
        Store.deviceToken = token
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        // 1. Print out error if PNs registration not successful
        print("Failed to register for remote notifications with error: \(error)")
        Store.deviceToken = "simulator/error"
    }
    
    //func application(_ application: UIApplication,
               //      didReceiveRemoteNotification userInfo: [AnyHashable: Any],
//                     fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
//        
//        print("SILENT PUSH RECEIVED")
//        print("Payload:", userInfo)
//        print("App state:", application.applicationState.rawValue)
//        
//        guard let aps = userInfo["aps"] as? [String: Any],
//              let contentAvailable = aps["content-available"] as? Int,
//              contentAvailable == 1 else {
//            completionHandler(.noData)
//            return
//        }
//        
//        handleSilentPush(userInfo: userInfo) {
//            completionHandler(.newData)
//        }
//    }
    
    
//    func handleSilentPush(userInfo: [AnyHashable: Any], completion: @escaping () -> Void) {
//        
//        guard let data = userInfo["data"] as? [String: Any],
//              let pushType = data["code"] as? String else {
//            completion()
//            return
//        }
//        
//        
//        switch pushType {
//        case "23":
//            if let call = callManager.calls.first {
//                callManager.end(call: call)
//            }
//            
//        default :
//            break
//        }
//        print("Silent push type:", pushType)
//        completion()
//       
//    }
    
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        print("willPresent notification",notification.request.content.userInfo)
        
        if RTMServices.shared.isInCall == true || AppCallManager.shared.isCallActive {
            completionHandler([])
        } else {
            if let data = notification.request.content.userInfo["data"] as? [String:Any], Store.autoLogin == true {
                if let pushType = data["code"] as? String {
                    
                    if pushType == "21" { //WebRTC Chat Push
                        if let topVc = UIApplication.topViewController() {
                            if topVc.isKind(of: WebRTCChatVC.self), let _ = data["userId"] as? Int  {
                                NotificationCenter.default.post(name: Notification.Name("WebRTCChatPush"), object: nil, userInfo: data)
                                
                                //if String(senderId) == (topVc as? WebRTCChatVC)?.otherUserID {
                                    completionHandler([])
                               // } else {
                               //     completionHandler([.badge,.banner,.sound])
                               // }
                                
                            } else if topVc.isKind(of: MessagesAndStoryProfileVC.self) {
                                NotificationCenter.default.post(name: Notification.Name("WebRTCChatPush"), object: nil, userInfo: data)
                                completionHandler([.badge,.banner,.sound])
                            } else {
                                completionHandler([.badge,.banner,.sound])
                            }
                        }
                    } else if pushType == "19" { //WebRTC Group Chat Push
                        
                        if let topVc = UIApplication.topViewController() {
                            
                            if topVc.isKind(of: GroupChatVC.self), let groupId = data["groupId"] as? String, let intGroupId = Int(groupId) {
                                NotificationCenter.default.post(name: Notification.Name("WebRTCGroupChatPush"), object: nil, userInfo: data)
                                if intGroupId == (topVc as? GroupChatVC)?.groupId {
                                    completionHandler([])
                                } else {
                                    completionHandler([.badge,.banner,.sound])
                                }
                                
                            } else {
                                completionHandler([.badge,.banner,.sound])
                            }
                            
                        }
                        
                        
                    } else if pushType == "8" || pushType == "20" {
                        
                        if let tabBarController  = rootController1 as? TabBarVC , let navController = tabBarController.selectedViewController as? UINavigationController ,  let visibleViewController = navController.visibleViewController {
                            if let controller = visibleViewController as? MessagesAndStoryProfileVC {
                                controller.showRequestsCount()
                            }
                        }
                        completionHandler([.badge,.banner,.sound])
                    } else if pushType == "9" {
                        
                        if let _ = data["userId"] as? Int ,let msg = data["title"] as? String {
                            if msg.contains("rejected your friend request") {
                                completionHandler([])
                            } else {
                                completionHandler([.badge,.banner,.sound])
                            }
                        }
                        
                    } else {
                        completionHandler([.badge,.banner,.sound])
                    }
                }
            }
        }
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let Json = (response.notification.request.content.userInfo)
        
        if let data = Json["data"] as? [String:Any], Store.autoLogin == true {
            if let pushType = data["code"] as? String {
                
                if pushType == "7" { //New message
                    if let senderId = data["userId"] as? String, let _ = Int(senderId) {
//                        let storyboard = UIStoryboard.init(name: "Main", bundle: Bundle.main)
//                        guard let vc = storyboard.instantiateViewController(withIdentifier: "ChatVC") as? ChatVC else { return }
//                        guard let topVC = UIApplication.topViewController() else { return }
//                        vc.userImage = ((userImageURL) + (data["userImage"] as? String ?? ""))
//                        vc.userName = data["userName"] as? String ?? ""
//                        vc.userIdChat = intId
//                        let tabVC = storyboard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
//                        tabVC.selectedIndex = 1
//                        vc.hidesBottomBarWhenPushed = true
//                        topVC.navigationController?.pushViewController(vc, animated: true)
                    }
                    
                } else if pushType == "1" { //New order receive to proivider
                    let storyboard = UIStoryboard.init(name: "Main", bundle: Bundle.main)
                    let vc = storyboard.instantiateViewController(withIdentifier: "OrdersVC") as! OrdersVC
                    let tabVC = storyboard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
                    tabVC.selectedIndex = 1
                    vc.hidesBottomBarWhenPushed = false
                    guard let topVC = UIApplication.topViewController() else { return }
                    topVC.navigationController?.pushViewController(vc, animated: true)
                    
                } else if pushType == "2" || pushType == "3" { //order in progress for user|| order completed for user
                    let storyboard = UIStoryboard.init(name: "Main", bundle: Bundle.main)
                    let vc = storyboard.instantiateViewController(withIdentifier: "ProductListPersonalVC") as! ProductListPersonalVC
                    let tabVC = storyboard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
                    tabVC.selectedIndex = 1
                    guard let topVC = UIApplication.topViewController() else { return }
                    topVC.navigationController?.pushViewController(vc, animated: true)
                    
                } else if pushType == "4" { // order receive by user
                    
                } else if pushType == "5" { // order cancellation req to proivider
                    let storyboard = UIStoryboard.init(name: "Main", bundle: Bundle.main)
                    let vc = storyboard.instantiateViewController(withIdentifier: "CancellationRequestsVC") as! CancellationRequestsVC
                    let tabVC = storyboard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
                    tabVC.selectedIndex = 1
                    guard let topVC = UIApplication.topViewController() else { return }
                    topVC.navigationController?.pushViewController(vc, animated: true)
                } else if pushType == "8" { //Follow request receive
                    let storyboard1 = UIStoryboard.init(name: "Main", bundle: Bundle.main)
                    let storyboard = UIStoryboard.init(name: "PersonalUse", bundle: Bundle.main)
                    let vc = storyboard.instantiateViewController(withIdentifier:  "FriendRequestVC") as! FriendRequestVC
                    vc.accessibilityHint = "tabFriendReq"
                    let tabVC = storyboard1.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
                    tabVC.selectedIndex = 1
                    
                    vc.hidesBottomBarWhenPushed = true
                    guard let topVC = UIApplication.topViewController() else { return }
                    topVC.navigationController?.pushViewController(vc, animated: true)
                } else if pushType == "9" {
                    if let _ = data["userId"] as? Int ,let msg = data["title"] as? String {
                        if msg.contains("rejected your friend request") {
                            return
                        } else {
//                            let storyboard = UIStoryboard.init(name: "Main", bundle: Bundle.main)
//                            guard let vc = storyboard.instantiateViewController(withIdentifier: "ChatVC") as? ChatVC else { return }
//                            guard let topVC = UIApplication.topViewController() else { return }
//                            vc.userImage = ((userImageURL) + (data["userImage"] as? String ?? ""))
//                            vc.userName = data["userName"] as? String ?? ""
//                            vc.userIdChat = senderId
//                            let tabVC = storyboard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
//                            tabVC.selectedIndex = 1
//                            vc.hidesBottomBarWhenPushed = true
//                            topVC.navigationController?.pushViewController(vc, animated: true)
                        }
                    }
                } else if pushType == "20" { //Msg request receive
                    let storyboard1 = UIStoryboard.init(name: "Main", bundle: Bundle.main)
                    let storyboard = UIStoryboard.init(name: "PersonalUse", bundle: Bundle.main)
                    let vc = storyboard.instantiateViewController(withIdentifier:  "FriendRequestVC") as! FriendRequestVC
                    vc.accessibilityHint = "MsgReq"
                    vc.hidesBottomBarWhenPushed = true
                    let tabVC = storyboard1.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
                    tabVC.selectedIndex = 1
                    //                    let navigationController = UINavigationController(rootViewController: vc)
                    //                    navigationController.viewControllers = [tabVC, vc]
                    //                    navigationController.navigationBar.isHidden = true
                    //                    UIApplication.shared.windows.first?.rootViewController = navigationController
                    guard let topVC = UIApplication.topViewController() else { return }
                    topVC.navigationController?.pushViewController(vc, animated: true)
                } else if pushType == "13" { // for post reaction
                    
                    if let _ = data["user2Id"] as? Int {
//                        let storyboard = UIStoryboard.init(name: "Main", bundle: Bundle.main)
//                        guard let vc = storyboard.instantiateViewController(withIdentifier: "ChatVC") as? ChatVC else { return }
//                        //let navigationController = UINavigationController(rootViewController: vc)
//                        // navigationController.navigationBar.isHidden = true
//                        vc.userImage = ((userImageURL) + (data["userImage"] as? String ?? ""))
//                        vc.userName = data["userName"] as? String ?? ""
//                        vc.userIdChat = senderId
//                        let tabVC = storyboard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
//                        tabVC.selectedIndex = 1
//                        vc.hidesBottomBarWhenPushed = true
//                        //navigationController.viewControllers = [tabVC,vc]
//                        // UIApplication.shared.windows.first?.rootViewController = navigationController
//                        guard let topVC = UIApplication.topViewController() else { return }
//                        topVC.navigationController?.pushViewController(vc, animated: true)
                    }
                    
                } else if pushType == "14" { // for story Reaction
                    if let _ = data["user2Id"] as? Int {
//                        let storyboard = UIStoryboard.init(name: "Main", bundle: Bundle.main)
//                        guard let vc = storyboard.instantiateViewController(withIdentifier: "ChatVC") as? ChatVC else { return }
//                        // let navigationController = UINavigationController(rootViewController: vc)
//                        // navigationController.navigationBar.isHidden = true
//                        vc.userImage = ((userImageURL) + (data["userImage"] as? String ?? ""))
//                        vc.userName = data["userName"] as? String ?? ""
//                        vc.userIdChat = senderId
//                        let tabVC = storyboard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
//                        tabVC.selectedIndex = 1
//                        //navigationController.viewControllers = [tabVC,vc]
//                        // UIApplication.shared.windows.first?.rootViewController = navigationController
//                        guard let topVC = UIApplication.topViewController() else { return }
//                        topVC.navigationController?.pushViewController(vc, animated: true)
                    }
                } else if pushType == "16" { //Added in new group
                    
                    if let groupID = data["groupId"] as? String,let intID = Int(groupID) {
                        let storyboard = UIStoryboard.init(name: "Main", bundle: Bundle.main)
                        let groupStoryboard = UIStoryboard.init(name: "GroupChat", bundle: Bundle.main)
                        guard let vc = groupStoryboard.instantiateViewController(withIdentifier: "GroupChatVC") as? GroupChatVC else { return }
                        vc.groupImg = (data["groupImage"] as? String ?? "")
                        vc.groupName = data["groupName"] as? String ?? ""
                        vc.groupId = intID
                        let tabVC = storyboard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
                        tabVC.selectedIndex = 1
                        vc.hidesBottomBarWhenPushed = true
                        guard let topVC = UIApplication.topViewController() else { return }
                        topVC.navigationController?.pushViewController(vc, animated: true)
                    }
                    
                } else if pushType == "17" { //Receive group join request to admin
                    if let groupID = data["groupId"] as? String, let intID = Int(groupID) {
                        let storyboard = UIStoryboard.init(name: "Main", bundle: Bundle.main)
                        let groupStoryboard = UIStoryboard.init(name: "GroupChat", bundle: Bundle.main)
                        guard let vc = groupStoryboard.instantiateViewController(withIdentifier: "GroupReqListVC") as? GroupReqListVC else { return }
                        vc.groupID = intID
                        let tabVC = storyboard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
                        tabVC.selectedIndex = 1
                        vc.hidesBottomBarWhenPushed = true
                        guard let topVC = UIApplication.topViewController() else { return }
                        topVC.navigationController?.pushViewController(vc, animated: true)
                    }
                    
                } else if pushType == "18" { // Group Request accept by admin
                    if let groupID = data["groupId"] as? String,let intID = Int(groupID) {
                        let storyboard = UIStoryboard.init(name: "Main", bundle: Bundle.main)
                        let groupStoryboard = UIStoryboard.init(name: "GroupChat", bundle: Bundle.main)
                        guard let vc = groupStoryboard.instantiateViewController(withIdentifier: "GroupChatVC") as? GroupChatVC else { return }
                        vc.groupImg = (data["groupImage"] as? String ?? "")
                        vc.groupName = data["groupName"] as? String ?? ""
                        vc.groupId = intID
                        let tabVC = storyboard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
                        tabVC.selectedIndex = 1
                        vc.hidesBottomBarWhenPushed = true
                        guard let topVC = UIApplication.topViewController() else { return }
                        topVC.navigationController?.pushViewController(vc, animated: true)
                    }
                } else if pushType == "21" { // WebRTC chat Message
                    if let senderId = data["userId"] as? Int {
                        guard let topVC = UIApplication.topViewController() else { return }

                        // CASE: Already in chat screen
                        if let currentChat = topVC as? WebRTCChatVC {

                            if currentChat.otherUserID == String(senderId) {
                                // Same chat →
                                return
                            } else {
                                // Different chat → pop first, then push new chat
                                currentChat.cleanupConnections()
                                currentChat.navigationController?.popViewController(animated: false)

                                DispatchQueue.main.async {
                                    self.openChatScreen(senderId: senderId, data: data)
                                }
                                return
                            }
                        }

                        // CASE: Not in chat, open directly
                        openChatScreen(senderId: senderId, data: data)
                    }
                } else if pushType == "19" { // WebRTC group Message //groupName groupId groupImage
                    
                    if let groupId = data["groupId"] as? String, let intGroupId = Int(groupId) {
                        guard let topVC = UIApplication.topViewController() else { return }

                        // CASE: Already in Group chat screen
                        if let currentChat = topVC as? GroupChatVC {

                            if (currentChat.groupId ?? 0) == (intGroupId) {
                                // Same chat →
                                return
                            } else {
                                // Different chat → pop first, then push new chat
                                currentChat.cleanupConnections()
                                currentChat.navigationController?.popViewController(animated: false)

                                DispatchQueue.main.async {
                                    self.openGroupChatScreen(groupId: intGroupId, data: data)
                                }
                                return
                            }
                        }

                        // CASE: Not in chat, open directly
                        self.openGroupChatScreen(groupId: intGroupId, data: data)
                    }
                } else if pushType == "24" { // incoming group video call
                    self.openGroupCallInvitationScreen(data: data)
                }
            }
        }
    }
    
    func openChatScreen(senderId: Int, data: [String: Any]) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)

        guard let vc = storyboard.instantiateViewController(withIdentifier: "WebRTCChatVC") as? WebRTCChatVC else { return }

        vc.userImage = userImageURL + (data["userImage"] as? String ?? "")
        vc.userName = data["userName"] as? String ?? ""
        vc.otherUserID = String(senderId)
        vc.hidesBottomBarWhenPushed = true

        if let topVC = UIApplication.topViewController(),
           let nav = topVC.navigationController {
            nav.pushViewController(vc, animated: true)
        }
    }

    
    func openGroupCallInvitationScreen(data: [String: Any]) {
        guard let callId = data["callId"] as? String, let roomId = data["roomId"] as? String, let callerName = data["userName"] as? String, let callType = data["callType"] as? String else {
            return
        }
        
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupCallInvitationVC") as? GroupCallInvitationVC else {
            return
        }

        vc.callType = callType
        vc.callId = callId
        vc.roomId = roomId
        vc.callerName = callerName
        vc.groupName = data["groupName"] as? String ?? ""
        vc.groupImgUrl = data["groupImage"] as? String ?? ""
        vc.acceptCallBack = { [weak self] liveKitUrl, liveKitToken, callType, groupName, groupImgUrl, callId in
            guard let _ = self else { return }
            
            CallInvitationService.shared().showGroupCallView(liveKitURL: liveKitUrl, liveKitToken: liveKitToken, groupName: groupName, groupImgUrl: groupImgUrl, callMode: callType, callId: callId, initiater: false)
            
        }
        
        if let topVC = UIApplication.topViewController(),
           let nav = topVC.navigationController {
            nav.pushViewController(vc, animated: true)
        }
        
    }
    
    
    func openGroupChatScreen(groupId: Int, data: [String: Any]) {
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)

        guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupChatVC") as? GroupChatVC else { return }

        vc.groupId = groupId
        vc.groupImg = data["groupImage"] as? String ?? ""
        vc.groupName = data["groupName"] as? String ?? "appName"
        vc.hidesBottomBarWhenPushed = true

        if let topVC = UIApplication.topViewController(),
           let nav = topVC.navigationController {
            nav.pushViewController(vc, animated: true)
        }
    }
    
    
}
