//
//  WebRTCChatVC.swift
//  TapTap
//
//  Created by cqlm2 on 23/09/25.
//

import AudioToolbox
import AVFAudio
import AVFoundation
import AVKit
import Combine
import CoreData
import EmojisReactionKit
import GrowingTextView
import IQKeyboardManagerSwift
import MCEmojiPicker
import MobileCoreServices
import ObjectiveC
import SafariServices
import SDWebImage
import UniformTypeIdentifiers
import UIKit
import WebRTC
import SwiftUI

extension OneToOneChat {
    
    private struct AssociatedKeys {
        static var translatedTextKey: UInt8 = 0
    }
    
    var translatedText: String? {
        get {
            return objc_getAssociatedObject(self, &AssociatedKeys.translatedTextKey) as? String
        } set {
            objc_setAssociatedObject(self, &AssociatedKeys.translatedTextKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
}

class WebRTCChatVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var cameraButton: UIButton!
    @IBOutlet weak var btnOptions: UIButton!
    @IBOutlet weak var btnAdvanceSearch: UIButton!
    @IBOutlet weak var chatTableView: UITableView!
    @IBOutlet weak var bottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var msgTextView: GrowingTextView!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var btnBack: UIButton!
    @IBOutlet weak var sendMsgBtn : UIButton!
    @IBOutlet weak var stack1 : UIStackView!
    @IBOutlet weak var replyVw : UIView!
    @IBOutlet weak var replyMsglbl : UILabel!
    @IBOutlet weak var replyImageVw : UIImageView!
    @IBOutlet weak var messageDayLbl: UILabel!
    @IBOutlet weak var messageDayVw: UIView!
    @IBOutlet weak var animatedGifImageView: UIImageView!
    @IBOutlet weak var messageControlStackView: UIStackView!
    @IBOutlet weak var sendMessageBGview: UIView!
    @IBOutlet weak var recorderBGview: UIView!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var btnCallingOption: UIButton!
    @IBOutlet weak var connectionStatusLbl: UILabel!
    @IBOutlet weak var btnSendIGSC: UIButton!
    @IBOutlet weak var msgArrivalLbl: UILabel!
    
    var otherUserID = String()
    var userName = String()
    var userImage = String()
    var isTranslationOn = false
    var isMsgEdit = false
    var isMsgReply = false
    var shouldStartCall = false
    var msgEditObj: OneToOneChat?
    var isBlockByMe: Int?
    var walletViewModel = WalletViewModel()
    var mailBoxVM = EncrpMailBoxViewModel()
    var profileVM = AuthViewModel()
    var viewModel = ChatViewModel()
    var xirsysVM = XirsysIceServerViewModel()
    var callVM = LiveKitViewModel()
    var reactionPreview: ReactionPreviewView?
    var userEntity: UserEntity?
    var roomId: String = ""
    let mailboxQueue = DispatchQueue(label: "com.app.mailbox.queue")
    var currentVideoURL: URL?
    var downloadTask: URLSessionDownloadTask?
    var isDownloading = false
    var downloadProgressView: DownloadProgressView?
    var downloadedVideoURL: URL?
    var appActiveObserver: NSObjectProtocol?
    private var lastReadSentTs: Int64 = 0
    private var didSetupAfterIce = false
    private var heartBeatTimer: Timer?
    private var isInitiator: Bool = false
    private var isBlockByOther: Int?
    private var player: AVAudioPlayer!
    private var messagePlayer: AVAudioPlayer?
    private var systemSoundID: SystemSoundID = 0
    private var cancellables = Set<AnyCancellable>()
    @Published var messageEntity = [OneToOneChat]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let myUserId = "\(Store.userDetails?.id ?? 0)"
        self.roomId = getRoomId(userA: myUserId, userB: otherUserID)
        self.setupUI()
        WebRtcChatManager.shared.initFactory(roomID: roomId)
        self.bindIceServer()
        self.xirsysVM.getIceServer()
        self.keyboardHandling()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        shouldStartCall = false
    }
    
    deinit {
        cleanupConnections()
        NotificationCenter.default.removeObserver(self)
    }
    
    //MARK: - ACTION
    
    @IBAction func didTapSendIGSC(_ sender: UIButton) {
        if let otherUserID = Int(self.otherUserID) {
            sendIGSCFromChat(userID: otherUserID)
        }
        
    }
    
    @IBAction func didTapSendAudio(_ sender: UIButton) {
    }
    
    @IBAction func didTapDismissAudio(_ sender: UIButton) {
    }
    
    @IBAction func didTapMicButton(_ sender: UIButton) {
        guard Reachability.isConnectedToNetwork() else {
            CommonUtilities.shared.showAlert(message: noInternetConnection)
            return
        }
        
        self.view.endEditing(true)
        let audioVC = AudioViewController(delegate: self)
        audioVC.presentAudioRecorder(target: self)
    }
    
    @IBAction func btnChatAction(_ sender:UIButton) {
        
        guard Reachability.isConnectedToNetwork() else {
            CommonUtilities.shared.showAlert(message: noInternetConnection)
            return
        }
        
        guard let text = msgTextView.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty else {
            return
        }
        
        let msgId = UUID().uuidString
        let timeStammp = Int64(Date().timeIntervalSince1970)
        
        if self.isMsgEdit { // Edit Message
            guard let data = self.msgEditObj else {
                self.isMsgEdit = false
                self.msgEditObj = nil
                self.replyVw.isHidden = true
                self.msgTextView.text = ""
                return
            }
            self.editTextMessage(with: data, newText: text)
        } else { // Send new message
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
            
            self.saveMessage(msgId: msgId, text: text, timestamp: timeStammp, isSentByMe: true,replyToId: replyToID)
            
            let messageData = ChatMessageModel(id: msgId, roomId: self.roomId, senderId: String(Store.userDetails?.id ?? 0), receiverId: (self.otherUserID), messageType: ChatMessageType.plainText.rawValue, message: text, timestamp: timeStammp,extensionStr: "",isForward: 0, deliveryStatus: 0, isFromCurrentUser: true,replyToId: replyToID)
            
            // Send via encrypted WebRTC
            if WebRtcChatManager.shared.canDeliverDirectly() {
                WebRtcChatManager.shared.sendMessage(messageData)
            } else {
                if let dict = toDictionary(messageData) {
                    self.sendMailBox(innerJson: dict, sendPush: true)
                }
            }
        }
       
        
        self.msgTextView.text = ""
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.view.endEditing(true)
        self.cleanupConnections()
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnRemoveReplyVw(_ sender: UIButton) {
        self.isMsgEdit = false
        self.isMsgReply = false
        self.msgEditObj = nil
        self.replyVw.isHidden = true
        self.msgTextView.text = ""
        
    }
    
    @IBAction func pickPDFClick(_ sender: Any) {
        guard Reachability.isConnectedToNetwork() else {
            CommonUtilities.shared.showAlert(message: noInternetConnection)
            return
        }
        
        self.view.endEditing(true)
        self.openDocumentPicker()
    }
    
    @IBAction func imageClick(_ sender:UIButton) {
        guard Reachability.isConnectedToNetwork() else {
            CommonUtilities.shared.showAlert(message: noInternetConnection)
            return
        }
        
        self.view.endEditing(true)
        self.openMediaPicker()
    }
    
    @objc func profileImgTapped(_ gesture : UITapGestureRecognizer) {
        self.view.endEditing(true)
        
        let sb = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = sb.instantiateViewController(withIdentifier: "ImagePreviewerVC") as? ImagePreviewerVC else { return }
        vc.imageUrl = userImage
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        self.present(vc, animated: true)
    }
    
    @objc func lblNameTapped(_ gesture : UITapGestureRecognizer) {
        if let otherUserID = Int(otherUserID) {
            self.view.endEditing(true)
            let stry = UIStoryboard(name: "Main", bundle: nil)
            let vc = stry.instantiateViewController(identifier: "ProfileInfoVC") as! ProfileInfoVC
            vc.hidesBottomBarWhenPushed = true
            vc.profileID = otherUserID
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
}

//MARK: WebRTC Function
extension WebRTCChatVC {
    
     func cleanupConnections() {
        // Leave room
        self.leaveRoomEmitter()
        
        // Stop Heart Beat
        self.stopHeartBeat()
        
        // Close WebRTC connection properly
        WebRtcChatManager.shared.closeConnection()
        
        // Reset state
        self.isInitiator = false
        
        // Clear cancellables
        self.cancellables.forEach({$0.cancel()})
        
        // Remove socket listeners
        SocketIOManager.sharedInstance.socket.off(socketListeners.receiveOffer.instance)
        SocketIOManager.sharedInstance.socket.off(socketListeners.receiveAnswer.instance)
        SocketIOManager.sharedInstance.socket.off(socketListeners.roleAssigned.instance)
        SocketIOManager.sharedInstance.socket.off(socketListeners.receiveCandidate.instance)
        SocketIOManager.sharedInstance.socket.off(socketListeners.userLeft.instance)
        SocketIOManager.sharedInstance.socket.off(socketListeners.promoteInitiator.instance)
        NotificationCenter.default.removeObserver(self, name: Notification.Name("WebRTCChatPush"), object: nil)
        
    }
}


//MARK: Functions
extension WebRTCChatVC {
    
    
    private func setupUI() {
        self.lblName.text = userName
        self.profileImage.imageLoad2(imageUrl: userImage)
        self.lblName.isUserInteractionEnabled = true
        self.profileImage.isUserInteractionEnabled = true
        self.btnCallingOption.isHidden = false
        
        self.registerXIBs()
        self.bindMsgList()
        self.bindMailBoxList()
        self.loadMessages()
        self.bindNewCallStart()
        self.bindActiveCallState()
    }
    
    private func setupView() {
        self.checkAndConnectSocket()
        self.setupWebRTCManager()
        self.setUpSocketListeners()
        self.checkAndConnectSocket()
        self.setUpGestures()
        self.showOptionsButtons()
        self.showCallOptionButtons()
        self.prepareSendMsgSound()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        NotificationCenter.default.addObserver(self, selector: #selector(applicationTerminate), name: Notification.Name("applicationTerminate"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(chatPushPresent(_:)), name: Notification.Name("WebRTCChatPush"), object: nil)
    }
    
    private func getRoomId(userA: String, userB: String) -> String {
        let sorted = [userA, userB].sorted()
        return "chat_\(sorted[0])_\(sorted[1])"
    }
    
    @objc func applicationTerminate() {
        self.cleanupConnections()
    }
    
    @objc func chatPushPresent(_ notification: Notification) {
        guard let userInfo = notification.userInfo, let senderId = userInfo["userId"] as? Int else {
            return
        }
        
        if self.otherUserID == String(senderId) && !WebRtcChatManager.shared.canDeliverDirectly() {
            self.getMailBoxList(showLoader: false)
        }
    }
    
    private func registerXIBs() {
        let msgSender = UINib(nibName: "WebRTCMsgSenderTVC", bundle: nil)
        let docSender = UINib(nibName: "WebRTCDocSenderTVC", bundle: nil)
        let mediaSender = UINib(nibName: "WebRTCMediaSenderTVC", bundle: nil)
        let audioSender = UINib(nibName: "WebRTCAudioSenderTVC", bundle: nil)
        let postSender = UINib(nibName: "WebRTCPostSenderTVC", bundle: nil)
        let callLogsSender = UINib(nibName: "CallLogsSenderTVC", bundle: nil)
        
        let msgReceiver = UINib(nibName: "WebRTCMsgReceiverTVC", bundle: nil)
        let docReceiver = UINib(nibName: "WebRTCDocReceiverTVC", bundle: nil)
        let mediaReceiver = UINib(nibName: "WebRTCMediaReceiverTVC", bundle: nil)
        let audioReceiver = UINib(nibName: "WebRTCAudioReceiverTVC", bundle: nil)
        let postReceiver = UINib(nibName: "WebRTCPostReceiverTVC", bundle: nil)
        let callLogsReceiver = UINib(nibName: "CallLogsReceiverTVC", bundle: nil)
        
        self.chatTableView.register(audioSender, forCellReuseIdentifier: "WebRTCAudioSenderTVC")
        self.chatTableView.register(msgSender, forCellReuseIdentifier: "WebRTCMsgSenderTVC")
        self.chatTableView.register(mediaSender, forCellReuseIdentifier: "WebRTCMediaSenderTVC")
        self.chatTableView.register(docSender, forCellReuseIdentifier: "WebRTCDocSenderTVC")
        self.chatTableView.register(postSender, forCellReuseIdentifier: "WebRTCPostSenderTVC")
        self.chatTableView.register(callLogsSender, forCellReuseIdentifier: "CallLogsSenderTVC")
        
        
        self.chatTableView.register(audioReceiver, forCellReuseIdentifier: "WebRTCAudioReceiverTVC")
        self.chatTableView.register(msgReceiver, forCellReuseIdentifier: "WebRTCMsgReceiverTVC")
        self.chatTableView.register(docReceiver, forCellReuseIdentifier: "WebRTCDocReceiverTVC")
        self.chatTableView.register(mediaReceiver, forCellReuseIdentifier: "WebRTCMediaReceiverTVC")
        self.chatTableView.register(postReceiver, forCellReuseIdentifier: "WebRTCPostReceiverTVC")
        self.chatTableView.register(callLogsReceiver, forCellReuseIdentifier: "CallLogsReceiverTVC")
    }
    
     func getMailBoxList(showLoader: Bool) {
        let recipientPK = WebRtcChatManager.shared.deriveRecipientPkBase64(userId: String(Store.userDetails?.id ?? 0), roomId: self.roomId)
        let newReceipt = recipientPK.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? recipientPK
        self.mailBoxVM.getMailBoxItems(recipientPK: newReceipt)
        if showLoader {
            self.showLoadingIndicator(loadingText: NSLocalizedString("Getting new messages", comment: ""))
        }
    }
    
    private func bindActiveCallState() {
        AppCallManager.shared.$activeCall
            .receive(on: DispatchQueue.main)
            .sink { [weak self] callType in
                
                let isActive = callType != .none
                
                self?.btnCallingOption.isUserInteractionEnabled = !isActive
                self?.btnCallingOption.alpha = isActive ? 0.5 : 1
            }
            .store(in: &cancellables)
    }
    
    private func bindIceServer() {
        self.xirsysVM.$iceServerState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleXirysIceServerState(state)
            }.store(in: &cancellables)
        
        
        self.xirsysVM.$RTCIceServers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] iceServer in
                guard let self = self , !iceServer.isEmpty, !self.didSetupAfterIce else { return }
                self.didSetupAfterIce = true
                self.setupView()
                self.getUserInfoAPI()
            }.store(in: &cancellables)
        
    }
    
    
    private func bindMsgList() {
        self.$messageEntity
            .receive(on: DispatchQueue.main)
            .sink { [weak self] message in
                guard let self = self else { return }
                self.chatTableView.reloadData()
                self.scrollToBottom()
                self.setNoDataMsg(count: message.count)
            }.store(in: &cancellables)
    }
    
    private func bindMailBoxList() {
        self.mailBoxVM.$mailBoxListState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleMailBoxListState(state)
            }.store(in: &cancellables)
        
        
        self.mailBoxVM.$mailBoxStoreState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state, msgType, sendPush in
                guard let self = self else { return }
                self.handleMailBoxStoreState(state, msgType, sendPush)
            }.store(in: &cancellables)
        
    }
    
    
    private func bindNewCallStart() {
        self.callVM.$startCallState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state, type in
                guard let self = self else { return }
                self.handleNewCallStart(state, type)
            }.store(in: &cancellables)
    }
    
    private func handleNewCallStart(_ state: AppState<CallBody>, _ callType: LiveKitCallMode) {
        
        switch state {
        
        case .loading:
            self.showLoadingIndicator()
        case .success(let response):
            self.hideLoadingIndicator()
            
            guard let liveKitUrl = response?.liveKitUrl, let liveKitToken = response?.liveKitToken, let callId = response?.callId else { return }
            DispatchQueue.main.async {
                CallInvitationService.shared().showCallViewLiveKit(callType: callType, initiater: true, liveKitURL: liveKitUrl, liveKitToken: liveKitToken, callId: callId, otherUserId: Int(self.otherUserID) ?? 0, otherUserName: self.userName, otherUserImage: self.userImage)
            }
            
        case .failure:
            self.hideLoadingIndicator()
        default:
            self.hideLoadingIndicator()
            break
        }
        
    }
    
    
    private func handleXirysIceServerState(_ state: AppState<IceServersModel>) {
        
        switch state {
        
        case .loading: self.showLoadingIndicator()
        case .success: self.hideLoadingIndicator()
        case .failure:
            self.hideLoadingIndicator()
            self.navigationController?.popViewController(animated: true)
        default:
            self.hideLoadingIndicator()
            break
            
        }
        
    }
    
    private func handleMailBoxStoreState(_ state: AppState<StoreMailboxModel>, _ messageType: Int, _ sendPush: Bool) {
        switch state {
        case .loading:
            
            if messageType != 1 {
                self.showLoadingIndicator(loadingText: NSLocalizedString("Please wait...Sending media", comment: ""))
            }
            
        case .success:
            self.hideLoadingIndicator()
            
            
            if messageType != 1 {
                let controlJson : [String: Any] = ["command": "file_update", "roomId": self.roomId, "userId": String(Store.userDetails?.id ?? 0)]
                WebRtcChatManager.shared.sendControl(roomId: self.roomId, controlJson: controlJson)
                
            }
            
            if sendPush {
                self.walletViewModel.sendPushToReceiver(userId: self.otherUserID, message: "\(Store.userDetails?.username ?? "") sent you a new message", type: "2", showLoader: false)
            }
            
        case .failure:
            self.hideLoadingIndicator()
        default:
            self.hideLoadingIndicator()
            break
        }
    }
    
    private func handleMailBoxListState(_ state: AppState<ListMailboxModel>) {
        switch state {
        case .loading:
            print("Getting new mailbox list")
        case .success(let response):
            self.hideLoadingIndicator()
            let response = response?.items?.sorted { $0.createdAt ?? "" < $1.createdAt ?? "" }
            self.handleIncomingMailBox(mailboxItem: response)
        default:
            self.hideLoadingIndicator()
            break
        }
    }
    
    private func loadMessages() {
        let user = CoreDataHelper.shared.viewContextGetOrCreateUser(toUserID: self.otherUserID,roomId: self.roomId, name: self.userName, profileImage: self.userImage)
        
        self.userEntity = user
        
        // Fetch all messages
        let messages = CoreDataHelper.shared.viewContextFetchMessages(for: user)
        
        if isTranslationOn {
            self.showLoadingIndicator(loadingText: NSLocalizedString("Translation started..", comment: ""))
            let group = DispatchGroup()
            
            for message in messages {
                // Only translate if messageType == 1 AND sender is not me
                if message.messageType == 1 && message.senderId != String(Store.userDetails?.id ?? 0) {
                    group.enter()
                    TranslationService.shared.translateTextForChat(textToTranslate: message.message ?? "") { translatedText, error in
                        if let translated = translatedText {
                            message.translatedText = translated
                        } else {
                            message.translatedText = message.message
                        }
                        group.leave()
                    }
                }
            }
            
            group.notify(queue: .main) {
                self.hideLoadingIndicator()
                // Sort messages by timestamp
                self.messageEntity = messages.sorted(by: { $0.timestamp < $1.timestamp })
            }
            
        } else {
            self.messageEntity = messages
        }
        self.markMessagesAsRead()
        self.getMailBoxList(showLoader: true) // Get pending message from server
    }

    
    private func getUserInfoAPI() {
        guard let otherUserID = Int(self.otherUserID) else { return }
        self.profileVM.getOtherProfile(id: otherUserID, showLoader: false) { [weak self] profileInfo in
            guard let self = self else { return }
            self.userName = profileInfo?.userDetail?.username ?? ""
            self.lblName.text = profileInfo?.userDetail?.username ?? ""
            self.userImage = profileInfo?.userDetail?.image ?? ""
            self.profileImage.imageLoad2(imageUrl: userImage)
        }
    }
    
    private func scrollToBottom() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }

            guard self.messageEntity.count > 0 else { return }

            let sections = self.chatTableView.numberOfSections
            guard sections > 0 else { return }

            let rows = self.chatTableView.numberOfRows(inSection: 0)
            guard rows > 0 else { return }

            let lastRow = min(self.messageEntity.count - 1, rows - 1)
            guard lastRow >= 0 else { return }

            let indexPath = IndexPath(row: lastRow, section: 0)

            self.chatTableView.layoutIfNeeded()

            if self.chatTableView.indexPathsForVisibleRows?.contains(indexPath) == false {
                self.chatTableView.scrollToRow(at: indexPath, at: .bottom, animated: true)
            }
        }
    }

    
    private func setUpGestures() {
        let gestureLblName = UITapGestureRecognizer(target: self, action: #selector(lblNameTapped(_:)))
        self.lblName.addGestureRecognizer(gestureLblName)
        
        let gestureProfilePic = UITapGestureRecognizer(target: self, action: #selector(profileImgTapped(_:)))
        self.profileImage.addGestureRecognizer(gestureProfilePic)
    }
    
    private func prepareSendMsgSound() {
        guard let url = Bundle.main.url(forResource: "message", withExtension: "wav") else {
            return
        }
        
        do {
            messagePlayer = try AVAudioPlayer(contentsOf: url)
            messagePlayer?.prepareToPlay()
        } catch { // Fallback: SystemSoundID
            AudioServicesCreateSystemSoundID(url as CFURL, &systemSoundID)
        }
    }
    
    
     func playSendMsgSound() {
        if let player = messagePlayer {
            player.currentTime = 0
            player.play()
        } else if systemSoundID != 0 {
            AudioServicesPlaySystemSound(systemSoundID)
        } else {
            print("No sound available to play")
        }
    }
    
    
    private func setNoDataMsg(count: Int) {
        if count == 0 {
            chatTableView.setNoDataMessage(NSLocalizedString("No message found", comment: ""), txtColor: .white)
        } else {
            chatTableView.backgroundView = nil
        }
    }
    
}


//MARK: Socket Emitters
extension WebRTCChatVC {
    
    private func checkAndConnectSocket() {
        self.showLoadingIndicator()
        
        guard Reachability.isConnectedToNetwork() else {
            CommonUtilities.shared.showAlertSingleAction(message: noInternetConnection) { [weak self] oktapped in
                guard let self = self else { return }
                self.navigationController?.popViewController(animated: true)
            }
            self.hideLoadingIndicator()
            return
        }
        
        if SocketIOManager.sharedInstance.isConnected() {
            self.hideLoadingIndicator()
            joinRoomEmitter()
            
        } else {
            SocketIOManager.sharedInstance.connectMySocket()
            print("Try to connect socket ")
        }
    }
    
    
    private func stopHeartBeat() {
        heartBeatTimer?.invalidate()
        heartBeatTimer = nil
    }
    
    private func startHeartBeat() {
        stopHeartBeat()
        heartBeatTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.roomHeartBeatEmitter()
        }
        RunLoop.current.add(heartBeatTimer!, forMode: .common)
    }
    
    private func roomHeartBeatEmitter() {
        SocketIOManager.sharedInstance.roomHeartBeatEmitter(roomId: roomId)
    }
    
    
    private func joinRoomEmitter() {
        SocketIOManager.sharedInstance.joinRoomEmitter(roomId: roomId)
    }
    
    private func leaveRoomEmitter() {
        SocketIOManager.sharedInstance.leaveRoomEmitter(roomId: roomId)
    }
    
    private func sendOfferToSignaling(_ offer: RTCSessionDescription) {
        SocketIOManager.sharedInstance.sendOfferToSignalingEmitter(toUserId: self.otherUserID, sdp: offer.sdp)
    }
    
    private func sendAnswerToSignaling(_ answer: RTCSessionDescription) {
        SocketIOManager.sharedInstance.sendAnswerToSignalingEmitter(toUserId: self.otherUserID, sdp: answer.sdp)
    }
    
    private func sendIceToSignaling(_ candidate: RTCIceCandidate) {
        SocketIOManager.sharedInstance.sendCandidateEmitter(toUserId: self.otherUserID, sdpMid: candidate.sdpMid ?? "", sdpMLineIndex: candidate.sdpMLineIndex, sdp: candidate.sdp)
    }
    
    
}

//MARK: Socket Listener
extension WebRTCChatVC {
    
    private func setUpSocketListeners() {
        self.connectUserListener()
        self.promoteInitiatorListener()
        self.roleAssignedListener()
        self.receiveOfferListener()
        self.receiveAnswerListener()
        self.receiveCandidateListener()
        self.userLeftListener()
    }
    
    
    private func connectUserListener() {
        SocketIOManager.sharedInstance.connect_user_listen { [weak self] in
            guard let self = self else { return }
            self.hideLoadingIndicator()
            self.joinRoomEmitter()
        }
    }
    
    private func roleAssignedListener() {
        SocketIOManager.sharedInstance.roleAssignedListener { [weak self] result in
            guard let self = self, !WebRtcChatManager.shared.canDeliverDirectly() else { return }
            switch result {
            case .success(let response):
                DispatchQueue.main.async {
                    
                    let isInitiatorFromServer = response.initiator ?? false
                    let eventUserId = response.userId ?? "0"
                    
                    if eventUserId == Store.userDetails?.id?.description ?? "0" {
                        self.isInitiator = isInitiatorFromServer
                        
                        // Close existing connection and create new one with updated manager
                        WebRtcChatManager.shared.closeConnection()
                        self.setupWebRTCManager() // Use the new setup method
                        
                        if self.isInitiator {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                WebRtcChatManager.shared.createOffer { offer in
                                    self.sendOfferToSignaling(offer)
                                }
                            }
                        }
                    } else {
                        if self.isInitiator {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                WebRtcChatManager.shared.createOffer { offer in
                                    self.sendOfferToSignaling(offer)
                                }
                            }
                        }
                    }
                }
            case .failure(let error):
                print("Role assignment error: \(error.localizedDescription)")
            }
        }
    }
    
    
    private func receiveOfferListener() {
        SocketIOManager.sharedInstance.receiveOfferListener { [weak self] result in
            guard let self = self, !WebRtcChatManager.shared.canDeliverDirectly() else { return }
            switch result {
            case .success(let response):
                DispatchQueue.main.async {
                    
                    
                    guard let remoteSdp = response.sdp, !remoteSdp.isEmpty else {
                        return
                    }
                    
                    let offer = RTCSessionDescription(type: .offer, sdp: remoteSdp)
                    
                    if !WebRtcChatManager.shared.hasActivePeerConnection() {
                        self.setupWebRTCManager() // Use the new setup method
                    } else {
                        WebRtcChatManager.shared.closeConnection()
                        self.setupWebRTCManager() // Use the new setup method
                    }
                    
                    // Apply remote SDP and create answer
                    WebRtcChatManager.shared.setRemoteDescription(offer)
                    WebRtcChatManager.shared.createAnswer { answer in
                        self.sendAnswerToSignaling(answer)
                    }
                }
            case .failure(let error):
                print("Receive offer error: \(error.localizedDescription)")
            }
        }
    }
    
    private func receiveAnswerListener() {
        SocketIOManager.sharedInstance.receiveAnswerListener { [weak self] result in
            guard let _ = self, !WebRtcChatManager.shared.canDeliverDirectly() else { return }
            switch  result {
            case .success(let response):
                
                guard let remoteSdp = response.sdp, !remoteSdp.isEmpty else {
                    return
                }
                let answer = RTCSessionDescription(type: .answer, sdp: remoteSdp)
                WebRtcChatManager.shared.setRemoteDescription(answer)
                
            case .failure(let error): print(error.localizedDescription)
                
            }
        }
    }
    
    
    private func receiveCandidateListener() {
        SocketIOManager.sharedInstance.receiveCandidateListener { [weak self] result in
            guard let _ = self, !WebRtcChatManager.shared.canDeliverDirectly() else { return }
            switch result {
            case .success(let response):
                let sdpMid = response.sdpMid ?? ""
                let sdp = response.sdp ?? ""
                let mLine = response.sdpMLineIndex ?? -1
                
                if !sdp.isEmpty && !sdpMid.isEmpty && mLine >= 0 {
                    let ice = RTCIceCandidate(sdp: sdp, sdpMLineIndex: mLine, sdpMid: sdpMid)
                    WebRtcChatManager.shared.addIceCandidate(ice)
                } else {
                    print(" receiveCandidate: invalid candidate payload")
                }
                
            case .failure(let error): print(error.localizedDescription)
                
            }
            
        }
    }
    
    
    private func userLeftListener() {
        SocketIOManager.sharedInstance.userLeftListener { [weak self] in
            guard let _ = self else { return }
            
        }
    }
    
    private func promoteInitiatorListener() {
        SocketIOManager.sharedInstance.promoteInitiatorListener { [weak self] result in
            guard let self = self, !WebRtcChatManager.shared.canDeliverDirectly() else { return }
            switch result {
            case .success(let response):
                DispatchQueue.main.async {
                    let newInitiatorId = response.newInitiatorId ?? ""
                    let becameInitiator = (newInitiatorId == Store.userDetails?.id?.description ?? "0")
                    self.isInitiator = becameInitiator
                    
                    if self.isInitiator {
                        WebRtcChatManager.shared.closeConnection()
                        self.setupWebRTCManager() // Use the new setup method
                        
                        WebRtcChatManager.shared.createOffer { offer in
                            self.sendOfferToSignaling(offer)
                        }
                    } else {
                        print("Not promoted, newInitiatorId=\(newInitiatorId)")
                    }
                }
            case .failure(let error):
                print("Promote initiator error: \(error.localizedDescription)")
            }
        }
    }
}



//MARK: Handle keyboard position
extension WebRTCChatVC {
    
    private func keyboardHandling() {
        IQKeyboardManager.shared.disabledToolbarClasses.append(WebRTCChatVC.self)
        IQKeyboardManager.shared.disabledDistanceHandlingClasses.append(WebRTCChatVC.self)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @objc private func keyboardWillHide(notification: NSNotification) {
        self.bottomConstraint.constant = 0
    }
    
    @objc private func keyboardWillShow(notification: NSNotification) {
        
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            self.bottomConstraint.constant = (keyboardSize.height - self.view.safeAreaInsets.bottom)
            self.view.layoutIfNeeded()
            self.view.setNeedsLayout()
            self.scrollToBottom()
        }
    }
    
}

// MARK: WebRTC Function
extension WebRTCChatVC {
    
    private func setupWebRTCManager() {
        WebRtcChatManager.shared.createPeerConnection(
            isInitiator: self.isInitiator, iceServers: self.xirsysVM.RTCIceServers,
            onJsonMessage: { [weak self] json in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    
                    if let command = json["command"] as? String, command != "" {
                        self.handleIncomingCommand(with: json) // Handle incoming command
                    } else {
                        self.handleIncomingJson(json)
                    }
                }
            },
            onFileReceived: { [weak self] fileId, msgId, replyToId, data, messageType, extensionStr, fromUserId, toUserId in
                guard let self = self else { return }
                self.handleReceivedFile(fileId: fileId, msgId: msgId, replyToId: replyToId, data: data, messageType: messageType, extensionStr: extensionStr)
            },
            onIceCandidate: { [weak self] candidate in
                guard let self = self else { return }
                self.sendIceToSignaling(candidate)
            },
            onConnectionState: { [weak self] state in
                guard let self = self else { return }
                self.handleConnectionState(state)
            },
            onMessageDelivered: { [weak self] messageId in
                guard let self = self else { return }
                self.handleMessageDelivered(messageId: messageId)
            }
        )
    }
    
    private func handleConnectionState(_ state: RTCPeerConnectionState) {
        DispatchQueue.main.async {
            switch state {
            case .connecting:
                self.connectionStatusLbl.text = NSLocalizedString("Connecting", comment: "")
                self.connectionStatusLbl.isHidden = false
            case .connected:
                print("WebRTC DataChannel connected")
                self.connectionStatusLbl.text = NSLocalizedString("Connected", comment: "")
                self.connectionStatusLbl.isHidden = false
                self.startHeartBeat()
                
            case .disconnected, .failed:
                self.connectionStatusLbl.text = NSLocalizedString("Disconnected/Failed", comment: "")
                self.connectionStatusLbl.isHidden = false
                CommonUtilities.shared.showToast(message: "Connection lost, reconnecting...",color: AppColors.yellowNew.value,textColor: .black)
                
                
                WebRtcChatManager.shared.closeConnection()
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    self.setupWebRTCManager()
                    if self.isInitiator {
                        WebRtcChatManager.shared.createOffer { offer in
                            self.sendOfferToSignaling(offer)
                        }
                    }
                }
                
            case .closed:
                self.connectionStatusLbl.text = NSLocalizedString("Closed", comment: "")
                self.connectionStatusLbl.isHidden = false
            default:
                self.connectionStatusLbl.isHidden = true
                break
            }
        }
    }
    
    private func handleMessageDelivered(messageId: String) {
       // print("Message delivered: \(messageId)")
        // Update UI to show delivery status if needed
    }
    
     func handleReceivedFile(fileId: String,msgId: String, replyToId: String, data: Data, messageType: Int, extensionStr: String?) {
        DispatchQueue.main.async {
            switch messageType {
            case 2: // Image
                self.handleIncomingImage(data: data, msgId: msgId, replyToId: replyToId)
            case 3: // Video
                self.handleIncomingVideo(videoData: data,msgId: msgId, replyToId: replyToId)
            case 4: // Audio
                self.handleIncomingAudio(audioData: data, msgId: msgId, replyToId: replyToId)
            case 5: // PDF
                self.handleIncomingDoc(docData: data, msgId: msgId, replyToId: replyToId)
            default:
                print("Unknown file type: \(messageType)")
            }
        }
    }

    
    func scroolToLast() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            if (self.messageEntity.count) > 2 {
                let indexPath = IndexPath(row:( self.messageEntity.count) - 1, section: 0)
                self.chatTableView.scrollToRow(at: indexPath, at: UITableView.ScrollPosition.bottom, animated: false)
            }
        }
    }
    
    func showArrivalMessage() {
        let text = MessageTextProvider.getRandomMessage()

        msgArrivalLbl.text = text
        msgArrivalLbl.alpha = 0
        msgArrivalLbl.isHidden = false

        // Fade In (0 → 1)
        UIView.animate(withDuration: 0.4, animations: {
            self.msgArrivalLbl.alpha = 1
        }, completion: { _ in
            // Wait for 3 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                // Fade Out (1 → 0)
                UIView.animate(withDuration: 0.4, animations: {
                    self.msgArrivalLbl.alpha = 0
                }, completion: { _ in
                    self.msgArrivalLbl.isHidden = true
                })
            }
        })
    }

    func markMessagesAsRead() {

//        // Find last unread message from peer
//        guard let lastUnread = messageEntity.last(where: {
//            !$0.isFromCurrentUser && $0.deliveryStatus != 2
//        }) else {
//            return
//        }
//
//        let readUptoTs = lastUnread.timestamp
//
//        // Prevent duplicate READ spam (WebRTC blink fix)
//        if readUptoTs <= lastReadSentTs {
//            print("SEEN_DEBUG: READ skipped (already sent)")
//            return
//        }
//        lastReadSentTs = readUptoTs
//
//        print("SEEN_DEBUG: Sending READ upto ts=\(readUptoTs)")
//
//        // Local update (receiver side)
//        DispatchQueue.global(qos: .background).async {
//            for (index, msg) in self.messageEntity.enumerated() {
//                if !msg.isFromCurrentUser,
//                   msg.deliveryStatus != 2,
//                   (msg.timestamp) <= readUptoTs {
//                    guard let msgId = msg.id else { return }
//                    msg.deliveryStatus = 2
//                    
//                    CoreDataHelper.shared.updateDeliveryStatus(msgId: msgId, deliveryStatus: 2)
//                    
//                    DispatchQueue.main.async {
//                        if let index = self.messageEntity.firstIndex(where: {$0.id == msgId}) {
//                            let indexPath = IndexPath(row: index, section: 0)
//                            self.chatTableView.reloadRows(at: [indexPath], with: .none)
//                        }
//                    }
//                }
//            }
//        }
//
//        // Send READ control over WebRTC
//        let ctrl: [String: Any] = [
//            "command": "read_message",
//            "roomId": roomId,
//            "readUptoTs": readUptoTs,
//            "readerId": "\(Store.userDetails?.id ?? 0)",
//            "timestamp": Int64(Date().timeIntervalSince1970)
//        ]
//        
//        if WebRtcChatManager.shared.canDeliverDirectly() {
//            WebRtcChatManager.shared.sendControl(roomId: roomId, controlJson: ctrl)
//        } else {
//            self.sendMailBox(innerJson: ctrl, sendPush: false)
//        }

    }
    
    
}


final class MessageTextProvider {

    private static let messages = [
        "Hang tight! New messages are coming in.",
        "Updating your inbox…",
        "Syncing new messages…",
        "New messages are on the way…",
        "Hold on! Fresh messages are on the way."
    ]

    private static var lastMessage: String?

    static func getRandomMessage() -> String {
        let filtered = messages.filter { $0 != lastMessage }
        let newMessage = filtered.randomElement() ?? messages.randomElement()!
        lastMessage = newMessage
        return newMessage
    }
   
}
