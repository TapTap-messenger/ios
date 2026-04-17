//
//  GroupChat+UIMenu.swift
//  TapTap
//
//  Created by cqlm2 on 24/10/25.
//

import Foundation
import UIKit
import MCEmojiPicker
import EmojisReactionKit
import Kingfisher

extension GroupChatVC {
    
     func showOptionButtons() {
        var menuChildren = [UIAction]()
        
        let groupRequest = UIAction(title: NSLocalizedString("Group Requests", comment: ""), image: UIImage(systemName: "person.3"), handler: {  [weak self] (_) in
            guard let self = self else { return }
            guard let groupID = self.groupId else { return }
            let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupReqListVC") as? GroupReqListVC else { return }
            vc.groupID = groupID
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        })
        
         let clearChat = UIAction(title: NSLocalizedString("Clear chat", comment: ""), image: UIImage(systemName: "trash"), handler: { [weak self] (_) in
             guard let self = self else { return }
             self.view.endEditing(true)
             self.handleClearChat()
         })
         
         
         let settings = UIAction(title: NSLocalizedString("Settings", comment: ""), image: UIImage(systemName: "slider.horizontal.2.square"), handler: { [weak self] (_) in
             guard let self = self, let groupID = self.groupId else { return }
             self.view.endEditing(true)
             let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
             guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupInfoVC") as? GroupInfoVC else { return }
             vc.groupID = groupID
             vc.hidesBottomBarWhenPushed = true
             self.navigationController?.pushViewController(vc, animated: true)
         })
         
        if self.viewModel.groupDetailBody?.isAdmin == 1 {
            menuChildren.append(groupRequest)
        }
        
         menuChildren.append(clearChat)
         menuChildren.append(settings)
         
        let menu = UIMenu(title: "", children: menuChildren)
        self.btnOption.menu = menu
        self.btnOption.showsMenuAsPrimaryAction = true
    }
    
    
     func showCallOptionButtons() {
        
        let voiceCall =   UIAction(title: NSLocalizedString("Voice Call", comment: ""), image: UIImage(named: "call-02 1"), handler: {  [weak self] (_) in
            guard let self = self else { return }
            
            self.checkCameraAndMicPermissions { granted in
                guard granted else {
                    self.showPermissionAlert()
                    return
                }
                self.shouldStartCall = true
                
                self.runWhenAppIsActiveGroupChatVC {
                    guard self.shouldStartCall else { return }
                    self.startGroupCall(callType: "audio")
                    self.shouldStartCall = false
                }
            }
            
        })
        
         let videoCall =  UIAction(title: NSLocalizedString("Video Call", comment: ""), image: UIImage(named: "video-02"),  handler: { [weak self] (_) in
             guard let self = self else { return }
             
             self.checkCameraAndMicPermissions { granted in
                 guard granted else {
                     self.showPermissionAlert()
                     return
                 }
                 self.shouldStartCall = true
                 
                 self.runWhenAppIsActiveGroupChatVC {
                     guard self.shouldStartCall else { return }
                     self.startGroupCall(callType: "video")
                     self.shouldStartCall = false
                 }
             }
             
             
             
         })
        
        let menu = UIMenu(title: "", image: nil, identifier: nil, options: [], children: [voiceCall,videoCall])
        btnCallingOption.menu = menu
        btnCallingOption.showsMenuAsPrimaryAction = true
    }

    func createContextMenu(with data: GroupMessageEntity, at index: Int) -> UIMenu {
        var menuChildren: [UIMenuElement] = []
        
        //Reply action
        let replyAction = UIAction(title: NSLocalizedString("Reply", comment: ""),image: UIImage(systemName: "arrowshape.turn.up.left"), identifier: .init("Reply")) { _ in
        }
        
        //Copy action
        let copyAction = UIAction(title: NSLocalizedString("Copy", comment: ""), image: UIImage(systemName: "doc.on.doc"),identifier: .init("Copy")) {  _ in
        }
        
        //Edit action
        let editAction = UIAction(title: NSLocalizedString("Edit", comment: ""), image: UIImage(systemName: "pencil"),identifier: .init("Edit")) {  _ in
        }
        
        //Pin action
        let title = data.isPinned == true ? NSLocalizedString("Unpin", comment: "") : NSLocalizedString("Pin", comment: "")
        let image = data.isPinned == true ? "pin.slash" : "pin"
        let pinAction = UIAction(title: title, image: UIImage(systemName: image ),identifier: .init("Pin")) {  _ in
        }
        
        //Delete action
        let deleteAction = UIAction(title: NSLocalizedString("Delete", comment: ""), image: UIImage(systemName: "xmark.bin"),identifier: .init("Delete"),attributes: [.destructive]) {  _ in
        }
        
        menuChildren.append(replyAction)
        
        if data.messageType == 1 {
            menuChildren.append(copyAction)
        }
        
        if data.messageType == 1 && data.isFromCurrentUser {
            menuChildren.append(editAction)
        }
        
        if let body = self.viewModel.groupDetailBody, (body.isAdmin == 1 || body.pinMessages == 1) {
             menuChildren.append(pinAction)
        }
        
        menuChildren.append(deleteAction)
        
        return UIMenu(options: [.displayInline],children: menuChildren)
    }
    
    
}
extension GroupChatVC {
    
    private func handleClearChat() {
        CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString(RegexMessage.clearChat.rawValue, comment: "")) { yss in
            
            CoreDataHelper.shared.clearGroupChat(forGroupId: String(self.groupId ?? 0)) { [weak self] success in
                guard let self = self else { return }
                if success {
                    self.messageEntity.removeAll()
                    self.pinnedMsgEntity.removeAll()
                }
            }
        } CancelMove: { noo in
            print("no tapped")
        }
    }
    
    private func handleCopyAction(with data: GroupMessageEntity) {
        if let textToCopy = data.message {
            UIPasteboard.general.string = textToCopy
            CommonUtilities.shared.showToast(message: NSLocalizedString("Copied to clipboard", comment: ""),color: AppColors.yellowNew.value,textColor: .black)
        }
    }
    
    private func handlePinAction(with data: GroupMessageEntity) {
        guard let msgId = data.id, let groupId = self.groupId, groupId != 0 else { return }
        let newPinStatus = !(data.isPinned)
        let timeStamp = newPinStatus == true ? Int64(Date().timeIntervalSince1970) : 0
        if newPinStatus {
            let currentlyPinned = self.messageEntity.filter { $0.isPinned }

            if currentlyPinned.count >= 3 {
                if let oldestPinned = currentlyPinned.min(by: { $0.pinnedTimeStamp < $1.pinnedTimeStamp }),
                   let oldestMsgId = oldestPinned.id {
                    
                    CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString("You already have 3 pinned messages. Pinning this will unpin your oldest pinned message.", comment: "")) {  [weak self] _ in
                        guard let self = self else { return }
                        CoreDataHelper.shared.pinGroupMessage(msgId: oldestMsgId, isPinned: false,timeStamp: timeStamp) { success in
                            if success {
                                DispatchQueue.main.async {
                                    if let oldIndex = self.messageEntity.firstIndex(where: { $0.id == oldestMsgId }) {
                                        self.messageEntity[oldIndex].isPinned = false
                                        let oldIndexPath = IndexPath(row: oldIndex, section: 0)
                                        self.groupChatTV.reloadRows(at: [oldIndexPath], with: .none)
                                    }
                                    self.pinnedMsgEntity.removeAll(where: { $0.id == oldestMsgId })
                                }

                                self.performPinAction(msgId: msgId, newPinStatus: newPinStatus, timeStamp: timeStamp)
                            }
                        }
                    } CancelMove: { no in
                        print("NO tapped")
                    }
                }
                return
            }
        }
        
        self.performPinAction(msgId: msgId, newPinStatus: newPinStatus, timeStamp: timeStamp)
    }
    
    private func performPinAction(msgId: String, newPinStatus: Bool, timeStamp: Int64) {
        let controlJson : [String: Any] = ["command": "pin_message", "targetId": msgId, "isPinned": newPinStatus, "pinnedAt": timeStamp, "groupId": String(self.groupId ?? 0), "senderId": String(Store.userDetails?.id ?? 0), "timestamp": Int64(Date().timeIntervalSince1970)]
        let _ = GroupWebRtcManager.shared.sendControlBroadcast(innerJson: controlJson)
        self.sendMailBox(innerJson: controlJson)
        CoreDataHelper.shared.pinGroupMessage(msgId: msgId, isPinned: newPinStatus, timeStamp: timeStamp) { [weak self] success in
            guard let self = self else { return }
            if success {
                DispatchQueue.main.async {
                    if let index = self.messageEntity.firstIndex(where: { $0.id == msgId }) {
                        self.messageEntity[index].isPinned = newPinStatus
                        let indexPath = IndexPath(row: index, section: 0)
                        self.groupChatTV.reloadRows(at: [indexPath], with: .none)
                    }
                    if newPinStatus {
                        if let pinnedMsg = self.messageEntity.first(where: { $0.id == msgId }) {
                            self.pinnedMsgEntity.append(pinnedMsg)
                        }
                    } else {
                        self.pinnedMsgEntity.removeAll(where: { $0.id == msgId })
                    }
                }
            }
        }
    }

    
    private func handleReplyAction(with data: GroupMessageEntity) {
        
        let result = canSendMessage(myId: "\(Store.userDetails?.id ?? 0)",intervalStatus: self.messageIntervalMillis)
        
        if !result.allowed {
            let secondsLeft = result.waitTime
            CommonUtilities.shared.showAlert(message: "Please wait \(secondsLeft) seconds before sending another message.")
            return
        }
        
        self.isMsgReply = true
        self.isMsgEdit = false
        self.msgEditObj = data
        self.replyVw.isHidden = false
        switch data.messageType {
        case 1 :
            self.replyMsglbl.text = data.message ?? ""
            self.replyImageVw.isHidden = true
        case 2:
            self.replyImageVw.isHidden = false
            self.replyImageVw.image =  UIImage(data: data.groupImage ?? Data())
            self.replyMsglbl.text = "\u{2B12} Photo"
        case 3:
            self.replyImageVw.isHidden = false
            self.replyMsglbl.text = "\u{25B6} Video"
            if let chatVideo = data.groupVideo, let videoURL = VideoHelper.url(for: chatVideo) {
                self.replyImageVw.kf.setImage(with: AVAssetImageDataProvider(assetURL: videoURL, seconds: 2))
            } else {
                self.replyImageVw.image = UIImage(named: "placeholder (1)")
            }
        case 4:
            self.replyMsglbl.text = "\u{266A} Audio"
            self.replyImageVw.isHidden = true
        case 5:
            self.replyMsglbl.text = "📄 PDF"
            self.replyImageVw.isHidden = true
        default:
            break
        }
        self.msgTextView.becomeFirstResponder()
        
    }
    
    private func handleEditAction(with data: GroupMessageEntity) {
        
        let result = canSendMessage(myId: "\(Store.userDetails?.id ?? 0)",intervalStatus: self.messageIntervalMillis)
        
        if !result.allowed {
            let secondsLeft = result.waitTime
            CommonUtilities.shared.showAlert(message: "Please wait \(secondsLeft) seconds before sending another message.")
            return
        }
        
        self.isMsgEdit = true
        self.isMsgReply = false
        self.msgEditObj = data
        self.replyVw.isHidden = false
        self.replyMsglbl.text = data.message ?? ""
        self.msgTextView.text = data.message ?? ""
        self.msgTextView.becomeFirstResponder()
    }
    
    
    private func handleDeleteAction(with data: GroupMessageEntity) {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "DeleteMsgAlertPopupVC") as? DeleteMsgAlertPopupVC else { return }
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.senderID = Int(data.senderId ?? "0")
        vc.callBack = { [weak self] deleteType in
            guard let self = self else { return }
            let isforBoth = deleteType == 2
            self.deleteGroupMsg(isforBoth: isforBoth, with: data)
        }
        self.present(vc, animated: true)
    }
    
    func deleteGroupMsg(isforBoth: Bool,with data: GroupMessageEntity) {
        
        guard let targetId = data.id, let groupId = self.groupId, groupId != 0 else { return }
        let timeStammp = Int64(Date().timeIntervalSince1970)
        
        if isforBoth {
            let controlJson: [String: Any] = ["command": "delete_message", "targetId": targetId, "groupId": String(groupId), "senderId": String(Store.userDetails?.id ?? 0), "timestamp": timeStammp ]
            let _ = GroupWebRtcManager.shared.sendControlBroadcast(innerJson: controlJson)
            self.sendMailBox(innerJson: controlJson)
        }
        
        if let index = self.messageEntity.firstIndex(where: {$0.id == targetId}) {
            self.messageEntity.remove(at: index)
        }
        
        self.pinnedMsgEntity.removeAll(where: {$0.id == targetId})
        CoreDataHelper.shared.deleteSingleGroupMessage(withId: targetId)
    }
    
    
}


extension GroupChatVC : ReactionPreviewDelegate, MCEmojiPickerDelegate {
    func didDismiss(on identifier: Any?, action: UIAction?, emoji: String?, moreButton: Bool) {
        
        guard let identifier = (identifier as? String), let index = Int(identifier) else { return }
        let data = self.messageEntity[index]
        
        if let emoji = emoji {
            
            self.reactionOnMessage(with: data, reaction: emoji)
            
        } else if let action = action {
            switch action.identifier.rawValue {
            case "Copy" : self.handleCopyAction(with: data)
            case "Delete" : self.handleDeleteAction(with: data)
            case "Pin": self.handlePinAction(with: data)
            case "Edit": self.handleEditAction(with: data)
            case "Reply": self.handleReplyAction(with: data)
            default: break
            }
        } else if moreButton {
            self.view.endEditing(true)
            let emojiVC = MCEmojiPickerViewController()
            emojiVC.delegate = self
            emojiVC.arrowDirection = .down
            emojiVC.sourceView = self.msgTextView
            emojiVC.feedBackGeneratorStyle = nil
            self.present(emojiVC, animated: true)
        }
    }
            
    func didGetEmoji(emoji: String) {
        if let emojiArray = Store.defaultEmoji, emojiArray.count != 0 {
            if Store.defaultEmoji?.contains(emoji) == true {
                return
            }
            Store.defaultEmoji?.insert(emoji, at: 0)
        } else {
            Store.defaultEmoji = [emoji,"❤️","😂","😲","😢","😡"]
        }
        print("SelectedEmoji----",emoji)
        print("Updated Store----",Store.defaultEmoji ?? [])
    }
    
}
extension GroupChatVC {
    
    func startGroupCall(callType: String) {
        guard let groupInfo = self.viewModel.groupDetailBody, let groupMembers = groupInfo.groupmembers, !groupMembers.isEmpty, let groupId = self.groupId else { return }
        
        let participants = groupMembers.map({String($0.userID ?? 0)})
        
        self.groupCallVM.startGroupCall(groupId: "\(groupId)", fromUserId: "\(Store.userDetails?.id ?? 0)", participants: participants, callType: callType)
    }
    
    
    func runWhenAppIsActiveGroupChatVC(_ block: @escaping () -> Void) {
        
        if let observer = appActiveObserver {
            NotificationCenter.default.removeObserver(observer)
            appActiveObserver = nil
        }
        
        if UIApplication.shared.applicationState == .active {
            print("chatVC observer trigger with active")
            block()
            return
        }
        
        appActiveObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            guard let self = self else { return }
            if let observer = self.appActiveObserver {
                NotificationCenter.default.removeObserver(observer)
                self.appActiveObserver = nil
            }
            print("chatVC observer trigger")
            block()
        }
    }
    
}
