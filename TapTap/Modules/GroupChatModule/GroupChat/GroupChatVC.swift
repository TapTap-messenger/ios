//
//  GroupChatVC.swift
//  Taptap2
//
//  Created by GauravDhiman on 18/07/25.
//

import UIKit
import Combine
import SkeletonView
import IQKeyboardManagerSwift
import GrowingTextView
import WebRTC
import EmojisReactionKit
import SnapKit

class GroupChatVC: UIViewController {
    
    //MARK: - Outlets    
    @IBOutlet weak var groupChatTV: UITableView!
    @IBOutlet weak var groupImgVw: UIImageView!
    @IBOutlet weak var groupNameLbl: UILabel!
    @IBOutlet weak var btnOption: UIButton!
    @IBOutlet weak var chatBGImage: UIImageView!
    @IBOutlet weak var msgTextView: GrowingTextView!
    @IBOutlet weak var msgBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var sendMsgVw: UIView!
    @IBOutlet weak var onlyAdminMsgVw: UIView!
    @IBOutlet weak var pinMsgVw: UIView!
    @IBOutlet weak var btnCamera: UIButton!
    @IBOutlet weak var btnMic: UIButton!
    @IBOutlet weak var btnCallingOption: UIButton!
    @IBOutlet weak var replyVw: UIView!
    @IBOutlet weak var replyMsglbl: UILabel!
    @IBOutlet weak var replyImageVw: UIImageView!
    @IBOutlet weak var pinMsgTblVw: UITableView!
    @IBOutlet weak var sendCoinBtn: UIButton!
    @IBOutlet weak var pinPgVw: VerticalPageIndicator!
    @IBOutlet weak var activeCallVw: UIView!
    @IBOutlet weak var joinCallBtn: UIButton!
    @IBOutlet weak var callTypeLbl: UILabel!
    @IBOutlet weak var callTypeIconVw: UIImageView!
    
    let myUserId = String(Store.userDetails?.id ?? 0)
    let myDeviceId = getOrCreateDeviceId()
    var groupId: Int?
    var groupName: String?
    var groupImg: String?
    var reactionPreview: ReactionPreviewView?
    var isMsgReply = false
    var isMsgEdit = false
    var viewModel = GroupChatViewModel()
    var mailBoxVM = EncrpMailBoxViewModel()
    var groupCallVM = GroupCallViewModel()
    var messageIntervalMillis: Int = 0
    var currentVideoURL: URL?
    var appActiveObserver: NSObjectProtocol?
    var shouldStartCall = false
    private var rippleLayer: CAShapeLayer?
    private var player: AVAudioPlayer!
    private var messagePlayer: AVAudioPlayer?
    private var systemSoundID: SystemSoundID = 0
    private var cancellables = Set<AnyCancellable>()
    private var walletViewModel = WalletViewModel()
    var msgEditObj: GroupMessageEntity?
    @Published var messageEntity = [GroupMessageEntity]()
    @Published var pinnedMsgEntity = [GroupMessageEntity]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.registerXib()
        self.setUpInfo()
        self.bindViewModel()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        getGroupInfo()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        shouldStartCall = false
    }
    
    deinit {
        print("GroupInfoVC deinitialized")
        self.cancellables.forEach({$0.cancel()})
        NotificationCenter.default.removeObserver(self)
    }

    //MARK: - Actions
    @IBAction func didTapSendCoin(_ sender: UIButton) {
        guard let groupDetail = self.viewModel.groupDetailBody, let adminInfo = groupDetail.groupmembers?.first(where: {$0.isAdmin == 1}) else { return }
        self.sendIGSC(adminInfo: adminInfo)
    }
    
    @IBAction func didTapBack(_ sender: UIButton) {
        self.cleanupConnections()
        self.navigationController?.popToRootViewController(animated: true)
    }
    
    @IBAction func didTapMicIcon(_ sender: UIButton) {
        self.view.endEditing(true)
        
        guard Reachability.isConnectedToNetwork() else {
            CommonUtilities.shared.showAlert(message: noInternetConnection)
            return
        }
        
        let result = canSendMessage(myId: "\(Store.userDetails?.id ?? 0)",intervalStatus: self.messageIntervalMillis)
        
        if !result.allowed {
            let secondsLeft = result.waitTime
            CommonUtilities.shared.showAlert(message: "Please wait \(secondsLeft) seconds before sending another message.")
            return
        }
        
        let audioVC = AudioViewController(delegate: self)
        audioVC.presentAudioRecorder(target: self)
    }
    
    @IBAction func didTapCameraButton(_ sender: UIButton) {
        self.view.endEditing(true)
        
        guard Reachability.isConnectedToNetwork() else {
            CommonUtilities.shared.showAlert(message: noInternetConnection)
            return
        }
        
        let result = canSendMessage(myId: "\(Store.userDetails?.id ?? 0)",intervalStatus: self.messageIntervalMillis)
        
        if !result.allowed {
            let secondsLeft = result.waitTime
            CommonUtilities.shared.showAlert(message: "Please wait \(secondsLeft) seconds before sending another message.")
            return
        }
        
        self.openMediaPicker()
    }
    
    @IBAction func didTapDocumentButton(_ sender: UIButton) {
        self.view.endEditing(true)
        
        guard Reachability.isConnectedToNetwork() else {
            CommonUtilities.shared.showAlert(message: noInternetConnection)
            return
        }
     
        let result = canSendMessage(myId: "\(Store.userDetails?.id ?? 0)",intervalStatus: self.messageIntervalMillis)
        
        if !result.allowed {
            let secondsLeft = result.waitTime
            CommonUtilities.shared.showAlert(message: "Please wait \(secondsLeft) seconds before sending another message.")
            return
        }
        
        self.openDocumentPicker()
    }
    
    
    @IBAction func didTapSendMsgButton(_ sender: UIButton) {
        
        guard Reachability.isConnectedToNetwork() else {
            CommonUtilities.shared.showAlert(message: noInternetConnection)
            return
        }
       
        let result = canSendMessage(myId: "\(Store.userDetails?.id ?? 0)",intervalStatus: self.messageIntervalMillis)
        
        if !result.allowed {
            let secondsLeft = result.waitTime
            CommonUtilities.shared.showAlert(message: "Please wait \(secondsLeft) seconds before sending another message.")
            return
        }
        
        
        guard let text = msgTextView.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty else {
            return
        }
        
        let msgId = UUID().uuidString
        let timeStamp = Int64(Date().timeIntervalSince1970)
        
        
        if self.isMsgEdit { // Edit Message
            guard let data = self.msgEditObj else {
                self.isMsgEdit = false
                self.msgEditObj = nil
                self.replyVw.isHidden = true
                self.msgTextView.text = ""
                return
            }
            self.editTextMessage(with: data, newText: text)
        } else {
            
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
            
            let messageData = GroupChatMessageModel(id: msgId, groupId: String(self.groupId ?? 0), senderId: String( Store.userDetails?.id ?? 0), senderName: Store.userDetails?.name ?? appName, senderImage: Store.userDetails?.image ?? "", receiverId: "0", messageType: ChatMessageType.plainText.rawValue, message: text, timestamp: timeStamp, deliveryStatus: 0, isFromCurrentUser: true, replyToId: replyToID)
            
            self.msgTextView.text = ""
            self.saveGroupMessage(with: messageData)
            
            let params : parameter = ["id": messageData.id, "groupId": messageData.groupId, "senderId": messageData.senderId, "senderName": messageData.senderName, "senderImage": messageData.senderImage, "receiverId": messageData.receiverId, "messageType": messageData.messageType, "message": messageData.message, "timestamp": messageData.timestamp, "deliveryStatus": messageData.deliveryStatus, "isFromCurrentUser": messageData.isFromCurrentUser, "replyToId": messageData.replyToId]
            
            let _ = GroupWebRtcManager.shared.sendMessageBroadcast(innerJson: params)
            self.sendMailBox(innerJson: params)
        }
    }
    
    @IBAction func btnRemoveReplyVw(_ sender: UIButton) {
        self.isMsgEdit = false
        self.isMsgReply = false
        self.msgEditObj = nil
        self.replyVw.isHidden = true
        self.msgTextView.text = ""
    }
    
    @IBAction func didTapJoinCall(_ sender: UIButton) {
        
        guard let info = viewModel.groupDetailBody, info.isCallActive == true,  AppCallManager.shared.isCallActive == false,
            let roomId = info.roomId, let callId = info.callId, let callType = info.callType else {
            return
        }
        
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupCallInvitationVC") as? GroupCallInvitationVC else {
            return
        }

        vc.callType = callType
        vc.callId = callId
        vc.roomId = roomId
        vc.callerName = nil
        vc.groupName = self.groupName ?? ""
        vc.groupImgUrl = self.groupImg ?? ""
        vc.acceptCallBack = { [weak self] liveKitUrl, liveKitToken, callType, groupName, groupImgUrl, callId in
            guard let _ = self else { return }
            
            CallInvitationService.shared().showGroupCallView(liveKitURL: liveKitUrl, liveKitToken: liveKitToken, groupName: groupName, groupImgUrl: groupImgUrl, callMode: callType, callId: callId, initiater: false)
            
        }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc private func lblNameTapped(_ gesture : UITapGestureRecognizer) {
        self.view.endEditing(true)
        guard let groupID = self.groupId else { return }
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupInfoVC") as? GroupInfoVC else { return }
        vc.groupID = groupID
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc private func profileImgTapped(_ gesture : UITapGestureRecognizer) {
        self.view.endEditing(true)
        if let groupImg = self.groupImg {
            
            let sb = UIStoryboard(name: "Main", bundle: nil)
            guard let vc = sb.instantiateViewController(withIdentifier: "ImagePreviewerVC") as? ImagePreviewerVC else { return }
            vc.imageUrl = groupImg
            vc.modalPresentationStyle = .overFullScreen
            vc.modalTransitionStyle = .crossDissolve
            self.present(vc, animated: true)
        }
    }
    
    @objc private func pinMsgTapped(_ gesture : UILongPressGestureRecognizer) {
        guard gesture.state == .began else { return }
        
        self.view.endEditing(true)
        let unPinAlert = UIAlertController(title: appName, message: nil, preferredStyle: .actionSheet)
        let unPinMsgAction = UIAlertAction(title: NSLocalizedString("UnPin", comment: ""), style: .default) { [weak self] _ in
            guard let _ = self else { return }
        }
        let cancel = UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel)
        unPinAlert.addAction(unPinMsgAction)
        unPinAlert.addAction(cancel)
        [unPinMsgAction,cancel].forEach({$0.setValue(UIColor.white, forKey: "titleTextColor")})
        self.present(unPinAlert, animated: true)
    }
    
    
}

//MARK: - Extension functions
extension GroupChatVC {
    
    private func registerXib() {
        let msgSender = UINib(nibName: "WebRTCMsgSenderTVC", bundle: nil)
        let docSender = UINib(nibName: "WebRTCDocSenderTVC", bundle: nil)
        let mediaSender = UINib(nibName: "WebRTCMediaSenderTVC", bundle: nil)
        let audioSender = UINib(nibName: "WebRTCAudioSenderTVC", bundle: nil)
        let msgReceiver = UINib(nibName: "WebRTCMsgReceiverTVC", bundle: nil)
        let docReceiver = UINib(nibName: "WebRTCDocReceiverTVC", bundle: nil)
        let mediaReceiver = UINib(nibName: "WebRTCMediaReceiverTVC", bundle: nil)
        let audioReceiver = UINib(nibName: "WebRTCAudioReceiverTVC", bundle: nil)
        let pinTVC = UINib(nibName: "GroupMsgPinTVC", bundle: nil)
        self.groupChatTV.register(audioSender, forCellReuseIdentifier: "WebRTCAudioSenderTVC")
        self.groupChatTV.register(msgSender, forCellReuseIdentifier: "WebRTCMsgSenderTVC")
        self.groupChatTV.register(mediaSender, forCellReuseIdentifier: "WebRTCMediaSenderTVC")
        self.groupChatTV.register(docSender, forCellReuseIdentifier: "WebRTCDocSenderTVC")
        self.groupChatTV.register(audioReceiver, forCellReuseIdentifier: "WebRTCAudioReceiverTVC")
        self.groupChatTV.register(msgReceiver, forCellReuseIdentifier: "WebRTCMsgReceiverTVC")
        self.groupChatTV.register(docReceiver, forCellReuseIdentifier: "WebRTCDocReceiverTVC")
        self.groupChatTV.register(mediaReceiver, forCellReuseIdentifier: "WebRTCMediaReceiverTVC")
        self.pinMsgTblVw.register(pinTVC, forCellReuseIdentifier: "GroupMsgPinTVC")
    }
    
    private func setUpInfo() {
        
        self.msgTextView.autocapitalizationType = .none
        self.msgTextView.enablesReturnKeyAutomatically = true
        self.msgTextView.autocorrectionType = .no
        self.msgTextView.spellCheckingType = .no
        
        self.groupImgVw.imageLoad3(imageUrl: self.groupImg ?? "")
        self.groupNameLbl.text = self.groupName ?? appName
        
        self.groupNameLbl.isUserInteractionEnabled = true
        self.groupImgVw.isUserInteractionEnabled = true
        self.btnCallingOption.isHidden = false
        
        self.bindGroupMsgList()
        self.bindPinnedMsgList()
        self.bindMailBoxList()
        self.bindStartCall()
        self.setUpSocketListeners()
        self.checkAndConnectSocket()
        self.prepareSendMsgSound()
        self.keyboardHandling()
        self.setupGestures()
        
        NotificationCenter.default.addObserver(self, selector: #selector(applicationTerminate), name: Notification.Name("applicationTerminate"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(chatPushPresent(_:)), name: Notification.Name("WebRTCGroupChatPush"), object: nil)
    }
    
    
    @objc func applicationTerminate() {
        self.cleanupConnections()
    }
    
    @objc func chatPushPresent(_ notification: Notification) {
        guard let userInfo = notification.userInfo, let groupID = userInfo["groupId"] as? String, let intGroupId = Int(groupID), intGroupId == self.groupId else {
            return
        }
        self.getMailBoxList()
    }
    
    private func loadGroupMessages() {
        if let groupId = self.groupId, groupId != 0 {
            let messages = CoreDataHelper.shared.fetchGroupMessages(for: String(groupId))
            self.messageEntity = messages
            self.pinnedMsgEntity = messages.filter({$0.isPinned == true})
            self.getMailBoxList() // get pending message from server
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    private func bindGroupMsgList() {
        self.$messageEntity
            .receive(on: DispatchQueue.main)
            .sink { [weak self] message in
                guard let self = self else { return }
                self.groupChatTV.reloadData()
                self.scrollToBottom()
                self.setNoDataMsg(count: message.count)
            }.store(in: &cancellables)
    }
    
    private func bindPinnedMsgList() {
        self.$pinnedMsgEntity
            .receive(on: DispatchQueue.main)
            .sink { [weak self] message in
                guard let self = self else { return }
                self.pinMsgTblVw.reloadData()
                self.handlePinMsgView(count: message.count)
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
            .sink { [weak self] state, msgType, _ in
                guard let self = self else { return }
                self.handleMailBoxStoreState(state, msgType)
            }.store(in: &cancellables)
        
    }
    
    private func bindStartCall() {
        self.groupCallVM.$startGroupCallState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state, callType in
                guard let self = self else { return }
                self.handleStartCallState(state, callType)
            }.store(in: &cancellables)
    }
    
    
    private func bindViewModel() {
        self.viewModel.$groupDetailState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleGroupInfoState(state)
            }.store(in: &cancellables)
    }
    
    private func handleStartCallState(_ state: AppState<GroupCallingBody>, _ callType: String) {
        switch state {
        case .loading:
            self.showLoadingIndicator()
        case .success(let response):
            self.hideLoadingIndicator()
            guard let liveKitUrl = response?.liveKitURL, let liveKitToken = response?.liveKitToken, let callId = response?.callID else { return }
                        
            CallInvitationService.shared().showGroupCallView(liveKitURL: liveKitUrl, liveKitToken: liveKitToken, groupName: self.groupName ?? appName, groupImgUrl: self.groupImg ?? "", callMode: callType, callId: callId, initiater: true)
            
            
        case .failure(let error):
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default:
            self.hideLoadingIndicator()
            break
        }
    }
    
    private func handleMailBoxStoreState(_ state: AppState<StoreMailboxModel>, _ messageType: Int) {
        switch state {
        case .loading:
            if messageType != 1 {
                self.showLoadingIndicator(loadingText: NSLocalizedString("Please wait...Sending media", comment: ""))
            }
        case .success:
            self.hideLoadingIndicator()
            if messageType == 1 {
                
                guard
                    let groupMembers = self.viewModel.groupDetailBody?.groupmembers,
                    let groupId = self.groupId,
                    !groupMembers.isEmpty
                else { return }
                
                let offlinePeers = GroupWebRtcManager.shared.getOfflinePeers(
                    allMembers: groupMembers,
                    myUserId: self.myUserId
                )
                guard !offlinePeers.isEmpty else { return }
                let pushMsg = "You have a new message in the \(self.groupName ?? "group")."
                let userIds = offlinePeers.map({"\($0.userID ?? 0)" }).joined(separator: ",")
                self.viewModel.sendGroupPushAPI(userIds: userIds, groupId: String(groupId), message: pushMsg)
                
            } else {
                let controlJson : [String: Any] = ["command": "file_update", "groupId": String(self.groupId ?? 0), "senderId": String(Store.userDetails?.id ?? 0)]
                let _ = GroupWebRtcManager.shared.sendControlBroadcast(innerJson: controlJson)
                
                
                guard
                    let groupMembers = self.viewModel.groupDetailBody?.groupmembers,
                    let groupId = self.groupId,
                    !groupMembers.isEmpty
                else { return }
                
                let offlinePeers = GroupWebRtcManager.shared.newGetOfflinePeers(
                    allMembers: groupMembers,
                    myUserId: self.myUserId
                )
                
                let pushMsg = "You have a new message in the \(self.groupName ?? "group")."
                let userIds = offlinePeers.map({"\($0.userID ?? 0)" }).joined(separator: ",")
                self.viewModel.sendGroupPushAPI(userIds: userIds, groupId: String(groupId), message: pushMsg)
                
            }
           
        case .failure(let error):
            print("handleMailBoxStoreState error---",error.localizedDescription)
            self.hideLoadingIndicator()
        default:
            self.hideLoadingIndicator()
            break
        }
    }
    
    private func handleMailBoxListState(_ state: AppState<ListMailboxModel>) {
        switch state {
        case .success(let response):
            self.hideLoadingIndicator()
            let resp = response?.items?.sorted { $0.createdAt ?? "" < $1.createdAt ?? "" }
            self.handleIncomingMailBox(mailboxItem: resp)
            print("MailBoxList count---",resp?.count ?? 0)
        default: break
        }
    }
    
    private func scrollToBottom() {
        guard !self.messageEntity.isEmpty else { return }
        let indexPath = IndexPath(row: self.messageEntity.count - 1, section: 0)
        groupChatTV.scrollToRow(at: indexPath, at: .bottom, animated: true)
    }
    
    private func setNoDataMsg(count: Int) {
        if count == 0 {
            groupChatTV.setNoDataMessage(NSLocalizedString("No message found", comment: ""), txtColor: .white)
        } else {
            groupChatTV.backgroundView = nil
        }
    }
    
    private func handlePinMsgView(count: Int) {
        self.pinMsgVw.isHidden = count == 0
        self.pinPgVw.isHidden = count == 1
        self.pinPgVw.numberOfPages = count
    }
    
     func cleanupConnections() {
        print("Cleaning up WebRTC connections...")
        GroupWebRtcManager.shared.closeAll()
        SocketIOManager.sharedInstance.leaveGroupEmitter(groupId: String(self.groupId ?? 0))
        // Clear cancellables
        self.cancellables.forEach({$0.cancel()})
        
        // Remove socket listeners
        SocketIOManager.sharedInstance.socket.off(socketListeners.groupMembers.instance)
        SocketIOManager.sharedInstance.socket.off(socketListeners.memberJoined.instance)
        SocketIOManager.sharedInstance.socket.off(socketListeners.memberLeft.instance)
        SocketIOManager.sharedInstance.socket.off(socketListeners.receiveGroupOffer.instance)
        SocketIOManager.sharedInstance.socket.off(socketListeners.receiveGroupAnswer.instance)
        SocketIOManager.sharedInstance.socket.off(socketListeners.receiveGroupCandidate.instance)
         NotificationCenter.default.removeObserver(self, name: Notification.Name("WebRTCGroupChatPush"), object: nil)
    }
    
    private func prepareSendMsgSound() {
        guard let url = Bundle.main.url(forResource: "message", withExtension: "wav") else {
            print("Sound file not found")
            return
        }
        
        do {
            messagePlayer = try AVAudioPlayer(contentsOf: url)
            messagePlayer?.prepareToPlay()
        } catch { // Fallback: SystemSoundID
            print("AVAudioPlayer failed: \(error). Falling back to SystemSoundID.")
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
    
    func startJoinButtonRipple() {
        stopJoinButtonRipple()

        guard let superview = joinCallBtn.superview else { return }

        // Convert button frame to main view coordinates
        let frameInView = superview.convert(joinCallBtn.frame, to: view)

        // Slightly bigger than button for glow effect
        let inset: CGFloat = -6
        let rippleFrame = frameInView.insetBy(dx: inset, dy: inset)

        let ripple = CAShapeLayer()
        ripple.frame = rippleFrame

        // MATCH BUTTON SHAPE
        ripple.path = UIBezierPath( roundedRect: ripple.bounds,cornerRadius: ripple.bounds.height / 2).cgPath

        ripple.fillColor = AppColors.yellowNew.value.withAlphaComponent(0.7).cgColor
        ripple.opacity = 0

        let scale = CABasicAnimation(keyPath: "transform.scale")
        scale.fromValue = 0.95
        scale.toValue = 1.15

        let opacity = CABasicAnimation(keyPath: "opacity")
        opacity.fromValue = 0.45
        opacity.toValue = 0.0

        let group = CAAnimationGroup()
        group.animations = [scale, opacity]
        group.duration = 1.2
        group.repeatCount = .infinity
        group.timingFunction = CAMediaTimingFunction(name: .easeOut)
        group.beginTime = CACurrentMediaTime()
        group.timeOffset = 0.4

        ripple.add(group, forKey: "ripple")

        view.layer.insertSublayer(ripple, below: joinCallBtn.layer)
        rippleLayer = ripple
    }

    func stopJoinButtonRipple() {
        rippleLayer?.removeAllAnimations()
        rippleLayer?.removeFromSuperlayer()
        rippleLayer = nil
    }

    
    private func getGroupInfo() {
        if let groupID = self.groupId {
            self.viewModel.getGroupDetails(groupId: groupID)
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }

     func getMailBoxList() {
        guard let groupId = self.groupId, groupId != 0 else { return }
        let recipientPK = GroupWebRtcManager.shared.deriveRecipientPkBase64(
            userId: self.myUserId,
            groupId: String(groupId)
        )
        let newReceipt = recipientPK.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? recipientPK
        self.mailBoxVM.getMailBoxItems(recipientPK: newReceipt)
    }
    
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
            print("Socket already connected")
            self.hideLoadingIndicator()
            self.initWebRtcManager()
            SocketIOManager.sharedInstance.joinGroupEmitter(groupId: String(self.groupId ?? 0))
            
            
        } else {
            SocketIOManager.sharedInstance.connectMySocket()
            print("Try to connect socket ")
        }
    }
    
    
    private func setUpSocketListeners() {
        self.connectUserListener()
        self.groupMemberListener()
        self.memberJoinedListener()
        self.memberLeftListener()
        self.receiveGroupOfferListener()
        self.receiveGroupAnswerListener()
        self.receiveGroupCandidateListener()
    }
    
    private func groupMemberListener() {
        SocketIOManager.sharedInstance.groupMembersListener { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let response) :
                guard let groupID = response.groupId, groupID == String(self.groupId ?? 0) else { return }
                
                if let members = response.members {
                    self.handleGroupMembers(members: members)
                }
                
            case .failure(let error):
                print("groupMemberListener error---", error.localizedDescription)
            }
        }
    }
    
    private func memberJoinedListener() {
        SocketIOManager.sharedInstance.memberJoinedListener { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let response):
                guard let groupID = response.groupId, groupID == String(self.groupId ?? 0) else { return }
                self.handleMemberJoined(userId: response.userId ?? "", deviceId: response.deviceId ?? "")
            case .failure(let error):
                print("memberJoinedListener error---", error.localizedDescription)
            }
        }
    }
    
    private func memberLeftListener() {
        SocketIOManager.sharedInstance.memberLeftListener { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let response):
                guard let groupID = response.groupId, groupID == String(self.groupId ?? 0) else { return }
                self.handleMemberLeft(userId: response.userId ?? "", deviceId: response.deviceId ?? "")
            case .failure(let error):
                print("memberLeftListener error---", error.localizedDescription)
            }
        }
    }
    
    private func receiveGroupOfferListener() {
        SocketIOManager.sharedInstance.receiveGroupOfferListener { [weak self] result in
            guard let self = self else { return }
            switch  result {
            case .success(let response):
                guard let groupID = response.groupId, groupID == String(self.groupId ?? 0) else { return }
                
                guard let toUserId = response.toUserId, toUserId == myUserId else { return }
                if let toDeviceId = response.toDeviceId, !toDeviceId.isEmpty, toDeviceId != myDeviceId {
                    return
                }
                
                self.handleIncomingOffer(response)
                
            case .failure(let error):
                print("receiveGroupOfferListener error---", error.localizedDescription)
            
            }
        }
    }
    
    
    private func receiveGroupAnswerListener() {
        SocketIOManager.sharedInstance.receiveGroupAnswerListener { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let response):
                guard let groupID = response.groupId, groupID == String(self.groupId ?? 0) else { return }
                guard let toUserId = response.toUserId, toUserId == myUserId else { return }
                
                if let toDeviceId = response.toDeviceId, !toDeviceId.isEmpty, toDeviceId != myDeviceId {
                    return
                }
                self.handleIncomingAnswer(response)
                
            case .failure(let error):
                print("receiveGroupAnswerListener error---", error.localizedDescription)
            }
        }
    }
    
    private func receiveGroupCandidateListener() {
        SocketIOManager.sharedInstance.receiveGroupCandidateListener { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let response):
                guard let groupID = response.groupId, groupID == String(self.groupId ?? 0) else { return }
                guard let toUserId = response.toUserId, toUserId == myUserId else { return }
                if let toDeviceId = response.toDeviceId, !toDeviceId.isEmpty, toDeviceId != myDeviceId {
                    return
                }
                self.handleIncomingCandidate(response)
                
            case .failure(let error):
                print("receiveGroupCandidateListener error---", error.localizedDescription)
            }
        }
    }
    
    private func handleIncomingCandidate(_ response: ReceiveGroupCandidateResponse) {
        
        let fromUserId = response.fromUserId ?? ""
        let fromDeviceId = response.fromDeviceId ?? ""
           
        guard let sdpMid = response.sdpMid, let sdpMLineIndex = response.sdpMLineIndex, let sdp = response.sdp else { return }
           
        let candidate = RTCIceCandidate(sdp: sdp, sdpMLineIndex: Int32(sdpMLineIndex), sdpMid: sdpMid)
        GroupWebRtcManager.shared.addIceCandidate(targetUserId: fromUserId, targetDeviceId: fromDeviceId, candidate: candidate)
        
    }
    
    private func handleIncomingAnswer(_ response: ReceiveGroupAnswerResponse) {
        let fromUserId = response.fromUserId ?? ""
        let fromDeviceId = response.fromDeviceId ?? ""
        let sdp = response.sdp ?? ""
        
        GroupWebRtcManager.shared.setRemoteDescription(targetUserId: fromUserId, targetDeviceId: fromDeviceId, sdp: sdp, type: "answer")
    }
    
    private func handleIncomingOffer(_ response: ReceiveGroupOfferResponse) {
        let fromUserId = response.fromUserId ?? ""
        let fromDeviceId = response.fromDeviceId ?? ""
        let sdp = response.sdp ?? ""
         
        if !GroupWebRtcManager.shared.hasPeer(targetUserId: fromUserId, targetDeviceId: fromDeviceId) {
            GroupWebRtcManager.shared.createPeerConnection(targetUserId: fromUserId, targetDeviceId: fromDeviceId, isInitiator: false)
         }
        GroupWebRtcManager.shared.setRemoteDescription(targetUserId: fromUserId, targetDeviceId: fromDeviceId, sdp: sdp, type: "offer")
    }
    
    private func handleMemberLeft(userId: String, deviceId: String) {
        GroupWebRtcManager.shared.closePeer(targetUserId: userId, targetDeviceId: deviceId)
    }
    
    private func handleMemberJoined(userId: String, deviceId: String) {
        guard !userId.isEmpty, !deviceId.isEmpty else { return }
        if userId == myUserId && deviceId == myDeviceId { return }
        
        let iAmInitiator = GroupWebRtcManager.shared.isInitiatorForPair(myUserId: myUserId, myDeviceId: myDeviceId, otherUserId: userId, otherDeviceId: deviceId)
        if !GroupWebRtcManager.shared.hasPeer(targetUserId: userId, targetDeviceId: deviceId) {
            GroupWebRtcManager.shared.createPeerConnection(targetUserId: userId, targetDeviceId: deviceId, isInitiator: iAmInitiator)
        } else {
            GroupWebRtcManager.shared.closePeer(targetUserId: userId, targetDeviceId: deviceId)
            GroupWebRtcManager.shared.createPeerConnection(targetUserId: userId, targetDeviceId: deviceId, isInitiator: iAmInitiator)
        }
    }
    
    private func handleGroupMembers(members: [GroupChatMember]) {
        guard !members.isEmpty else { return }
        
        for m in members {
            let userId = m.userId ?? ""
            let deviceId = m.deviceId ?? ""
            if userId == myUserId && deviceId == myDeviceId { continue }
            
            let iAmInitiator = GroupWebRtcManager.shared.isInitiatorForPair(myUserId: myUserId, myDeviceId: myDeviceId, otherUserId: userId, otherDeviceId: deviceId)
            
            
            if !GroupWebRtcManager.shared.hasPeer(targetUserId: userId, targetDeviceId: deviceId) {
                GroupWebRtcManager.shared.createPeerConnection(targetUserId: userId, targetDeviceId: deviceId, isInitiator: iAmInitiator)
            }
        }
    }
    
    private func connectUserListener() {
        SocketIOManager.sharedInstance.connect_user_listen { [weak self] in
            guard let self = self else { return }
            self.hideLoadingIndicator()
            self.initWebRtcManager()
            SocketIOManager.sharedInstance.joinGroupEmitter(groupId: String(self.groupId ?? 0))
        }
    }
    
    private func handleGroupInfoState(_ state: AppState<GroupInfoModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.showLoadingIndicator(loadingText: "Preparing message")
        case .success:
            print("Group Info fetch success ---")
            self.hideLoadingIndicator()
            self.showOptionButtons()
            self.handleGroupInfo()
            self.showCallOptionButtons()
        case .failure(let error):
            print("handle Grou pInfo State error---",error.localizedDescription)
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default: break
            
        }
    }
     
    private func handleGroupInfo() {
        guard let info = self.viewModel.groupDetailBody else { return }
        let isAdmin = info.isAdmin == 1
        self.sendCoinBtn.isHidden = isAdmin
       
        // Handle who can send messages
        let canSendMessage = isAdmin || info.sendMessage == 1
        self.sendMsgVw.isHidden = !canSendMessage
        self.onlyAdminMsgVw.isHidden = canSendMessage

        // Handle who can send media
        let canSendMedia = isAdmin || info.sendMedia == 1
        self.btnCamera.isHidden = !canSendMedia
        self.btnMic.isHidden = !canSendMedia

        // Handle active call
        self.handleActiveCallView()
        
        self.messageIntervalMillis = info.messageInterval ?? 0
        
        // Handle temporary message auto-deletion
        if let tempType = info.temporaryMessage, tempType != 3 {
            self.handleTempMessage(tempMsgType: tempType)
        } else {
            self.loadGroupMessages()
        }
        
    }

    func handleActiveCallView() {
        guard let info = viewModel.groupDetailBody, info.isCallActive == true,
              let _ = info.roomId, let _ = info.callId, let callType = info.callType else {
            
            activeCallVw.isHidden = true
            stopJoinButtonRipple()
            
            AppCallManager.shared.$activeCall
                .receive(on: DispatchQueue.main)
                .sink { [weak self] callType in
                    
                    let isActive = callType != .none
                    
                    self?.btnCallingOption.isUserInteractionEnabled = !isActive
                    self?.btnCallingOption.alpha = isActive ? 0.5 : 1
                }.store(in: &cancellables)
            
            return
        }
        
        btnCallingOption.isUserInteractionEnabled = false
        btnCallingOption.alpha = 0.5
        activeCallVw.isHidden = false
        callTypeIconVw.image = callType == "video" ? UIImage(named: "video-02") : UIImage(named: "call-02 1")
        
        callTypeLbl.text = "\(callType.capitalized) call"
        
        view.layoutIfNeeded()
        DispatchQueue.main.async {
            self.startJoinButtonRipple()
        }
    }

    
    
    func intervalSeconds(for status: Int) -> Int64 {
        switch status {
        case 1: return 10
        case 2: return 30
        case 3: return 60
        case 4: return 5 * 60
        case 5: return 15 * 60
        case 6: return 60 * 60
        default: return 0
        }
    }

    
    func lastMyMessageTime(myId: String) -> Int64? {
        return messageEntity
            .filter { $0.senderId == myId }
            .sorted(by: { $0.timestamp > $1.timestamp })
            .first?
            .timestamp
    }

    
    func canSendMessage(myId: String, intervalStatus: Int) -> (allowed: Bool, waitTime: Int64) {

        let requiredInterval = intervalSeconds(for: intervalStatus)
        guard requiredInterval > 0 else { return (true, 0) }

        guard let lastTime = lastMyMessageTime(myId: myId) else {
            return (true, 0)
        }

        let current = Int64(Date().timeIntervalSince1970)
        let diff = current - lastTime

        if diff >= requiredInterval {
            return (true, 0)
        }

        return (false, requiredInterval - diff)
    }

    
    private func handleTempMessage(tempMsgType: Int?) {
        guard let tempType = tempMsgType, let groupId = self.groupId else { return }
        
        let deleteAfterMillis: Int64
        switch tempType {
        case 0:
            deleteAfterMillis = 24 * 60 * 60 * 1000  // 1 day
        case 1:
            deleteAfterMillis = 7 * 24 * 60 * 60 * 1000  // 7 days
        case 2:
            deleteAfterMillis = 90 * 24 * 60 * 60 * 1000  // 90 days
        case 3:
            deleteAfterMillis = 0  // Disabled
        default:
            deleteAfterMillis = 0
        }

        guard deleteAfterMillis > 0 else {
            print("Auto-delete disabled for this group")
            return
        }

        DispatchQueue.global(qos: .background).async {
            let cutoffTime = Int64(Date().timeIntervalSince1970) - (deleteAfterMillis / 1000)
            CoreDataHelper.shared.deleteGroupMessagesOlderThan(groupId: String(groupId), cutoffTime: cutoffTime)
            
            DispatchQueue.main.async {
                self.loadGroupMessages()
            }
        }
    }

    
    private func setupGestures() {
        
        let gestureLblName = UITapGestureRecognizer(target: self, action: #selector(lblNameTapped(_:)))
        self.groupNameLbl.addGestureRecognizer(gestureLblName)
        
        let gestureProfilePic = UITapGestureRecognizer(target: self, action: #selector(profileImgTapped(_:)))
        self.groupImgVw.addGestureRecognizer(gestureProfilePic)
    }

    private func sendIGSC(adminInfo: GroupMember?) {
        if adminInfo?.userID == Store.userDetails?.id || adminInfo?.userID == 0 {
            return
        }
        
        self.walletViewModel.getWalletAddressOther(userID: "\(adminInfo?.userID ?? 0)", showLoader: true) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let response):
                DispatchQueue.main.async {
                    
                    let obj = HomeListModelBody(userID: (adminInfo?.userID ?? 0), username: (adminInfo?.username ?? ""), userImage: (adminInfo?.userImage ?? ""))
                    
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

extension GroupChatVC {
    
    private func keyboardHandling() {
        IQKeyboardManager.shared.disabledToolbarClasses.append(GroupChatVC.self)
        IQKeyboardManager.shared.disabledDistanceHandlingClasses.append(GroupChatVC.self)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @objc func keyboardWillHide(notification: NSNotification) {
        self.msgBottomConstraint.constant = 0
    }
    
    @objc func keyboardWillShow(notification: NSNotification) {
        
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            self.msgBottomConstraint.constant = (keyboardSize.height - self.view.safeAreaInsets.bottom)
            self.scrollToBottom()
            self.view.layoutIfNeeded()
            self.view.setNeedsLayout()
        }
    }
    
}
    
    
    

extension GroupChatVC: GroupWebRtcManager.MessageSendCallback {
    func onMessageSent(_ info: String) {
        print("GroupChatACK → \(info)")
    }
    
    func onMessageFailed(_ json: String, reason: String) {
        print("Failed: \(reason) → \(json)")
        DispatchQueue.main.async {
            CommonUtilities.shared.showAlert(message: "Failed: \(reason)")
        }
    }
    
    private func initWebRtcManager() {
        GroupWebRtcManager.shared.initFactory(
            groupId: String(self.groupId ?? 0),
            myUserId: myUserId,
            myDeviceId: myDeviceId,
            onOffer: { targetUserId, targetDeviceId, sdp in
                SocketIOManager.sharedInstance.sendOfferToGroupEmitter(groupId: String(self.groupId ?? 0), targetUserId: targetUserId, targetDeviceId: targetDeviceId, offer: sdp)
                
            },
            onAnswer: { targetUserId, targetDeviceId, sdp in
                SocketIOManager.sharedInstance.sendAnswerToGroupEmitter(groupId: String(self.groupId ?? 0), targetUserId: targetUserId, targetDeviceId: targetDeviceId, answer: sdp)
               
            },
            onIce: { targetUserId, targetDeviceId, candidate in
                SocketIOManager.sharedInstance.sendIceToGroupEmitter(groupId: String(self.groupId ?? 0), targetUserId: targetUserId, targetDeviceId: targetDeviceId, candidate: candidate)
                
            },
            onMessage: { peerKey, json in
                DispatchQueue.main.async {
                    
                    if let command = json["command"] as? String, command != "" {
                        self.handleGroupCommand(with: json) // Handle incoming group command
                    } else if let model = GroupChatMessageModel.from(dict: json) {
                        self.saveGroupMessage(with: model) // Handle incoming group text message
                    } else {
                        print("Failed to parse onMessage response")
                    }
                }
            }
        )
        
        GroupWebRtcManager.shared.messageCallback = self
        
        //  Handle received files
        GroupWebRtcManager.shared.onFileReceivedCallback = { [weak self] messageId, replyToId, bytes, messageType, extensionStr, fromUserId, toUserId, senderName, senderImage in
            guard let self = self else { return }
            print("FileReceived with type",messageType)
            self.handleReceivedFile(groupID: String(self.groupId ?? 0), messageId: messageId, replyToId: replyToId ?? "", data: bytes, messageType: messageType, senderId: fromUserId, senderName: senderName, senderImage: senderImage)
         }
    }

}

extension GroupChatMessageModel {
    static func from(dict: [String: Any]) -> GroupChatMessageModel? {
        guard
            let id = dict["id"] as? String,
            let groupId = dict["groupId"] as? String,
            let senderId = dict["senderId"] as? String,
            let senderName = dict["senderName"] as? String,
            let senderImage = dict["senderImage"] as? String,
            let messageType = dict["messageType"] as? Int,
            let message = dict["message"] as? String,
            let deliveryStatus = dict["deliveryStatus"] as? Int,
            let isFromCurrentUser = dict["isFromCurrentUser"] as? Bool,
            let replyToId = dict["replyToId"] as? String
        else {
            print("Missing or invalid field in JSON:", dict)
            return nil
        }
        let timeStamp = Int64(Date().timeIntervalSince1970)
        let model = GroupChatMessageModel(id: id, groupId: groupId, senderId: senderId,senderName: senderName, senderImage: senderImage, receiverId: "0", messageType: messageType, message: message, timestamp: timeStamp, deliveryStatus: deliveryStatus, isFromCurrentUser: isFromCurrentUser, replyToId: replyToId)
        
        return model
    }
}
