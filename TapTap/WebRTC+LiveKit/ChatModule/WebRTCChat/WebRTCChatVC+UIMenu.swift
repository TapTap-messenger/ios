//
//  WebRTCChatVC+UIMenu.swift
//  TapTap
//
//  Created by cqlm2 on 26/09/25.
//

import Foundation
import UIKit
import MCEmojiPicker
import EmojisReactionKit
import Kingfisher
import AVFoundation

extension WebRTCChatVC {
    
     func showOptionsButtons() {
        
        var menuItems: [UIAction] {
            return [
                UIAction(title: NSLocalizedString("Clear chat", comment: ""), image: UIImage(systemName: "trash"), handler: { [weak self] (_) in
                    guard let self = self else { return }
                    self.handleClearChat()
                }),
                UIAction(title: NSLocalizedString("Advance search", comment: ""), image: UIImage(systemName: "magnifyingglass"),  handler: { [weak self] (_) in
                    guard let self = self else { return }
                    let storyBoard = UIStoryboard(name: "Main", bundle: nil)
                    guard let vc = storyBoard.instantiateViewController(withIdentifier: "AdvanceSearchVC") as? AdvanceSearchVC else { return }
                    vc.roomID = self.roomId
                    self.navigationController?.pushViewController(vc, animated: true)
                    
                }),
                
                UIAction(title: NSLocalizedString("Report User", comment: ""), image: UIImage(systemName: "exclamationmark.bubble.fill"),  handler: { (_) in
                    self.reportUserAlert()
                })
                
            ]
        }
        let menu = UIMenu(title: "", image: nil, identifier: nil, options: [], children: menuItems)
        btnOptions.menu = menu
        btnOptions.showsMenuAsPrimaryAction = true
    }
    
    
     func showCallOptionButtons() {
        
        let voiceCall =  UIAction(title: NSLocalizedString("Voice Call", comment: ""), image: UIImage(named: "call-02 1"), handler: {  [weak self] (_) in
            guard let self = self else { return }
            
            self.checkCameraAndMicPermissions { granted in
                guard granted else {
                    self.showPermissionAlert()
                    return
                }
                
                self.shouldStartCall = true
                
                self.runWhenAppIsActiveChatVC {
                    guard self.shouldStartCall else { return }
                    self.startCall(callType: .audio)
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
                
                self.runWhenAppIsActiveChatVC {
                    guard self.shouldStartCall else { return }
                    self.startCall(callType: .video)
                    self.shouldStartCall = false
                }
            }
        })
        
        let menu = UIMenu(title: "", image: nil, identifier: nil, options: [], children: [voiceCall,videoCall])
        btnCallingOption.menu = menu
        btnCallingOption.showsMenuAsPrimaryAction = true
    }

    
    private func handleClearChat() {
        CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString(RegexMessage.clearChat.rawValue, comment: "")) { yss in
            CoreDataHelper.shared.clearChat(forRoomId: self.roomId) { [weak self] success in
                guard let self = self else { return }
                if success {
                    self.messageEntity.removeAll()
                }
            }
        } CancelMove: { noo in
           
        }

    }
    
    
    
    private func blockUserAlert() {
        self.view.endEditing(true)
        let messageString = self.isBlockByMe == 0 ? NSLocalizedString("Are you sure you want to block this user?", comment: "") : NSLocalizedString("Are you sure you want to unblock this user?", comment: "")
        CommonUtilities.shared.showAlertCustomeBtn(message: messageString) { yesTapped in
            if Reachability.isConnectedToNetwork() {
                
            } else {
                CommonUtilities.shared.showAlert(message: NSLocalizedString(noInternetConnection, comment: ""))
            }
        } CancelMove: { noTapped in
        }
        
    }
    
    
    //MARK: Report user Popup alert
    private func reportUserAlert() {
        self.view.endEditing(true)
        let alertController = UIAlertController(title: appName, message: "\(NSLocalizedString("Report", comment: "")) \(self.userName) ?", preferredStyle: .alert)
        
        let reportAction = UIAlertAction(title: NSLocalizedString("Report", comment: ""), style: .default, handler: { alert -> Void in
            let firstTextField = alertController.textFields![0] as UITextField
            self.viewModel.reportUser(user2Id: Int(self.otherUserID) ?? 0, comment: firstTextField.text?.trimmingCharacters(in: .whitespaces) ?? "") {
                CommonUtilities.shared.showAlert(message: NSLocalizedString("Your report has been received and will be reviewed by our team.", comment: ""))
            }
            
        })
        
        alertController.addTextField { (textField : UITextField!) -> Void in
            textField.placeholder = NSLocalizedString("Enter reason", comment: "")
            textField.keyboardType = .asciiCapable
            NotificationCenter.default.addObserver(forName: UITextField.textDidChangeNotification, object: textField, queue: OperationQueue.main, using: { _ in
                let textCount = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines).count ?? 0
                reportAction.isEnabled = textCount > 0
            })
        }
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
        reportAction.isEnabled = false
        alertController.addAction(reportAction)
        alertController.addAction(cancelAction)
        self.present(alertController, animated: true, completion: nil)
    }
    
    
}

extension WebRTCChatVC {
    
    func createContextMenu(with data: OneToOneChat, at index: Int) -> UIMenu {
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
        
        //Delete action
        let deleteAction = UIAction(title: NSLocalizedString("Delete", comment: ""), image: UIImage(systemName: "xmark.bin"),identifier: .init("Delete"),attributes: [.destructive]) {  _ in
        }
        
        if !(6...10).contains(data.messageType) {
            menuChildren.append(replyAction)
        }
        
        if data.messageType == 1 {
            menuChildren.append(copyAction)
        }
        
        if data.messageType == 1 && (data.senderId == String(Store.userDetails?.id ?? 0)) {
            menuChildren.append(editAction)
        }
        
        if (data.messageType != 10) {
            menuChildren.append(deleteAction)
        }
        
        return UIMenu(options: [.displayInline],children: menuChildren)
    }
    
    private func handleReplyAction(with data: OneToOneChat) {
        self.isMsgEdit = false
        self.isMsgReply = true
        self.msgEditObj = data
        self.replyVw.isHidden = false
        switch data.messageType {
        case 1 : 
            self.replyMsglbl.text = data.message ?? ""
            self.replyImageVw.isHidden = true
        case 2:
            self.replyImageVw.isHidden = false
            self.replyImageVw.image =  UIImage(data: data.chatImage ?? Data())
            self.replyMsglbl.text = "\u{2B12} Photo"
        case 3:
            self.replyImageVw.isHidden = false
            self.replyMsglbl.text = "\u{25B6} Video"
            if let chatVideo = data.chatVideo, let videoURL = VideoHelper.url(for: chatVideo) {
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
    
    private func handleEditAction(with data: OneToOneChat) {
        self.isMsgEdit = true
        self.isMsgReply = false
        self.msgEditObj = data
        self.replyVw.isHidden = false
        self.replyMsglbl.text = data.message ?? ""
        self.msgTextView.text = data.message ?? ""
        self.msgTextView.becomeFirstResponder()
    }
    
    private func handleCopyAction(with data: OneToOneChat) {
        if let textToCopy = data.message {
            UIPasteboard.general.string = textToCopy
            CommonUtilities.shared.showToast(message: NSLocalizedString("Copied to clipboard", comment: ""),color: AppColors.yellowNew.value,textColor: .black)
        }
    }
    
    private func handleDeleteAction(with data: OneToOneChat) {
        guard let vc = self.storyboard?.instantiateViewController(withIdentifier: "DeleteMsgAlertPopupVC") as? DeleteMsgAlertPopupVC else { return }
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.senderID = Int(data.senderId ?? "0")
        vc.callBack = { [weak self] deleteType in
            guard let self = self else { return }
            if deleteType == 1 { // for me
                self.msgDeleteForMe(with: data)
            } else if deleteType == 2 { // for everyOne
                self.msgDeleteForBoth(with: data)
            }
        }
        self.present(vc, animated: true)
    }
    
    
    
}
    

extension WebRTCChatVC : ReactionPreviewDelegate, MCEmojiPickerDelegate {
    func didDismiss(on identifier: Any?, action: UIAction?, emoji: String?, moreButton: Bool) {
        guard let index = Int(identifier as? String ?? "0") else { return }
        let data = self.messageEntity[index]
        if let emoji = emoji {
            
            self.reactionOnMessage(with: data, reaction: emoji)
            
        } else if let action = action {
            switch action.identifier.rawValue {
            case "Copy" : self.handleCopyAction(with: data)
            case "Delete" : self.handleDeleteAction(with: data)
            case "Edit": self.handleEditAction(with: data)
            case "Reply": self.handleReplyAction(with: data)
            default:
                break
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
    }
    
}


extension WebRTCChatVC {
    
    
    func startCall(callType: LiveKitCallMode) {
        
        guard SocketIOManager.sharedInstance.isConnected(), AppCallManager.shared.isCallActive == false else {
            if !SocketIOManager.sharedInstance.isConnected() {
                SocketIOManager.sharedInstance.connectMySocket()
            }
            return
        }
        
        
        if LiveKitPIPManager.shared.isActive {
            LiveKitPIPManager.shared.stop()
        } else {
            
            self.callVM.startOneToOneCall(toUserId: self.otherUserID, callType: callType)
            
            
           // let callID = WebRtcCallManager.shared.createOutgoingSession(peerId: self.otherUserID, type: callType)
            
            //SocketIOManager.sharedInstance.callToUserWebRtcEmtr(callId: callID, to: self.otherUserID, type: type)
            //CallInvitationService.shared().showCallView(callId: callID, peerUserId: self.otherUserID, callerName: self.userName, callerImage: self.userImage, callType: callType, isIncoming: false)
        }
        
    }
    
    
    func runWhenAppIsActiveChatVC(_ block: @escaping () -> Void) {
        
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
extension UIViewController {
    
   

    
    func showPermissionAlert() {
        let alert = UIAlertController(
            title: NSLocalizedString("Permissions Required", comment: ""),
            message: NSLocalizedString("Please enable Camera and Microphone access to make calls.", comment: ""),
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel))
        alert.addAction(UIAlertAction(title: NSLocalizedString("Settings", comment: ""), style: .default) { _ in
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
        })
        
        present(alert, animated: true)
    }
    
    
    
    func checkCameraAndMicPermissions(completion: @escaping (Bool) -> Void) {
        
        func checkMicrophone() {
            let audioStatus = AVAudioSession.sharedInstance().recordPermission
            
            switch audioStatus {
            case .granted:
                completion(true)
                
            case .undetermined:
                AVAudioSession.sharedInstance().requestRecordPermission { granted in
                    DispatchQueue.main.async {
                        completion(granted)
                    }
                }
                
            case .denied:
                completion(false)
                
            @unknown default:
                completion(false)
            }
        }
        
        let cameraStatus = AVCaptureDevice.authorizationStatus(for: .video)
        
        switch cameraStatus {
        case .authorized:
            checkMicrophone()
            
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted {
                        checkMicrophone()
                    } else {
                        completion(false)
                    }
                }
            }
            
        case .denied, .restricted:
            completion(false)
            
        @unknown default:
            completion(false)
        }
    }
    
}
