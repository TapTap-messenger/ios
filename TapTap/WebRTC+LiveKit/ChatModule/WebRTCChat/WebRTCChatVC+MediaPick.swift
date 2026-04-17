//
//  WebRTCChatVC+MediaPick.swift
//  TapTap
//
//  Created by cqlm2 on 26/09/25.
//

import AudioToolbox
import AVFAudio
import AVFoundation
import AVKit
import IQAudioRecorderController
import MobileCoreServices
import SafariServices
import UniformTypeIdentifiers
import UIKit

extension WebRTCChatVC: SFSafariViewControllerDelegate {
    
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        controller.dismiss(animated: true)
    }
    
}


//MARK: Pick Document For chat
extension WebRTCChatVC: UIDocumentPickerDelegate {
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        
        guard let fileURL = urls.first else {
            print("No file selected")
            return
        }

        // Access security-scoped resource (for iCloud or Files app)
        let didStartAccessing = fileURL.startAccessingSecurityScopedResource()
        defer {
            if didStartAccessing { fileURL.stopAccessingSecurityScopedResource() }
        }
        
        let fileName = fileURL.lastPathComponent
        let fileManager = FileManager.default
        let maxSizeInBytes = 10 * 1024 * 1024 // 10 MB limit

        do {
            // ✅ Check file size
            let fileAttributes = try fileManager.attributesOfItem(atPath: fileURL.path)
            if let fileSize = fileAttributes[.size] as? NSNumber,
               fileSize.intValue > maxSizeInBytes {
                CommonUtilities.shared.showAlert(
                    message: NSLocalizedString("File too large. Please select a document under 10 MB.", comment: "")
                )
                return
            }

            guard let user = self.userEntity,
                  let senderId = Store.userDetails?.id else { return }

            // ✅ Create persistent folder (Documents/PDFs)
            let docsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
            let pdfsFolder = docsURL.appendingPathComponent("PDFs", isDirectory: true)
            if !fileManager.fileExists(atPath: pdfsFolder.path) {
                try fileManager.createDirectory(at: pdfsFolder, withIntermediateDirectories: true)
            }

            // ✅ Read and persist the document
            let pdfData = try Data(contentsOf: fileURL, options: .mappedIfSafe)
            let uniqueFileName = UUID().uuidString + ".pdf"
            let persistentURL = pdfsFolder.appendingPathComponent(uniqueFileName)
            try pdfData.write(to: persistentURL, options: .atomic)

            let msgID = UUID().uuidString
            let timeStamp = Int64(Date().timeIntervalSince1970)
            
            var replyToID = ""
            
            if let replyObj = msgEditObj, let msgId = replyObj.id {
                if self.isMsgReply == true {
                    replyToID = msgId
                    self.msgEditObj = nil
                    self.isMsgReply = false
                    self.replyVw.isHidden = true
                    self.msgTextView.text = ""
                }
            }
            
            
            // Save only filename in Core Data
            CoreDataHelper.shared.backgroundSaveMessage(
                msgId: msgID,
                toUserID: user.id ?? "",
                senderId: String(senderId),
                receiverId: user.id ?? "",
                userName: self.userName, userImage: self.userImage,
                roomID: roomId,
                text: fileName, // display original filename in chat
                isSentByMe: true,
                msgType: ChatMessageType.pdf.rawValue,
                timestamp: timeStamp, replyToId: replyToID,
                chatDocument: uniqueFileName, // only filename, not full path
                chatMediaType: ChatMediaMsgType.pdf.rawValue
            ) { [weak self] newMessage in
                guard let self = self, let newMessage = newMessage else { return }
                DispatchQueue.main.async {
                    self.messageEntity.append(newMessage)
                }
            }

            // ✅ Send via WebRTC
            
            
            self.sendMailBoxMedia(msgID: msgID, roomId: self.roomId, senderId: String(senderId), receiverId: String(otherUserID), messageType: ChatMessageType.pdf.rawValue, fileData: pdfData, extensionStr: ".pdf", timestamp: timeStamp, replyToId: replyToID, sendPush: true)
            
//            if WebRtcChatManager.shared.canDeliverDirectly() {
//                WebRtcChatManager.shared.sendFile(
//                    msgID: msgID,
//                    roomId: self.roomId,
//                    senderId: String(senderId),
//                    receiverId: String(otherUserID),
//                    messageType: ChatMessageType.pdf.rawValue,
//                    fileData: pdfData,
//                    extensionStr: ".pdf",
//                    timestamp: timeStamp, replyToId: replyToID
//                )
//            } else {
//                self.walletViewModel.sendPushToReceiver(userId: self.otherUserID, message: "\(Store.userDetails?.username ?? "") sent you a new message", type: "2", showLoader: false)
//             
//                self.sendMailBoxMedia(msgID: msgID, roomId: self.roomId, senderId: String(senderId), receiverId: String(otherUserID), messageType: ChatMessageType.pdf.rawValue, fileData: pdfData, extensionStr: ".pdf", timestamp: timeStamp, replyToId: replyToID)
//                
//            }

        } catch {
            DispatchQueue.main.async {
                CommonUtilities.shared.showAlert(message: "Could not read the selected file.")
            }
        }
    }

    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        controller.dismiss(animated: true, completion: nil)
    }
}





//MARK: Send Audio In Chat
extension WebRTCChatVC: IQAudioRecorderViewControllerDelegate {

    func audioRecorderController(_ controller: IQAudioRecorderViewController, didFinishWithAudioAtPath filePath: String) {
        controller.dismiss(animated: true)
        let audioURL = URL(fileURLWithPath: filePath)
        guard let user = self.userEntity, let senderId = Store.userDetails?.id else { return }
        self.sendAudio(from: audioURL, to: user, senderId: senderId)
    }

    func audioRecorderControllerDidCancel(_ controller: IQAudioRecorderViewController) {
        controller.dismiss(animated: true, completion: nil)
    }

    // MARK: - Send Audio
    private func sendAudio(from url: URL, to user: UserEntity, senderId: Int) {
        let fileManager = FileManager.default
        let maxSizeInBytes = 5 * 1024 * 1024 // 5 MB

        do {
            // Check file size
            let fileAttributes = try fileManager.attributesOfItem(atPath: url.path)
            if let fileSize = fileAttributes[.size] as? NSNumber, fileSize.intValue > maxSizeInBytes {
                CommonUtilities.shared.showAlert(message: "File too large. Please select an audio under 5 MB.")
                return
            }

            // Read data
            let audioData = try Data(contentsOf: url, options: .mappedIfSafe)

            // Create Documents/Audios folder
            let docsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
            let audiosFolder = docsURL.appendingPathComponent("Audios", isDirectory: true)
            if !fileManager.fileExists(atPath: audiosFolder.path) {
                try fileManager.createDirectory(at: audiosFolder, withIntermediateDirectories: true)
            }

            // Generate unique filename
            let fileName = UUID().uuidString + ".m4a"
            let destinationURL = audiosFolder.appendingPathComponent(fileName)

            // Write to destination
            try audioData.write(to: destinationURL, options: .atomic)

            // Generate metadata
            let msgID = UUID().uuidString
            let timeStamp = Int64(Date().timeIntervalSince1970)

            
            var replyToID = ""
            
            if let replyObj = msgEditObj, let msgId = replyObj.id {
                if self.isMsgReply == true {
                    replyToID = msgId
                    self.msgEditObj = nil
                    self.isMsgReply = false
                    self.replyVw.isHidden = true
                    self.msgTextView.text = ""
                }
            }
            
            // ✅ Save only filename (not full path)
            CoreDataHelper.shared.backgroundSaveMessage(
                msgId: msgID,
                toUserID: user.id ?? "",
                senderId: String(senderId),
                receiverId: user.id ?? "",
                userName: self.userName, userImage: self.userImage,
                roomID: roomId,
                text: "\u{266A} Audio",
                isSentByMe: true,
                msgType: ChatMessageType.audio.rawValue,
                timestamp: timeStamp, replyToId: replyToID,
                chatAudio: fileName, // ✅ Only filename stored
                chatMediaType: ChatMediaMsgType.audio.rawValue
            ) { [weak self] newMessage in
                guard let self = self, let newMessage = newMessage else { return }
                DispatchQueue.main.async {
                    self.messageEntity.append(newMessage)
                }
            }

            // Send via WebRTC
            
            self.sendMailBoxMedia(msgID: msgID, roomId: self.roomId, senderId: String(senderId), receiverId: String(otherUserID), messageType: ChatMessageType.audio.rawValue, fileData: audioData, extensionStr: ".m4a", timestamp: timeStamp, replyToId: replyToID, sendPush: true)
            
//            if WebRtcChatManager.shared.canDeliverDirectly() {
//                WebRtcChatManager.shared.sendFile(
//                    msgID: msgID,
//                    roomId: self.roomId,
//                    senderId: String(senderId),
//                    receiverId: String(otherUserID),
//                    messageType: ChatMessageType.audio.rawValue,
//                    fileData: audioData,
//                    extensionStr: ".m4a",
//                    timestamp: timeStamp, replyToId: replyToID
//                )
//            } else {
//                self.walletViewModel.sendPushToReceiver(userId: self.otherUserID, message: "\(Store.userDetails?.username ?? "") sent you a new message", type: "2", showLoader: false)
//                self.sendMailBoxMedia(msgID: msgID, roomId: self.roomId, senderId: String(senderId), receiverId: String(otherUserID), messageType: ChatMessageType.audio.rawValue, fileData: audioData, extensionStr: ".m4a", timestamp: timeStamp, replyToId: replyToID)
//            }

        } catch {
            print("Error sending audio:", error.localizedDescription)
        }
    }
}



extension WebRTCChatVC {
    
    func openMediaPicker() {
        imagePickerClass(true, false, true).showPicker(self, videoDuration: 60) { [weak self] image, type, url, mediaType, duration in
            guard let self = self,
                  let user = self.userEntity,
                  let senderId = Store.userDetails?.id else { return }

            switch type {
            case "image":
                self.sendImage(image, to: user, senderId: senderId)
            case "video":
                self.sendVideo(from: url, to: user, senderId: senderId)
                
            default:
                print("Unsupported media type: \(type)")
            }
        }
    }

    
    // MARK: - Helper: Send Image
    private func sendImage(_ image: UIImage, to user: UserEntity, senderId: Int) {
        let fileData = image.toData()
        let maxSizeInBytes = 10 * 1024 * 1024 //max size = 10 MB
        
        if fileData.count > maxSizeInBytes {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("File too large please select an image under 10 MB.", comment: ""))
            return
        }
        
        let msgID = UUID().uuidString
        let timeStamp = Int64(Date().timeIntervalSince1970)
        
        
        var replyToID = ""
        
        if let replyObj = msgEditObj, let msgId = replyObj.id {
            if self.isMsgReply == true {
                replyToID = msgId
                self.msgEditObj = nil
                self.isMsgReply = false
                self.replyVw.isHidden = true
                self.msgTextView.text = ""
            }
        }
        
        // Save in Core Data
        CoreDataHelper.shared.backgroundSaveMessage(
            msgId: msgID, toUserID: user.id ?? "",
            senderId: String(senderId),
            receiverId: user.id ?? "",
            userName: self.userName, userImage: self.userImage,
            roomID: roomId,
            text: "\u{2B12} Photo",
            isSentByMe: true,
            msgType: ChatMessageType.image.rawValue,
            timestamp: Int64(Date().timeIntervalSince1970), replyToId: replyToID,
            chatImage: fileData,
            chatMediaType: (ChatMediaMsgType.image.rawValue)
        ) { [weak self] newMessage in
            guard let self = self, let newMessage = newMessage else { return }
            DispatchQueue.main.async {
                self.messageEntity.append(newMessage)
            }
        }

        
        self.sendMailBoxMedia(msgID: msgID, roomId: self.roomId, senderId: String(senderId), receiverId: String(otherUserID), messageType: ChatMessageType.image.rawValue, fileData: fileData, extensionStr: ".png", timestamp: timeStamp, replyToId: replyToID, sendPush: true)
        
        // Send via WebRTC
        
//        if WebRtcChatManager.shared.canDeliverDirectly() {
//            WebRtcChatManager.shared.sendFile(msgID: msgID,
//                roomId: self.roomId, senderId: String(senderId),
//                receiverId: String(otherUserID),
//                messageType: ChatMessageType.image.rawValue,
//                fileData: fileData,extensionStr: ".png",timestamp: timeStamp, replyToId: replyToID
//            )
//        } else {
//            self.walletViewModel.sendPushToReceiver(userId: self.otherUserID, message: "\(Store.userDetails?.username ?? "") sent you a new message", type: "2", showLoader: false)
//            self.sendMailBoxMedia(msgID: msgID, roomId: self.roomId, senderId: String(senderId), receiverId: String(otherUserID), messageType: ChatMessageType.image.rawValue, fileData: fileData, extensionStr: ".png", timestamp: timeStamp, replyToId: replyToID)
//        }

    }

    
    // MARK: - Helper: Send Video
    func sendVideo(from url: URL, to user: UserEntity, senderId: Int) {
        let maxSizeInBytes = 50 * 1024 * 1024 // 50 MB
        let fileManager = FileManager.default

        do {
            // Check file size
            let fileSize = try fileManager.attributesOfItem(atPath: url.path)[.size] as? NSNumber ?? 0
            if fileSize.intValue > maxSizeInBytes {
                CommonUtilities.shared.showAlert(message: NSLocalizedString("Video too large. Please select a video under 50 MB.", comment: ""))
                return
            }

            // Read video data
            let videoData = try Data(contentsOf: url, options: .mappedIfSafe)
            
            // Save to Documents/Videos
            guard let fileName = VideoHelper.saveVideo(data: videoData) else { return }
            
            let msgID = UUID().uuidString
            let timestamp = Int64(Date().timeIntervalSince1970)
            
            var replyToID = ""
            
            if let replyObj = msgEditObj, let msgId = replyObj.id {
                if self.isMsgReply == true {
                    replyToID = msgId
                    self.msgEditObj = nil
                    self.isMsgReply = false
                    self.replyVw.isHidden = true
                    self.msgTextView.text = ""
                }
            }
            
            // Save message in Core Data (store filename)
            CoreDataHelper.shared.backgroundSaveMessage(
                msgId: msgID,
                toUserID: user.id ?? "",
                senderId: String(senderId),
                receiverId: user.id ?? "",
                userName: self.userName, userImage: self.userImage,
                roomID: self.roomId,
                text: "\u{25B6} Video",
                isSentByMe: true,
                msgType: ChatMessageType.video.rawValue,
                timestamp: timestamp, replyToId: replyToID,
                chatVideo: fileName,  // store only filename
                chatMediaType: ChatMediaMsgType.video.rawValue
            ) { [weak self] newMessage in
                guard let self = self, let newMessage = newMessage else { return }
                DispatchQueue.main.async {
                    self.messageEntity.append(newMessage)
                }
            }
            
            // Send via WebRTC
            self.sendMailBoxMedia(msgID: msgID, roomId: self.roomId, senderId: String(senderId), receiverId: String(otherUserID), messageType: ChatMessageType.video.rawValue, fileData: videoData, extensionStr: ".mp4", timestamp: timestamp, replyToId: replyToID, sendPush: true)
            
            
//            if WebRtcChatManager.shared.canDeliverDirectly() {
//                WebRtcChatManager.shared.sendFile(
//                    msgID: msgID,
//                    roomId: roomId,
//                    senderId: String(senderId),
//                    receiverId: String(otherUserID),
//                    messageType: ChatMessageType.video.rawValue,
//                    fileData: videoData,
//                    extensionStr: ".mp4",
//                    timestamp: timestamp, replyToId: replyToID
//                )
//            } else {
//                self.walletViewModel.sendPushToReceiver(userId: self.otherUserID, message: "\(Store.userDetails?.username ?? "") sent you a new message", type: "2", showLoader: false)
//                self.sendMailBoxMedia(msgID: msgID, roomId: self.roomId, senderId: String(senderId), receiverId: String(otherUserID), messageType: ChatMessageType.video.rawValue, fileData: videoData, extensionStr: ".mp4", timestamp: timestamp, replyToId: replyToID)
//            }

        } catch {
            print("Error sending video:", error.localizedDescription)
        }
    }


    
    
    
    func openDocumentPicker() {
        
        let documentPicker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.pdf],asCopy: true)
        documentPicker.delegate = self
        documentPicker.modalPresentationStyle = .formSheet
        self.present(documentPicker, animated: true, completion: nil)
        
    }
    
    
    func openAudioRecorder() {
        let recorderVC = IQAudioRecorderViewController()
        recorderVC.delegate = self
        recorderVC.maximumRecordDuration = 60
        recorderVC.allowCropping = false
        recorderVC.title = NSLocalizedString("Record", comment: "")
        
        self.presentBlurredAudioRecorderViewControllerAnimated(recorderVC)
    }
    
    
    func openMicroPhoneAlert() {
        let alertController = UIAlertController(title: appName, message: NSLocalizedString("Please enable microphone permission",comment: ""), preferredStyle: UIAlertController.Style.alert)
        
        let okAction = UIAlertAction(title: "Go to Settings", style: .default, handler: { (cAlertAction) in
            alertController.dismiss(animated: true) {
                UIApplication.shared.open(URL(string:UIApplication.openSettingsURLString)!)
            }
        })
        let cancel = UIAlertAction(title: "Cancel", style: .destructive, handler: { (cAlertAction) in
            alertController.dismiss(animated: true)
        })
        alertController.addAction(cancel)
        alertController.addAction(okAction)
        self.present(alertController, animated: true, completion: nil)
    }
    
}

extension WebRTCChatVC {
    
     func sendIGSCFromChat(userID: Int) {
        if userID == Store.userDetails?.id {
            return
        }
        
        self.walletViewModel.getWalletAddressOther(userID: String(userID), showLoader: true) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let response):
                DispatchQueue.main.async {
                    let obj = HomeListModelBody(userID: userID, username: self.userName, userImage: (self.userImage))
                    let stry = UIStoryboard(name: "Payments", bundle: nil)
                    guard let vc = stry.instantiateViewController(withIdentifier: "SendCoinToPostVC") as? SendCoinToPostVC else { return }
                    vc.hidesBottomBarWhenPushed = true
                    vc.userDataObj = obj
                    vc.otherUserWalletAddress = response.igscoinWallet
                    self.navigationController?.pushViewController(vc, animated: true)
                }
                
            case .failure(let error):
                DispatchQueue.main.async {
                    CommonUtilities.shared.showAlert(message: NSLocalizedString("No wallet found", comment: ""))
                    print(error.localizedDescription)
                }
            }
        }
    }
    
}


// MARK: - Video Helper
struct VideoHelper {

    static let videosFolderName = "Videos"
    
    // Get Videos folder URL
    static func videosFolderURL() -> URL {
        let docsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let videosFolder = docsURL.appendingPathComponent(videosFolderName, isDirectory: true)
        if !FileManager.default.fileExists(atPath: videosFolder.path) {
            try? FileManager.default.createDirectory(at: videosFolder, withIntermediateDirectories: true)
        }
        return videosFolder
    }
    
    // Save video Data to Documents/Videos and return filename
    @discardableResult
    static func saveVideo(data: Data) -> String? {
        let fileName = UUID().uuidString + ".mp4"
        let fileURL = videosFolderURL().appendingPathComponent(fileName)
        do {
            try data.write(to: fileURL, options: .atomic)
            return fileName
        } catch {
            print("Failed to save video: \(error.localizedDescription)")
            return nil
        }
    }
    
    // Get full URL for stored video filename
    static func url(for fileName: String) -> URL? {
        let fileURL = videosFolderURL().appendingPathComponent(fileName)
        return FileManager.default.fileExists(atPath: fileURL.path) ? fileURL : nil
    }
}

struct AudioHelper {
    
    
    static func url(for fileName: String) -> URL? {
        let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let audiosFolder = documentsURL.appendingPathComponent("Audios", isDirectory: true)
        let fileURL = audiosFolder.appendingPathComponent(fileName)
        return FileManager.default.fileExists(atPath: fileURL.path) ? fileURL : nil
    }
    
    static func fileExists(_ fileName: String) -> Bool {
        return url(for: fileName) != nil
    }
     
    static func deleteAudio(fileName: String) {
        guard let fileURL = url(for: fileName) else { return }
        try? FileManager.default.removeItem(at: fileURL)
    }
}

struct DocumentHelper {
    static func url(for fileName: String) -> URL? {
        let docsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let pdfsFolder = docsURL.appendingPathComponent("PDFs", isDirectory: true)
        let fileURL = pdfsFolder.appendingPathComponent(fileName)
        return FileManager.default.fileExists(atPath: fileURL.path) ? fileURL : nil
    }
}

class AudioViewController {
    var delegate: IQAudioRecorderViewControllerDelegate
    
    init(delegate: IQAudioRecorderViewControllerDelegate) {
        self.delegate = delegate
    }
    
    func presentAudioRecorder(target: UIViewController) {
        
        let controller = IQAudioRecorderViewController()
        
        controller.delegate = delegate
        controller.title = "Record"
        controller.maximumRecordDuration = 60.0
        controller.allowCropping = false
        
        target.presentAudioRecorderViewControllerAnimated(controller)
        
    }
}
