//
//  ShareMediaVC.swift
//  TapTap
//
//  Created by cqlm2 on 04/02/25.
//


import UIKit
import Combine

class ShareMediaVC: UIViewController {
    
    @IBOutlet weak var collVw: UICollectionView!
    var shareMedia : ShareMediaType?
    private var userEntity = [UserEntity]()
    private var mailBoxVM = EncrpMailBoxViewModel()
    private var walletViewModel = WalletViewModel()
    
    enum ShareMediaType {
       case story(StoryModelLocal)
       case post(HomeListModelBody)
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if Reachability.isConnectedToNetwork() {
            getChatUserList()
        } else {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(noInternetConnection, comment: ""))
        }
    }
    
    @IBAction func shareOther(_ sender: UIButton) {
        
        guard let shareMedia else { return }
        
        let url: URL
        
        switch shareMedia {
        case .story(let story):
            url = URL(string: shareStoryUrl + "\(story.id ?? 0)")!
            
        case .post(let post):
            url = URL(string: sharePostUrl + "\(post.id ?? 0)")!
        }
        
        print("Share item is---",url)
        let ac = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        present(ac, animated: true)
    }
}
extension ShareMediaVC {
    
    private func getChatUserList() {
        self.userEntity = CoreDataHelper.shared.fetchUsers(for: String(Store.userDetails?.id ?? 0))
        if (self.userEntity.count) == 0 {
            collVw.setNoDataMessage(NSLocalizedString("No user found", comment: ""), txtColor: .white)
        } else {
            collVw.backgroundView = nil
        }
        self.collVw.reloadData()
    }
    
    
}

extension ShareMediaVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.userEntity.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collVw.dequeueReusableCell(withReuseIdentifier: "ShareMediaCVC", for: indexPath) as? ShareMediaCVC else { return UICollectionViewCell() }
        cell.listData = self.userEntity[indexPath.row]
        return cell
    }
    
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        guard let media = shareMedia else { return }
        let user = self.userEntity[indexPath.row]
        guard let myUserId = Store.userDetails?.id, let user2Id = user.id else { return }
        let roomId = self.getRoomId(userA: String(myUserId), userB: user2Id)
        
        switch media {
            
        case .story(let story):
            guard let postMedia = story.media, let mediatype = story.type else { return }
            
            let msgType = mediatype == 1 ? ChatMessageType.storyImage.rawValue : ChatMessageType.storyVideo.rawValue
            let mediaType = mediatype == 1 ? ChatMediaMsgType.storyImage.rawValue : ChatMediaMsgType.storyVideo.rawValue
            
            self.saveAndSendMsg(user: user, senderId: String(myUserId), roomID: roomId, msgType: msgType, mediaUrl: postMedia, mediaType: mediaType)
            
            self.dismiss(animated: true)
            
            CommonUtilities.shared.showToast(message: NSLocalizedString("Sent", comment: ""),color: AppColors.yellowNew.value, textColor: .black)
            
        case .post(let post):
            guard let postMedia = post.media, let mediatype = post.mediatype else { return }
            
            let msgType = mediatype == 1 ? ChatMessageType.postImage.rawValue : ChatMessageType.postVideo.rawValue
            let mediaType = mediatype == 1 ? ChatMediaMsgType.postImage.rawValue : ChatMediaMsgType.postVideo.rawValue
            
            self.saveAndSendMsg(user: user, senderId: String(myUserId), roomID: roomId, msgType: msgType, mediaUrl: postMedia, mediaType: mediaType)
            
            self.dismiss(animated: true)
            
            CommonUtilities.shared.showToast(message: NSLocalizedString("Sent", comment: ""),color: AppColors.yellowNew.value, textColor: .black)
        }

   }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (collectionView.frame.size.width / 3) - 10, height: 110)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
}

extension ShareMediaVC {
    
    
    private func getRoomId(userA: String, userB: String) -> String {
        let sorted = [userA, userB].sorted()
        return "chat_\(sorted[0])_\(sorted[1])"
    }
    
    private func saveAndSendMsg(user: UserEntity, senderId: String, roomID: String, msgType: Int, mediaUrl: String, mediaType: Int16) {
        let msgID = UUID().uuidString
        let timestamp = Int64(Date().timeIntervalSince1970)
        
        
        CoreDataHelper.shared.backgroundSaveMessage(msgId: msgID, toUserID: user.id ?? "", senderId: senderId, receiverId: user.id ?? "", userName: user.name ?? "", userImage: user.profileImage ?? "", roomID: roomID, text: "", isSentByMe: true, msgType: msgType, timestamp: timestamp, replyToId: "", mediaPostUrl: mediaUrl, chatMediaType: mediaType) { _ in }
        
        
        self.sendMailBoxMedia(msgID: msgID, roomId: roomID, senderId: senderId, receiverId: user.id ?? "", messageType: msgType, message: "", mediaUrl: mediaUrl, extensionStr: msgType == 1 ? ".png" : ".mp4" , timestamp: timestamp, replyToId: "")
        
        
    }
    
    func sendMailBoxMedia(msgID: String, roomId: String, senderId: String, receiverId: String, messageType: Int, message: String, mediaUrl: String,extensionStr: String, isForward: Int = 0, timestamp:Int64, replyToId: String) {
        
        do {
            
            let innerJson : [String: Any] = ["id": msgID, "roomId": roomId, "senderId": senderId, "receiverId": receiverId, "messageType": messageType, "message": message, "mediaUrl": mediaUrl , "extension": extensionStr, "timestamp": timestamp, "replyToId": replyToId]
            
            // Serialize message body
            let jsonData = try JSONSerialization.data(withJSONObject: innerJson, options: [])
            
            // Encrypt message
            WebRtcShareExtManager.shared.initWebRtc(roomID: roomId)
            let encryptedData = try WebRtcShareExtManager.shared.encryptMessage(jsonData)
            let base64Cipher = encryptedData.base64EncodedString()
            
            let recipientPkString = WebRtcShareExtManager.shared.deriveRecipientPkBase64(userId: (receiverId), roomId: roomId)
            self.mailBoxVM.saveMailBoxAPI(recipientPK: recipientPkString, topic: "single_chat", ciphertextBlob: base64Cipher, messageType: messageType, sendPush: true)
            
            self.walletViewModel.sendPushToReceiver(userId: receiverId, message: "\(Store.userDetails?.username ?? "") sent you a new message", type: "2", showLoader: false)
            
        } catch {
            print("sendMailBox error:", error.localizedDescription)
        }
        
    }
    
    
}
