//
//  ShareExtViewControler.swift
//  TapTap
//
//  Created by cqlm2 on 15/12/25.
//

import UIKit
import Combine

class ShareExtViewControler: UIViewController {

    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var userImageVw: UIImageView!
    @IBOutlet weak var userNameLbl: UILabel!
    @IBOutlet weak var searchTF: UITextField!
    
    private var userEntity = [UserEntity]()
    private var filterUserEntity = [UserEntity]()
    private var mailBoxVM = EncrpMailBoxViewModel()
    private var walletViewModel = WalletViewModel()
    private var cancellables = Set<AnyCancellable>()
    private var mediaType: ShareExtMediaTypeEnum?
    private var sharedImage: String?
    private var sharedVideoURL: String?
    private var sharedText: String?
    private var sendArray : [Int] = []
    private var currentReceiverId: String?
    var callBack: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupData()
    }
    
    @IBAction func btnDismiss(_ sender: UIButton) {
        self.dismiss(animated: true) {
            SharePayload.clear()
            self.callBack?()
        }
    }
    
    @objc func btnSendMsg(_ sender: UIButton) {
        
        let point = sender.convert(CGPoint.zero, to: tblVw)
        guard let indexPath = tblVw.indexPathForRow(at: point) else { return }
        let user = self.userEntity[indexPath.row]
        
        guard let myUserId = Store.userDetails?.id, let user2Id = user.id else { return }
        
        let roomId = self.getRoomId(userA: String(myUserId), userB: user2Id)
        self.currentReceiverId = user2Id
        switch mediaType {
        case .text:
            guard let sharedText = self.sharedText else { return }
            self.sendTextMsg(sharedText: sharedText, roomId: roomId, user: user, myUserId: myUserId, user2Id: user2Id)
            
        case .image:
            guard let sharedImagePath = self.sharedImage else { return }
            self.sendImage(from: sharedImagePath, user: user, myUserId: myUserId, roomId: roomId, user2Id: user2Id)
            
        case .video:
            guard let sharedVideoPath = self.sharedVideoURL else { return }
            self.sendVideo(fromPath: sharedVideoPath, user: user, myUserId: myUserId, roomId: roomId, user2Id: user2Id)
            
        case .document:
            break
        default:
            break
        }
        
        self.sendArray.append(indexPath.row)
        self.tblVw.reloadRows(at: [indexPath], with: .automatic)
    }
    
}


extension ShareExtViewControler {
    
    private func setupData() {
        self.searchTF.delegate = self
        self.userImageVw.imageLoad3(imageUrl: Store.userDetails?.image ?? "")
        self.userNameLbl.text = Store.userDetails?.username ?? appName
        self.tblVw.register(UINib(nibName: "ShareExtViewControlerTVC", bundle: nil), forCellReuseIdentifier: "ShareExtViewControlerTVC")
        self.getChatUserList()
        self.bindSharePayload()
        self.bindViewModel()
    }
    
    private func getChatUserList() {
        tblVw.separatorStyle = .singleLine
        self.userEntity = CoreDataHelper.shared.fetchUsers(for: String(Store.userDetails?.id ?? 0))
        self.filterUserEntity = self.userEntity
        self.tblVw.reloadData()
        if (self.userEntity.count) == 0 {
            self.tblVw.setNoDataMessage(NSLocalizedString("No chat found", comment: ""),txtColor: .white)
        } else {
            self.tblVw.backgroundView = nil
        }
    }
    
    private func bindSharePayload() {
        self.mediaType = SharePayload.type
        self.sharedImage = SharePayload.imagePath
        self.sharedVideoURL = SharePayload.videoPath
        self.sharedText = SharePayload.text
    }

    
    private func bindViewModel() {
        self.mailBoxVM.$mailBoxStoreState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state, msgType, _ in
                guard let self = self else { return }
                self.handleMailBoxStoreState(state, msgType)
            }.store(in: &cancellables)
    }
    
    
    private func handleMailBoxStoreState(_ state: AppState<StoreMailboxModel>, _ messageType: Int) {
        switch state {
        case .loading:
                self.showLoadingIndicator(loadingText: NSLocalizedString("Sending...", comment: ""))
        case .success:
            print("MailBoxStore success")
            self.hideLoadingIndicator()
            if let receiverId = self.currentReceiverId {
                self.walletViewModel.sendPushToReceiver(userId: receiverId, message: "\(Store.userDetails?.username ?? "") sent you a new message", type: "2", showLoader: false)
            }
            
        case .failure:
            self.hideLoadingIndicator()
        default:
            self.hideLoadingIndicator()
            break
        }
    }
    
    
    
    func sendMailBoxText(otherUserID: String, roomId: String, messageType: Int, innerJson: [String: Any]) {
        do {
            // Serialize message body
            let jsonData = try JSONSerialization.data(withJSONObject: innerJson, options: [])
            
            // Encrypt message
            WebRtcShareExtManager.shared.initWebRtc(roomID: roomId)
            let encryptedData = try WebRtcShareExtManager.shared.encryptMessage(jsonData)
            let base64Cipher = encryptedData.base64EncodedString()
            
            let recipientPkString = WebRtcShareExtManager.shared.deriveRecipientPkBase64(userId: (otherUserID), roomId: roomId)
            self.mailBoxVM.saveMailBoxAPI(recipientPK: recipientPkString, topic: "single_chat", ciphertextBlob: base64Cipher, messageType: messageType, sendPush: true)
        } catch {
            print("sendMailBox error:", error.localizedDescription)
        }
        
    }
    
    func sendMailBoxMedia(msgID: String, roomId: String, senderId: String, receiverId: String, messageType: Int, fileData: Data, extensionStr: String, isForward: Int = 0, timestamp:Int64, replyToId: String) {
        do {
            
            let innerJson : [String: Any] = ["id": msgID, "roomId": roomId, "senderId": senderId, "receiverId": receiverId, "messageType": messageType, "message": fileData.base64EncodedString(), "extension": extensionStr, "timestamp": timestamp, "replyToId": replyToId]
            
            // Serialize message body
            let jsonData = try JSONSerialization.data(withJSONObject: innerJson, options: [])
            
            // Encrypt message
            WebRtcShareExtManager.shared.initWebRtc(roomID: roomId)
            let encryptedData = try WebRtcShareExtManager.shared.encryptMessage(jsonData)
            let base64Cipher = encryptedData.base64EncodedString()
            
            let recipientPkString = WebRtcShareExtManager.shared.deriveRecipientPkBase64(userId: (receiverId), roomId: roomId)
            self.mailBoxVM.saveMailBoxAPI(recipientPK: recipientPkString, topic: "single_chat", ciphertextBlob: base64Cipher, messageType: messageType, sendPush: true)
        } catch {
            print("sendMailBox error:", error.localizedDescription)
        }
        
    }
    
    
    private func getRoomId(userA: String, userB: String) -> String {
        let sorted = [userA, userB].sorted()
        return "chat_\(sorted[0])_\(sorted[1])"
    }
    
    private func saveTextMessage(user: UserEntity, roomId: String, msgId: String, text: String, timestamp: Int64, isSentByMe: Bool,replyToId: String) {
       
        // Save in background context
        CoreDataHelper.shared.backgroundSaveMessage(msgId: msgId,toUserID: user.id ?? "", senderId: String(Store.userDetails?.id ?? 0), receiverId: user.id ?? "", userName: user.name ?? "", userImage: user.profileImage ?? "", roomID: roomId, text: text, isSentByMe: isSentByMe, msgType: ChatMessageType.plainText.rawValue, timestamp: timestamp,replyToId: replyToId) { message in  }
        }
    
}


extension ShareExtViewControler {
    
    private func sendTextMsg(sharedText: String, roomId: String, user: UserEntity, myUserId: Int, user2Id: String) {
        
        let msgId = UUID().uuidString
        let timeStammp = Int64(Date().timeIntervalSince1970)
        
        self.saveTextMessage(user: user, roomId: roomId, msgId: msgId, text: sharedText, timestamp: timeStammp, isSentByMe: true, replyToId: "")
        
        let messageData = ChatMessageModel(id: msgId, roomId: roomId, senderId: String(myUserId), receiverId: (user2Id), messageType: ChatMessageType.plainText.rawValue, message: sharedText, timestamp: timeStammp, extensionStr: "",isForward: 0, deliveryStatus: 0, isFromCurrentUser: true,replyToId: "")
        
        if let dict = toDictionary(messageData) {
            self.sendMailBoxText(otherUserID: user2Id, roomId: roomId, messageType: ChatMessageType.plainText.rawValue, innerJson: dict)
        }
    }
    
    
    private func sendImage(from imagePath: String, user: UserEntity, myUserId: Int, roomId: String, user2Id: String) {
        
        let url = URL(fileURLWithPath: imagePath)
        
        
        guard let fileData = try? Data(contentsOf: url),
                  let _ = UIImage(data: fileData) else {
                print("Failed to load image")
                return
            }
        
       // let fileData = image.toData()
        let maxSizeInBytes = 5 * 1024 * 1024 //max size = 5 MB
        
        if fileData.count > maxSizeInBytes {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("File too large please select an image under 5 MB.", comment: ""))
            return
        }
        
        let msgID = UUID().uuidString
        let timeStamp = Int64(Date().timeIntervalSince1970)
        
        // Save in Core Data
        CoreDataHelper.shared.backgroundSaveMessage(msgId: msgID, toUserID: user2Id ,senderId: String(myUserId),receiverId: user2Id,userName: user.name ?? "", userImage: user.profileImage ?? "", roomID: roomId, text: "\u{2B12} Photo", isSentByMe: true,msgType: ChatMessageType.image.rawValue,
            timestamp: Int64(Date().timeIntervalSince1970), replyToId: "",chatImage: fileData,chatMediaType: (ChatMediaMsgType.image.rawValue)) { newMessage in }

        
        self.sendMailBoxMedia(msgID: msgID, roomId: roomId, senderId: String(myUserId), receiverId: user2Id, messageType: ChatMessageType.image.rawValue, fileData: fileData, extensionStr: ".png", timestamp: timeStamp, replyToId: "")

    }
    
    func sendVideo(fromPath path: String, user: UserEntity, myUserId: Int, roomId: String, user2Id: String) {
        
        
        let url = URL(fileURLWithPath: path)
        
        let maxSizeInBytes = 10 * 1024 * 1024 // 10 MB
        let fileManager = FileManager.default

        do {
            // Check file size
            let fileSize = try fileManager.attributesOfItem(atPath: url.path)[.size] as? NSNumber ?? 0
            if fileSize.intValue > maxSizeInBytes {
                
                CommonUtilities.shared.showAlert(message: NSLocalizedString("File too large. Please select a video under 10 MB.", comment: ""))
                return
            }

            // Read video data
            let videoData = try Data(contentsOf: url, options: .mappedIfSafe)
            
            // Save to Documents/Videos
            guard let fileName = VideoHelper.saveVideo(data: videoData) else { return }
            
            let msgID = UUID().uuidString
            let timestamp = Int64(Date().timeIntervalSince1970)
            
            // Save message in Core Data (store filename)
            CoreDataHelper.shared.backgroundSaveMessage(msgId: msgID,toUserID: user.id ?? "",senderId: String(myUserId),receiverId: user.id ?? "",userName: user.name ?? "", userImage: user.profileImage ?? "", roomID: roomId,text: "\u{25B6} Video",isSentByMe: true,msgType: ChatMessageType.video.rawValue,timestamp: timestamp, replyToId: "",chatVideo: fileName,chatMediaType: ChatMediaMsgType.video.rawValue) { newMessage in }
            
            self.sendMailBoxMedia(msgID: msgID, roomId: roomId, senderId: String(myUserId), receiverId: user2Id, messageType: ChatMessageType.video.rawValue, fileData: videoData, extensionStr: ".mp4", timestamp: timestamp, replyToId: "")
            

        } catch {
            print("Error sending video:", error.localizedDescription)
        }
    }
    
}


extension ShareExtViewControler: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return (self.userEntity.count)
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ShareExtViewControlerTVC") as? ShareExtViewControlerTVC else { return  UITableViewCell() }
        cell.messageListing = self.userEntity[indexPath.row]
        cell.btnSend.alpha = self.sendArray.contains(indexPath.row) ? 0.5 : 1.0
        cell.btnSend.isUserInteractionEnabled = self.sendArray.contains(indexPath.row) ? false : true
        cell.btnSend.tag = indexPath.row
        cell.btnSend.addTarget(self, action: #selector(btnSendMsg), for: .touchUpInside)
        
        return cell
    }
    
}

extension ShareExtViewControler:  UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if let text = textField.text,
           let textRange = Range(range, in: text) {
            let updatedText = text.replacingCharacters(in: textRange,with: string)
            let trimmedString = updatedText.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "\n", with: "")
           
                if trimmedString == "" {
                    self.userEntity = self.filterUserEntity
                } else {
                    self.userEntity = self.filterUserEntity.filter({ val in
                        val.name?.lowercased().contains(trimmedString.lowercased()) as? Bool ?? false
                    })
                }
            
            self.tblVw.reloadData()
        }
        return true
    }
    
}


enum ShareExtMediaTypeEnum {
    case text
    case image
    case video
    case document
}

struct SharePayload {
    static var type: ShareExtMediaTypeEnum?
    static var imagePath: String?
    static var videoPath: String?
    static var text: String?
    
    static func clear() {
        type = nil
        imagePath = nil
        videoPath = nil
        text = nil
    }
}


