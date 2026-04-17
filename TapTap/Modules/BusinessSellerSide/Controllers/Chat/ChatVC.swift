//
//  ChatVC.swift
//  TapTap
//
//  Created by cql136 on 16/08/22.

import UIKit
import IQKeyboardManagerSwift
import AVFAudio
import AVFoundation
import AVKit
import MBProgressHUD
import MobileCoreServices
import UniformTypeIdentifiers
import SKPhotoBrowser
import SafariServices
import GrowingTextView
import EmojisReactionKit
import MCEmojiPicker
import AgoraRtmKit
import WebRTC

var isChatActive = false

class ChatVC: UIViewController, AVAudioRecorderDelegate, SFSafariViewControllerDelegate {
    
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        controller.dismiss(animated: true)
    }
    
    //MARK: - OUTLETS
    @IBOutlet weak var cameraButton: UIButton!
    @IBOutlet weak var btnOptions: UIButton!
    @IBOutlet weak var btnAdvanceSearch: UIButton!
    @IBOutlet weak var chatTableView: UITableView!
    @IBOutlet weak var bottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var msgTextField: GrowingTextView!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var btnBack: UIButton!
    @IBOutlet weak var backViewSearch: UIView!
    @IBOutlet weak var btnSearchCancel: UIButton!
    @IBOutlet weak var searchConstraint: NSLayoutConstraint!
    @IBOutlet weak var searchTF : UITextField!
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
    @IBOutlet weak var typingStatusLbl: UILabel!
    @IBOutlet weak var btnSendIGSC: UIButton!
    
    //MARK: - VARIABLES
    private var reactionPreview: ReactionPreviewView?
    private var listChatData: [GetMessageModelElement]?
    private var filterListChatData: [GetMessageModelElement]?
    private var walletViewModel = WalletViewModel()
    private var viewModel = ChatViewModel()
    var userIdChat = Int()
    var userName = String()
    var userImage = String()
    var isTranslationOn = false
    var recordingSession: AVAudioSession!
    var audioRecorder: AVAudioRecorder!
    var currentVideo : URL?
    var player: AVAudioPlayer!
    var selectedIndex: Int = -1
    var replyIndex = -1
    var isMsgEdit = false
    var mediaInfo: ImageStructInfo?
    var thumbnailInfo: ImageStructInfo?
    var photoBrowser = SKPhotoBrowser()
    var currentPage = 1
    var totalPage = 1
    var isLoading = false
    var playerViewController: AVPlayerViewController?
    var audioPlayer: AVAudioPlayer?
    var timer: Timer?
    var startTime: Date?
    var currentPlayingIndex: Int?
    var shouldSendAudio: Bool = false
    var isBlockByMe: Int?
    var isBlockByOther: Int?
    var typingTimer: Timer?
    var isTyping = false
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        setupAudioObservers()
        keyboardHandling()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        isChatActive = true
        managePlayer()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.view.endEditing(true)
        reactionPreview?.removeFromSuperview()
        MusicPlayerManager.shared.stopMusic()
        isChatActive = false
    }
    
    override func viewWillAppear(_ animated: Bool) {
        updateCallButtonState()
    }
    
    private func updateCallButtonState() {
        btnCallingOption.isUserInteractionEnabled = !RTMServices.shared.isInCall
    }

    @objc func videoCallStatus(notification: Notification) {
        if let data = notification.object as? [String:Any] {
            if let result = data["videoCallStatus"] as? Bool {
                btnCallingOption.isUserInteractionEnabled = result == true ? false : true
                if result == false {
                    SocketIOManager.sharedInstance.changeCallStatusEmitter()
                }
            }
        }
    }
    
    
    deinit {
        // Remove observer when the view controller is deallocated
        NotificationCenter.default.removeObserver(self, name: .audioPlayerDidFinishPlaying, object: nil)
        NotificationCenter.default.removeObserver(self, name: .handleAudioPlayerDidStartedPlaying, object: nil)
        NotificationCenter.default.removeObserver(self)
    }
    
    private func showCallOptionButtons() {
        
        let voiceCall = UIAction(title: NSLocalizedString("Voice Call", comment: ""), image: UIImage(named: "call-02 1"), handler: {  [weak self] (_) in
            guard let self = self, checkIsBlockedStatus() == false else { return }
            if RTMServices.shared.isRtmLogin {
                self.requestAudioCall()
            } else {
                RTMServices.shared.getRtmToken { [weak self] token in
                    guard let self = self else { return }
                    RTMServices.shared.loginRTM(token: token ?? "") { isLogin in
                        self.requestAudioCall()
                    }
                }
            }
            
        })
        
        let videoCall =  UIAction(title: NSLocalizedString("Video Call", comment: ""), image: UIImage(named: "video-02"),  handler: { [weak self] (_) in
            guard let self = self, checkIsBlockedStatus() == false else { return }
            if RTMServices.shared.isRtmLogin {
                self.requestVideoCall()
            } else {
                RTMServices.shared.getRtmToken { [weak self] token in
                    guard let self = self else { return }
                    RTMServices.shared.loginRTM(token: token ?? "") { isLogin in
                        self.requestVideoCall()
                    }
                }
            }
        })
        
        let menu = UIMenu(title: "", image: nil, identifier: nil, options: [], children: [voiceCall,videoCall])
        btnCallingOption.menu = menu
        btnCallingOption.showsMenuAsPrimaryAction = true
    }
    
    
    private func showMenuButtons() {
        
        var menuItems: [UIAction] {
            return [
                UIAction(title: NSLocalizedString("Clear chat", comment: ""), image: UIImage(systemName: "trash"), handler: { (_) in
                    CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString(RegexMessage.clearChat.rawValue, comment: "")) { yss in
                        SocketIOManager.sharedInstance.clearChat(user2Id: self.userIdChat)
                    } CancelMove: { noo in
                        print("no tapped")
                    }
                }),
                UIAction(title: NSLocalizedString("Advance search", comment: ""), image: UIImage(systemName: "magnifyingglass"),  handler: { (_) in
//                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "AdvanceSearchVC") as! AdvanceSearchVC
//                    vc.user2Id = self.userIdChat
//                    self.navigationController?.pushViewController(vc, animated: true)
                }),
                UIAction(title: self.isBlockByMe == 0 ? NSLocalizedString("Block User", comment: "") : NSLocalizedString("Unblock User", comment: ""), image: UIImage(systemName:  self.isBlockByMe == 0 ?  "person.crop.circle.fill.badge.xmark" : "person.crop.circle.fill.badge.checkmark"),  handler: { (_) in
                    self.blockUserAlert()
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
    
    //MARK: - ACTION
    @IBAction func didTapSendAudio(_ sender: UIButton) {
        managePlayer()
        shouldSendAudio = true
        stopRecording()
    }
    
    @IBAction func didTapDismissAudio(_ sender: UIButton) {
        managePlayer()
        shouldSendAudio = false
        stopRecording()
    }
    
    @IBAction func didTapSendIGSC(_ sender: UIButton) {
        sendIGSC(userID: self.userIdChat)
    }
    
    
    @IBAction func didTapMicButton(_ sender: UIButton) {
        if !checkIsBlockedStatus() {
            managePlayer()
            if isLastFiveMsgFromMe() {
                CommonUtilities.shared.showAlert(message: NSLocalizedString("You can send upto 5 messages.Please wait for reply",comment: ""))
                return
            } else {
                let session = AVAudioSession.sharedInstance()
                if session.responds(to: #selector(AVAudioSession.requestRecordPermission(_:))){
                    AVAudioSession.sharedInstance().requestRecordPermission({(granted: Bool) -> Void in
                        if granted {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                self.recorderBGview.isHidden = false
                                self.sendMessageBGview.isHidden = true
                                self.startRecording()
                            }
                            if let gifPath = Bundle.main.path(forResource: "audiogif", ofType: "gif") {
                                let gifUrl = URL(fileURLWithPath: gifPath)
                                self.animatedGifImageView.sd_setImage(with: gifUrl)
                            }
                        } else {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                self.openAlert()
                            }
                        }
                    })
                }
            }
        }
    }
    
    
    @IBAction func btnSearchCancelAction(_ sender: UIButton) {
        managePlayer()
        btnAdvanceSearch.isSelected = false
        searchTF.text = ""
        searchTF.resignFirstResponder()
        self.textViewDidChange(self.msgTextField)
        showHiddenView(view: self.backViewSearch, hidden: true)
        searchConstraint.constant = 0
        handleSearchTextChange(searchTF.text ?? "")
    }
    
    @IBAction func btnShareAndEarn(_ sender: UIButton) {
        managePlayer()
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "ShareProductListVC") as! ShareProductListVC
        vc.accessibilityHint = "chat"
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnEdit(_ sender: UIButton) {
        managePlayer()
        showMenuButtons()
        btnOptions.sendActions(for: .primaryActionTriggered)
    }
    
    fileprivate func requestAudioCall() {
        
        if !checkIsBlockedStatus(){
            managePlayer()
            showHiddenView(view: self.replyVw, hidden: true)
            self.selectedIndex = -1
            self.replyIndex = -1
            self.chatTableView.reloadData()
            self.msgTextField.resignFirstResponder()
            let session = AVAudioSession.sharedInstance()
            if session.responds(to: #selector(AVAudioSession.requestRecordPermission(_:))) {
                AVAudioSession.sharedInstance().requestRecordPermission({ (granted: Bool) -> Void in
                    if granted {
                        if Reachability.isConnectedToNetwork() {
                            DispatchQueue.main.async {
                                MBProgressHUD.showAdded(to: self.view, animated: true)
                            }
                            
                            if SocketIOManager.sharedInstance.isConnected() {
                                SocketIOManager.sharedInstance.callToUserEmitter(user2Id: self.userIdChat, callType: 1)
                            } else {
                                SocketIOManager.sharedInstance.connectMySocket()
                                DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                                    SocketIOManager.sharedInstance.callToUserEmitter(user2Id: self.userIdChat, callType: 1)
                                }
                            }
                        } else {
                            CommonUtilities.shared.showAlert(message: NSLocalizedString(noInternetConnection, comment: ""))
                        }
                    } else {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            self.openAlert()
                        }
                    }
                })
            }
        }
    }
    
    fileprivate func requestVideoCall() {
        if !checkIsBlockedStatus(){
            managePlayer()
            showHiddenView(view: self.replyVw, hidden: true)
            self.selectedIndex = -1
            self.replyIndex = -1
            self.chatTableView.reloadData()
            self.msgTextField.resignFirstResponder()
            searchTF.text = ""
            if Reachability.isConnectedToNetwork() {
                DispatchQueue.main.async {
                    MBProgressHUD.showAdded(to: self.view, animated: true)
                }
                if SocketIOManager.sharedInstance.isConnected() {
                    SocketIOManager.sharedInstance.callToUserEmitter(user2Id: self.userIdChat, callType: 2)
                    
                } else {
                    SocketIOManager.sharedInstance.connectMySocket()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                        SocketIOManager.sharedInstance.callToUserEmitter(user2Id: self.userIdChat, callType: 2)
                    }
                }
            } else {
                CommonUtilities.shared.showAlert(message: NSLocalizedString(noInternetConnection, comment: ""))
            }
        }
    }
    
    @IBAction func btnChatAction(_ sender:UIButton) {
        if !checkIsBlockedStatus(){
            managePlayer()
            
            if Reachability.isConnectedToNetwork() {
                let string = self.msgTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
                if isLastFiveMsgFromMe() {
                    CommonUtilities.shared.showAlert(message: NSLocalizedString( "You can send upto 5 messages.Please wait for reply",comment: ""))
                    msgTextField.resignFirstResponder()
                    showHiddenView(view: self.replyVw, hidden: true)
                    replyIndex = -1
                    selectedIndex = -1
                    self.chatTableView.reloadData()
                    self.msgTextField.text = ""
                    self.isMsgEdit = false
                    self.textViewDidChange(self.msgTextField)
                    
                }else {
                    if string != "" {
                        var reciverID = [String]()
                        reciverID.append(String(self.userIdChat))
                        if isMsgEdit { // MARK: Edit text message
                            if let msgId = listChatData?[self.selectedIndex].id {
                                SocketIOManager.sharedInstance.editMsgEmit(msgId: msgId, message: string ?? "")
                            }
                        } else if self.replyIndex == -1 { // MARK: Send normal link url message
                            var urlString = (string ?? "")
                            
                            if !urlString.lowercased().hasPrefix("http://") && !urlString.lowercased().hasPrefix("https://") {
                                urlString = "https://" + urlString
                            }
                            
                            let urlRegex = #"^(https?://)?([a-z0-9-]+\.)*[a-z0-9-]+\.[a-z]{2,}(/.*)?$"#
                            let isValidURL = NSPredicate(format: "SELF MATCHES %@", urlRegex).evaluate(with: urlString)
                            
                            if isValidURL, let url = URL(string: urlString), UIApplication.shared.canOpenURL(url) {
                                SocketIOManager.sharedInstance.send_message_emitter(user2Id:reciverID, messageType: 6, message: urlString, isForword: 0, quoteMsgId: 0)
                                
                            } else { // MARK: Normal text message
                                SocketIOManager.sharedInstance.send_message_emitter(user2Id:reciverID, messageType: 0, message: string ?? "", isForword: 0, quoteMsgId: 0)
                                
                                
                            }
                        }  else { // MARK: Reply text message
                            if let msgId = listChatData?[replyIndex].id {
                                SocketIOManager.sharedInstance.send_message_emitter(user2Id:reciverID, messageType: 0, message: string ?? "", isForword: 0, quoteMsgId: msgId,thumbnail: listChatData?[replyIndex].thumbnail)
                                
                            }
                        }
                        
                        showHiddenView(view: self.replyVw, hidden: true)
                        replyIndex = -1
                        if !isMsgEdit { // to edit msg object with new
                            selectedIndex = -1
                        }
                        self.chatTableView.reloadData()
                        self.msgTextField.text = ""
                        self.isMsgEdit = false
                        self.textViewDidChange(self.msgTextField)
                    } else {
                        CommonUtilities.shared.showAlert(message:NSLocalizedString(RegexMessage.emptyMsg.rawValue, comment: ""))
                    }
                }
            } else {
                CommonUtilities.shared.showAlert(message: NSLocalizedString(noInternetConnection, comment: ""))
            }
        }
    }
    
    @IBAction func btnAdvanceSearchActino(_ sender: UIButton) {
        if !checkIsBlockedStatus(){
            managePlayer()
            sender.isSelected = !sender.isSelected
            if sender.isSelected {
                searchConstraint.constant = 36
                showHiddenView(view: self.backViewSearch, hidden: false)
                searchTF.becomeFirstResponder()
            } else {
                showHiddenView(view: self.backViewSearch, hidden: true)
                searchConstraint.constant = 0
                searchTF.resignFirstResponder()
            }
        }
    }
    @IBAction func btnBack(_ sender: UIButton) {
        managePlayer()
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnRemoveReplyVw(_ sender: UIButton) {
        managePlayer()
        showHiddenView(view: self.replyVw, hidden: true)
        self.selectedIndex = -1
        self.replyIndex = -1
        self.isMsgEdit = false
        self.chatTableView.reloadData()
        self.msgTextField.resignFirstResponder()
        msgTextField.text = ""
    }
    
    
    @IBAction func pickPDFClick(_ sender: Any) {
        if !checkIsBlockedStatus(){
            managePlayer()
            
            showHiddenView(view: self.replyVw, hidden: true)
            self.selectedIndex = -1
            self.replyIndex = -1
            self.isMsgEdit = false
            self.chatTableView.reloadData()
            self.msgTextField.resignFirstResponder()
            msgTextField.text = ""
            textViewDidChange(msgTextField)
            if isLastFiveMsgFromMe() {
                CommonUtilities.shared.showAlert(message: NSLocalizedString("You can send upto 5 messages.Please wait for reply",comment: ""))
                return
            } else {
                let documentPicker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.pdf],asCopy: true)
                documentPicker.delegate = self
                documentPicker.modalPresentationStyle = .formSheet
                self.present(documentPicker, animated: true, completion: nil)
            }
        }
        
    }
    
    @IBAction func imageClick(_ sender:UIButton) {
        if !checkIsBlockedStatus(){
            managePlayer()
            showHiddenView(view: self.replyVw, hidden: true)
            self.selectedIndex = -1
            self.replyIndex = -1
            self.isMsgEdit = false
            self.chatTableView.reloadData()
            self.msgTextField.resignFirstResponder()
            msgTextField.text = ""
            self.textViewDidChange(self.msgTextField)
            if isLastFiveMsgFromMe() {
                CommonUtilities.shared.showAlert(message: NSLocalizedString("You can send upto 5 messages.Please wait for reply",comment: ""))
                return
            } else {
                imagePickerClass(true, false, true).showPicker(self) { image, type, url, mediaType,duration in
                    //  Task {   await image.detectNSFW()  }
                    let date = Int(Date().timeIntervalSince1970)
                    if type == "image" {
                        self.mediaInfo = ImageStructInfo.init(fileName:"Img\(date).jpeg",type:"jpeg",data:image.jpegData(compressionQuality:0.8) ?? Data(),key:"image")
                        if let image = self.mediaInfo {
                            self.viewModel.uplaodChatMediaAPI(image: image,mediaType: 1,thumbnail: ImageStructInfo.init(fileName:"",type:"",data:Data(),key:"")) { data in
                                let image = data.body?.image ?? ""
                                if !image.isBlank{
                                    SocketIOManager.sharedInstance.send_message_emitter(user2Id:[self.userIdChat.description], messageType:1, message:image, isForword: 0, quoteMsgId: 0)
                                }
                            }
                        }
                    } else {
                        do {
                            let mediaUrl = try Data(contentsOf: url)
                            self.mediaInfo = ImageStructInfo.init(fileName:"video\(date).mp4",type:"video/mp4",data:mediaUrl,key:"image")
                            self.thumbnailInfo = ImageStructInfo.init(fileName:"Img\(date).jpeg",type:"jpeg",data:image.jpegData(compressionQuality:0.8) ?? Data(),key:"thumbnail")
                            if let image = self.mediaInfo,let thumnail = self.thumbnailInfo {
                                self.viewModel.uplaodChatMediaAPI(image: image,mediaType: 2,thumbnail: thumnail) { data in
                                    let image = data.body?.image ?? ""
                                    if !image.isBlank {
                                        SocketIOManager.sharedInstance.send_message_emitter(user2Id:[self.userIdChat.description], messageType:7, message:image, isForword: 0, quoteMsgId: 0,thumbnail: data.body?.thumbnail ?? "")
                                    }
                                }
                            }
                        } catch {
                            print("video error",error)
                        }
                    }
                }
            }
        }
    }
}
//MARK: - TABLEVIEW DELEGATE DATASOURCE
extension ChatVC: UITableViewDelegate, UITableViewDataSource {
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if listChatData?.count == 0 {
            chatTableView.setNoDataMessage(NSLocalizedString("No message found", comment: ""), txtColor: .white)
        } else {
            chatTableView.backgroundView = nil
        }
        return listChatData?.count ?? 0
    }
    
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: tableView.frame.size.width, height: 50))
        if isLoading {
            let spinner = UIActivityIndicatorView(style: .medium)
            spinner.startAnimating()
            spinner.frame = CGRect(x: (tableView.bounds.width - 20) / 2, y: 15, width: 20, height: 20)
            view.addSubview(spinner)
        }
        return view
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForHeaderInSection section: Int) -> CGFloat {
        return isLoading ? 50 : 0
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        //quoteMessage != "" -> message is replied
        // 00 -> simple text message
        // 01 -> photo
        // 02 -> pdf doc
        // 03 -> audio
        // 06 -> url message
        // 07 -> video
        // 08 -> comment on post
        // 09 -> reaction on post
        // 10 -> edited message
        // 11 -> comment on story
        // 12 -> reaction on story
        if Store.userDetails?.userID ?? 0 != listChatData?[indexPath.row].userid ?? 0 {
            
            if listChatData?[indexPath.row].quoteMessage != "" {
                let cell = tableView.dequeueReusableCell(withIdentifier: "ChatReceiverTVCReply") as! ChatReceiverTVC
                cell.profileImgURL = self.userImage
                cell.listChatData2 = listChatData?[indexPath.row]
                
                return cell
                
            } else if listChatData?[indexPath.row].msgType == 6 {
                let cell = tableView.dequeueReusableCell(withIdentifier: "ChatReceiverTVC") as! ChatReceiverTVC
                
                cell.profileImgURL = self.userImage
                addSwipeToReplyGesture(view: cell.contentView,replyToOwnMsg: false)
                cell.listChatDataLink = self.listChatData?[indexPath.row]
                return cell
            } else if listChatData?[indexPath.row].msgType == 0 || listChatData?[indexPath.row].msgType == 5 || listChatData?[indexPath.row].msgType == 10 {
                
                let cell = tableView.dequeueReusableCell(withIdentifier: "ChatReceiverTVC") as! ChatReceiverTVC
                
                cell.profileImgURL = self.userImage
                cell.listChatData = self.listChatData?[indexPath.row]
                cell.btnTranslate.tag = indexPath.row
                cell.btnTranslate.addTarget(self, action: #selector(translateMsgBtn(_:)), for: .touchUpInside)
                addSwipeToReplyGesture(view: cell.contentView,replyToOwnMsg: false)
                return cell
                
            } else if listChatData?[indexPath.row].msgType == 8 || listChatData?[indexPath.row].msgType == 11 {
                let cell = tableView.dequeueReusableCell(withIdentifier: "ReceiverReelReplyTVC") as! ReceiverReelReplyTVC
                cell.imageURL = self.userImage
                cell.listingData = listChatData?[indexPath.row]
                cell.btnTranslate.tag = indexPath.row
                cell.btnTranslate.addTarget(self, action: #selector(translateMsgBtn(_:)), for: .touchUpInside)
                return cell
                
            } else if listChatData?[indexPath.row].msgType == 12 {
                let cell = tableView.dequeueReusableCell(withIdentifier: "ReceiverReelReplyTVC") as! ReceiverReelReplyTVC
                cell.imageURL = self.userImage
                cell.reactionStoryListingData = listChatData?[indexPath.row]
                return cell
                
            } else if listChatData?[indexPath.row].msgType == 9 {
                let cell = tableView.dequeueReusableCell(withIdentifier: "ReceiverReelReplyTVC") as! ReceiverReelReplyTVC
                cell.imageURL = self.userImage
                cell.reactionListingData = listChatData?[indexPath.row]
                return cell
                
            } else if listChatData?[indexPath.row].msgType == 1 || listChatData?[indexPath.row].msgType == 7 {
                let cell = tableView.dequeueReusableCell(withIdentifier: "ChatSenderPhotosTVC") as! ChatSenderPhotosTVC
                cell.profileImgURL = self.userImage
                cell.listChatData = listChatData?[indexPath.row]
                addSwipeToReplyGesture(view: cell.contentView,replyToOwnMsg: false)
                return cell
                
            } else if listChatData?[indexPath.row].msgType == 2 {
                let cell = tableView.dequeueReusableCell(withIdentifier: "ChatReceiverTVC") as! ChatReceiverTVC
                cell.profileImgURL = self.userImage
                cell.listChatData1 = listChatData?[indexPath.row]
                addSwipeToReplyGesture(view: cell.contentView,replyToOwnMsg: false)
                return cell
                
            } else if listChatData?[indexPath.row].msgType == 3 {
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "ReceiverAudioTVC") as? ReceiverAudioTVC else {
                    return UITableViewCell()
                }
                
                if let data = listChatData?[indexPath.row] {
                    cell.setUpData(data: data,userImgURL: self.userImage)
                    
                    addSwipeToReplyGesture(view: cell.contentView,replyToOwnMsg: false)
                    cell.playPauseBtn.tag = indexPath.row
                    cell.playPauseBtn.addTarget(self, action: #selector(didTapPlayPause), for: .touchUpInside)
                    
                    DispatchQueue.main.async {
                        if data.isPlaying == true {
                            cell.playPauseBtn.isSelected = true
                            cell.playPauseBtn.setImage(UIImage(systemName: "pause.circle.fill"), for: .normal)
                        } else {
                            cell.playPauseBtn.isSelected = false
                            cell.playPauseBtn.setImage(UIImage(systemName: "play.circle.fill"), for: .normal)
                        }
                    }
                    if data.isLoading == true {
                        cell.showActivityIndicator()
                        
                    } else {
                        cell.hideActivityIndicator()
                    }
                }
                
                return cell
            }
            
        } else {
            if listChatData?[indexPath.row].quoteMessage != "" {
                let cell = tableView.dequeueReusableCell(withIdentifier: "ChatSenderTVCReply") as! ChatSenderTVC
                // cell.replyMsgLbl.delegate = self
                cell.listChatData2 =  listChatData?[indexPath.row]
                return cell
                
            } else if listChatData?[indexPath.row].msgType == 6  {
                let cell = tableView.dequeueReusableCell(withIdentifier: "ChatSenderTVC") as! ChatSenderTVC
                
                //   cell.replyMsgLbl.delegate = self
                cell.listChatDataLink = listChatData?[indexPath.row]
                addSwipeToReplyGesture(view: cell.contentView,replyToOwnMsg: true)
                
                return cell
                
            }
            else if listChatData?[indexPath.row].msgType == 0 || listChatData?[indexPath.row].msgType == 5 || listChatData?[indexPath.row].msgType == 10 {
                
                let cell = tableView.dequeueReusableCell(withIdentifier: "ChatSenderTVC") as! ChatSenderTVC
                // cell.lblText.delegate = self
                cell.listChatData = listChatData?[indexPath.row]
                addSwipeToReplyGesture(view: cell.contentView,replyToOwnMsg: true)
                
                return cell
                
            } else if listChatData?[indexPath.row].msgType == 8 || listChatData?[indexPath.row].msgType == 11 {
                let cell = tableView.dequeueReusableCell(withIdentifier: "SenderReelReplyTVC") as! SenderReelReplyTVC
                cell.listingData = listChatData?[indexPath.row]
                return cell
                
            }else if listChatData?[indexPath.row].msgType == 12 {
                let cell = tableView.dequeueReusableCell(withIdentifier: "SenderReelReplyTVC") as! SenderReelReplyTVC
                cell.reactionStoryListingData = listChatData?[indexPath.row]
                return cell
                
            } else if listChatData?[indexPath.row].msgType ==  9 {
                let cell = tableView.dequeueReusableCell(withIdentifier: "SenderReelReplyTVC") as! SenderReelReplyTVC
                cell.reactionListingData = listChatData?[indexPath.row]
                return cell
                
            } else if listChatData?[indexPath.row].msgType ==  1 || listChatData?[indexPath.row].msgType == 7 {
                
                let cell = tableView.dequeueReusableCell(withIdentifier: "ChatReceiverPhotosTVC") as! ChatReceiverPhotosTVC
                cell.listChatData = listChatData?[indexPath.row]
                addSwipeToReplyGesture(view: cell.contentView,replyToOwnMsg: true)
                return cell
                
            } else if listChatData?[indexPath.row].msgType == 2 {
                let cell = tableView.dequeueReusableCell(withIdentifier: "ChatSenderTVC") as! ChatSenderTVC
                cell.listChatData1 = listChatData?[indexPath.row]
                addSwipeToReplyGesture(view: cell.contentView,replyToOwnMsg: true)
                return cell
                
            } else if listChatData?[indexPath.row].msgType == 3 {
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "SenderAudioTVC") as? SenderAudioTVC else {
                    return UITableViewCell()
                }
                
                if let data = listChatData?[indexPath.row] {
                    cell.setUpData(data: data)
                    cell.playPauseBtn.tag = indexPath.row
                    cell.playPauseBtn.addTarget(self, action: #selector(didTapPlayPause), for: .touchUpInside)
                    addSwipeToReplyGesture(view: cell.contentView,replyToOwnMsg: true)
                    DispatchQueue.main.async {
                        if data.isPlaying == true {
                            cell.playPauseBtn.isSelected = true
                            cell.playPauseBtn.setImage(UIImage(systemName: "pause.circle.fill"), for: .normal)
                        } else {
                            cell.playPauseBtn.isSelected = false
                            cell.playPauseBtn.setImage(UIImage(systemName: "play.circle.fill"), for: .normal)
                        }
                    }
                    if data.isLoading == true {
                        cell.showActivityIndicator()
                    } else {
                        cell.hideActivityIndicator()
                    }
                }
                
                return cell
            }
        }
        return UITableViewCell()
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        managePlayer()
        showHiddenView(view: self.replyVw, hidden: true)
        self.selectedIndex = -1
        self.replyIndex = -1
        self.isMsgEdit = false
        self.chatTableView.reloadData()
        self.msgTextField.resignFirstResponder()
        self.msgTextField.text = ""
        self.textViewDidChange(msgTextField)
        self.view.endEditing(true)
        if listChatData?[indexPath.row].quoteMessage != "" || listChatData?[indexPath.row].msgType == 0 {
            listChatData?[indexPath.row].isExpanded?.toggle()
            self.chatTableView.reloadRows(at: [indexPath], with: .none)
        } else {
            
            if listChatData?[indexPath.row].msgType == 2 || listChatData?[indexPath.row].msgType == 7 {
                if let url = URL(string:Socket_Image_Base_Url+(listChatData?[indexPath.row].message ?? "")) {
                    if UIApplication.shared.canOpenURL(url){
                        if listChatData?[indexPath.row].msgType == 2 {
                            openWebLink(url: url)
                        } else if listChatData?[indexPath.row].msgType == 7{
                            preparePlayer(url: url)
                        }
                    }
                }
            }
            
            if listChatData?[indexPath.row].msgType == 5 || listChatData?[indexPath.row].msgType == 6 {
                if let url = URL(string:(listChatData?[indexPath.row].message ?? "")) {
                    if UIApplication.shared.canOpenURL(url){
                        openWebLink(url: url)
                    }
                }
            }
            
            if listChatData?[indexPath.row].msgType == 1 {
                let photo = SKPhoto.photoWithImageURL(Socket_Image_Base_Url+(listChatData?[indexPath.row].message ?? ""))
                self.photoBrowser = SKPhotoBrowser(photos: [photo])
                self.photoBrowser.initializePageIndex(0)
                self.present(self.photoBrowser, animated: true)
            }
            
            if listChatData?[indexPath.row].msgType == 8 || listChatData?[indexPath.row].msgType == 9 || listChatData?[indexPath.row].msgType == 11 || listChatData?[indexPath.row].msgType == 12 {
                if listChatData?[indexPath.row].msgType == 11 || listChatData?[indexPath.row].msgType == 12 {
                    if listChatData?[indexPath.row].storyType == "1" {
                        let photo = SKPhoto.photoWithImageURL(storyMediaURL+(listChatData?[indexPath.row].storyMedia ?? ""))
                        self.photoBrowser = SKPhotoBrowser(photos: [photo])
                        self.photoBrowser.initializePageIndex(0)
                        self.present(self.photoBrowser, animated: true)
                    } else {
                        if let url = URL(string:storyMediaURL+(listChatData?[indexPath.row].storyMedia ?? "")) {
                            preparePlayer(url: url)
                        }
                    }
                    
                } else {
                    if listChatData?[indexPath.row].mediaType == "1" {
                        let photo = SKPhoto.photoWithImageURL(reelMediaUrl+(listChatData?[indexPath.row].media ?? ""))
                        self.photoBrowser = SKPhotoBrowser(photos: [photo])
                        self.photoBrowser.initializePageIndex(0)
                        self.present(self.photoBrowser, animated: true)
                    } else {
                        if let url = URL(string:reelMediaUrl+(listChatData?[indexPath.row].media ?? "")) {
                            preparePlayer(url: url)
                        }
                    }
                }
                
            }
        }
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        
        if let msgData = self.listChatData?[indexPath.row],msgData.userid != Store.userDetails?.id {
            let deleteAction = UIContextualAction(style: .normal, title: "", handler:  { (action, view, completionHandler) in
                if !self.checkIsBlockedStatus(){
                    self.managePlayer()
                    
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "DeleteMsgAlertPopupVC") as! DeleteMsgAlertPopupVC
                    vc.modalTransitionStyle = .crossDissolve
                    vc.modalPresentationStyle = .overCurrentContext
                    vc.senderID = self.listChatData?[indexPath.row].userid ?? 0
                    vc.callBack = { [weak self] deleteType in
                        print(deleteType)
                        SocketIOManager.sharedInstance.deleteMsg(msgId: msgData.id ?? 0, userId: self?.userIdChat ?? 0, type: deleteType)
                        self?.listChatData?.remove(at: indexPath.row)
                        self?.filterListChatData?.remove(at: indexPath.row)
                        self?.selectedIndex = -1
                        self?.isMsgEdit = false
                        self?.chatTableView.reloadData()
                        completionHandler(true)
                    }
                    self.present(vc, animated: true)
                }
            })
            deleteAction.image = UIImage(named: "deleteChat")
            deleteAction.backgroundColor = AppColors.chatDeleteColor.value
            let configuration = UISwipeActionsConfiguration(actions: [deleteAction])
            configuration.performsFirstActionWithFullSwipe = false
            return configuration
        }
        
        
        return UISwipeActionsConfiguration()
    }
    
    
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        if let msgData = self.listChatData?[indexPath.row],msgData.userid == Store.userDetails?.id {
            let deleteAction = UIContextualAction(style: .normal, title: "", handler:  { (action, view, completionHandler) in
                if !self.checkIsBlockedStatus(){
                    self.managePlayer()
                    
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "DeleteMsgAlertPopupVC") as! DeleteMsgAlertPopupVC
                    vc.modalTransitionStyle = .crossDissolve
                    vc.modalPresentationStyle = .overFullScreen
                    vc.senderID = self.listChatData?[indexPath.row].userid ?? 0
                    vc.callBack = { [weak self] deleteType in
                        print(deleteType)
                        SocketIOManager.sharedInstance.deleteMsg(msgId: msgData.id ?? 0, userId: self?.userIdChat ?? 0, type: deleteType)
                        self?.listChatData?.remove(at: indexPath.row)
                        self?.filterListChatData?.remove(at: indexPath.row)
                        self?.selectedIndex = -1
                        self?.isMsgEdit = false
                        self?.chatTableView.reloadData()
                        completionHandler(true)
                    }
                    
                    self.present(vc, animated: true)
                }
                
            })
            deleteAction.image = UIImage(named: "deleteChat")
            deleteAction.backgroundColor = AppColors.chatDeleteColor.value
            let configuration = UISwipeActionsConfiguration(actions: [deleteAction])
            configuration.performsFirstActionWithFullSwipe = false
            return configuration
        }
        return UISwipeActionsConfiguration()
    }
    
    
    func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        guard let data = self.listChatData?[indexPath.row], !checkIsBlockedStatus() else { return nil }
        let identifier = NSString(string: "\(indexPath.row)")
        self.msgTextField.resignFirstResponder()
        return UIContextMenuConfiguration(identifier: identifier, previewProvider: nil) { [weak self] _ in
            guard let self = self, let cell = tableView.cellForRow(at: indexPath) else { return nil }
            
            let menu = self.createContextMenu(with: data, at: indexPath.row)
            let isMyMsg = ((Store.userDetails?.userID ?? 0) == (listChatData?[indexPath.row].userid ?? 0)) ? true : false
            let reactConfig = ReactionConfig(
                itemIdentifier: identifier,emojis: Store.defaultEmoji,menu: menu,startFrom: isMyMsg ? .trailing : .leading,enableFeedbackGeneration: false)
            
            self.reactionPreview = cell.contentView.react(with: reactConfig, delegate: self)
            return UIMenu()
        }
    }
    
    
    
    func addSwipeToReplyGesture(view: UIView,replyToOwnMsg:Bool) {
        let swipeGesture = UISwipeGestureRecognizer()
        swipeGesture.addTarget(self, action: #selector(handleSwipeGesture(_:)))
        swipeGesture.direction = replyToOwnMsg == true ? .right : .left
        swipeGesture.isEnabled = true
        swipeGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(swipeGesture)
    }
    
    @objc func handleSwipeGesture(_ sender: UISwipeGestureRecognizer) {
        guard let cell = sender.view?.superview as? UITableViewCell else { return }
        guard let indexPath = chatTableView.indexPath(for: cell) else { return }
        // Perform actions based on the swipe gesture
        if sender.state == .began {
            UIView.animate(withDuration: 0.5) {
                sender.view?.frame.origin.x += 50
            }
        }
        else if sender.state == .ended{
            UIView.animate(withDuration: 0.5) {
                sender.view?.frame.origin.x -= 50
            }
        }
        self.managePlayer()
        self.msgTextField.becomeFirstResponder()
        showHiddenView(view: self.replyVw, hidden: false)
        if let msgData = self.listChatData?[indexPath.row] {
            
            self.replyIndex = indexPath.row
            if msgData.msgType == 0 || msgData.msgType == 5 || msgData.msgType == 6  {
                self.replyImageVw.isHidden = true
                self.replyMsglbl.text = msgData.message ?? ""
            } else if msgData.msgType == 1 {
                self.replyMsglbl.text = "\u{2B12} Photo"
                self.replyImageVw.isHidden = false
                self.replyImageVw.imageLoad3(imageUrl: Socket_Image_Base_Url+(msgData.message ?? ""))
            } else if msgData.msgType == 2 {
                self.replyMsglbl.text = "📄 PDF"
                self.replyImageVw.isHidden = true
            } else if  msgData.msgType == 3 {
                self.replyMsglbl.text = "\u{266A} Audio"
                self.replyImageVw.isHidden = true
            } else if msgData.msgType == 7 {
                self.replyMsglbl.text = "\u{25B6} Video"
                self.replyImageVw.isHidden = false
                self.replyImageVw.imageLoad3(imageUrl: Socket_Image_Base_Url+(msgData.thumbnail ?? ""))
            }
        } else {
            showHiddenView(view: self.replyVw, hidden: true)
        }
        self.isMsgEdit = false
        
    }
    
}



extension ChatVC {
    
    //MARK: Check last 5 message is from login user
    private func isLastFiveMsgFromMe() -> Bool {
        //        let msgData = listChatData?.suffix(5)
        //        if let info = msgData?.filter({$0.userid == Store.userDetails?.id}){
        //            return info.count == 5 ? true : false
        //        }
        return false
    }
    
    
    
    
    @objc func translateMsgBtn (_ sender: UIButton) {
        if let txt = listChatData?[sender.tag].message {
            managePlayer()
            DispatchQueue.main.async {
                MBProgressHUD.showAdded(to: self.view, animated: true)
            }
            TranslationService.shared.translateTextForChat(textToTranslate: txt) { translatedText, error in
                DispatchQueue.main.async {
                    MBProgressHUD.hide(for: self.view, animated: true)
                    if let translatedText {
                        self.showTranslationPopup(text: translatedText)
                    }
                }
            }
        }
    }
    
    
    
}

//MARK: - KEYBOARD HANDLING
extension ChatVC {
    
    //MARK: - FUNCTION
    
    private func checkIsBlockedStatus() -> Bool{
        if isBlockByMe == 1 {
            managePlayer()
            showHiddenView(view: self.replyVw, hidden: true)
            self.selectedIndex = -1
            self.replyIndex = -1
            self.isMsgEdit = false
            self.chatTableView.reloadData()
            self.msgTextField.resignFirstResponder()
            msgTextField.text = ""
            textViewDidChange(msgTextField)
            CommonUtilities.shared.showAlert(message: "\(NSLocalizedString( "Please unblock",comment: "")) \(userName) ")
            return true
        }
        if isBlockByOther == 1 {
            managePlayer()
            showHiddenView(view: self.replyVw, hidden: true)
            self.selectedIndex = -1
            self.replyIndex = -1
            self.isMsgEdit = false
            self.chatTableView.reloadData()
            self.msgTextField.resignFirstResponder()
            msgTextField.text = ""
            textViewDidChange(msgTextField)
            CommonUtilities.shared.showAlert(message: "\(NSLocalizedString( "You are blocked by",comment: "")) \(userName) ")
            return true
        }
        return false
    }
    
    func openWebLink(url: URL) {
        let vc = SFSafariViewController(url: url)
        vc.delegate = self
        vc.modalPresentationStyle = .pageSheet
        present(vc, animated: true)
    }
    
    func preparePlayer(url: URL) {
        
        let player = AVPlayer(url: url)
        let playerViewController = AVPlayerViewController()
        playerViewController.player = player
        playerViewController.modalPresentationStyle = .overCurrentContext
        
        playerViewController.showsPlaybackControls = true
        playerViewController.allowsPictureInPicturePlayback = false
        currentVideo = url
        self.present(playerViewController, animated: true) {
            playerViewController.player?.play()
            self.addDownloadButton(to: playerViewController)
        }
        
    }
    
    
    private func addDownloadButton(to playerViewController: AVPlayerViewController) {
        
        
        let downloadButton = UIButton(type: .custom)
        downloadButton.tintColor = .white
        downloadButton.setImage(UIImage(systemName: "square.and.arrow.up"), for: .normal)
        downloadButton.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        downloadButton.layer.cornerRadius = 10
        downloadButton.addTarget(self, action: #selector(downloadVideo(_:)), for: .touchUpInside)
        downloadButton.translatesAutoresizingMaskIntoConstraints = false
        
        playerViewController.view.addSubview(downloadButton)
        playerViewController.view.bringSubviewToFront(downloadButton)
        
        NSLayoutConstraint.activate([
            downloadButton.bottomAnchor.constraint(equalTo: playerViewController.view.safeAreaLayoutGuide.bottomAnchor, constant: -110),
            downloadButton.centerXAnchor.constraint(equalTo: playerViewController.view.trailingAnchor,constant: -40),
            downloadButton.widthAnchor.constraint(equalToConstant: 40),
            downloadButton.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    @objc private func downloadVideo(_ sender: UIButton){
        
        guard let dwnldUrl = currentVideo else {
            return
        }
        CommonUtilities.shared.showAlert(message: NSLocalizedString("Video downloading....", comment: ""), isSuccess: .success)
        downloadFromURL(url: dwnldUrl)
    }
    
    private func setup() {
        managePlayer()
        btnSendIGSC.isHidden = false
        lblName.text = userName
        profileImage.imageLoad2(imageUrl:userImage)
        
        chatTableView.register(UINib(nibName: "ReceiverReelReplyTVC", bundle: nil), forCellReuseIdentifier: "ReceiverReelReplyTVC")
        chatTableView.register(UINib(nibName: "SenderReelReplyTVC", bundle: nil), forCellReuseIdentifier: "SenderReelReplyTVC")
        chatTableView.register(UINib(nibName: "ReceiverAudioTVC", bundle: nil), forCellReuseIdentifier: "ReceiverAudioTVC")
        chatTableView.register(UINib(nibName: "SenderAudioTVC", bundle: nil), forCellReuseIdentifier: "SenderAudioTVC")
        chatTableView.rowHeight = UITableView.automaticDimension
        searchTF.delegate = self
        msgTextField.delegate = self
        
        chatTableView.allowsSelectionDuringEditing = true
        msgTextField.autocapitalizationType = .none
        msgTextField.enablesReturnKeyAutomatically = true
        msgTextField.autocorrectionType = .no
        msgTextField.spellCheckingType = .no
        lblName.isUserInteractionEnabled = true
        backViewSearch.isHidden = true
        
        let gestureLblName = UITapGestureRecognizer(target: self, action: #selector(lblNameTapped(_:)))
        lblName.addGestureRecognizer(gestureLblName)
        
        profileImage.isUserInteractionEnabled = true
        let gestureProfilePic = UITapGestureRecognizer(target: self, action: #selector(profileImgTapped(_:)))
        profileImage.addGestureRecognizer(gestureProfilePic)
        
        DispatchQueue.main.async {
            MBProgressHUD.showAdded(to: self.view, animated: true)
        }
        
        if SocketIOManager.sharedInstance.isConnected() {
            self.setupChatData()
        } else {
            self.connectUserListener()
            SocketIOManager.sharedInstance.connectMySocket()
            
        }
    }
    
    
    private func connectUserListener() {
        SocketIOManager.sharedInstance.connect_user_listen { [weak self] in
            guard let self = self else { return }
            self.setupChatData()
        }
    }
    
    private func setupAudioObservers(){
        NotificationCenter.default.addObserver(self, selector: #selector(handleAudioPlayerDidFinishPlaying), name: .audioPlayerDidFinishPlaying, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleAudioPlayerDidStartedPlaying), name: .handleAudioPlayerDidStartedPlaying, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.videoCallStatus(notification:)), name: Notification.Name("videoCallStatus"), object: nil)
    }
    
    @objc func profileImgTapped(_ gesture : UITapGestureRecognizer) {
        let photo = SKPhoto.photoWithImageURL(userImage)
        self.photoBrowser = SKPhotoBrowser(photos: [photo])
        self.photoBrowser.initializePageIndex(0)
        self.present(self.photoBrowser, animated: true)
    }
    
    @objc func lblNameTapped(_ gesture : UITapGestureRecognizer) {
        managePlayer()
        showHiddenView(view: self.replyVw, hidden: true)
        self.selectedIndex = -1
        self.replyIndex = -1
        self.chatTableView.reloadData()
        self.msgTextField.resignFirstResponder()
        msgTextField.text = ""
        let stry = UIStoryboard(name: "Main", bundle: nil)
        let vc = stry.instantiateViewController(identifier: "ProfileInfoVC") as! ProfileInfoVC
        vc.hidesBottomBarWhenPushed = true
        vc.profileID = userIdChat
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    //MARK: Play sound for new message
    func playSound() {
        managePlayer()
        let url = Bundle.main.url(forResource: "message", withExtension: "wav")
        player = try! AVAudioPlayer(contentsOf: url!)
        player.play()
    }
    
    private func keyboardHandling() {
           IQKeyboardManager.shared.disabledToolbarClasses.append(ChatVC.self)
           IQKeyboardManager.shared.disabledDistanceHandlingClasses.append(ChatVC.self)
           NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
           NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
       }
       
       @objc func keyboardWillHide(notification: NSNotification) {
           self.bottomConstraint.constant = 0
       }
       
       @objc func keyboardWillShow(notification: NSNotification) {
           
           if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
               if UIDevice().userInterfaceIdiom == .phone {
                   switch UIScreen.main.nativeBounds.height {
                   case 1136,1334,1920, 2208:
                       self.bottomConstraint.constant = (keyboardSize.height - self.view.safeAreaInsets.bottom)
                   case 2436,2688,1792:
                       self.bottomConstraint.constant = (keyboardSize.height - self.view.safeAreaInsets.bottom)
                   default:
                       self.bottomConstraint.constant = (keyboardSize.height - self.view.safeAreaInsets.bottom)
                   }
               }
               self.scroolTOLast()
               self.view.layoutIfNeeded()
               self.view.setNeedsLayout()
           }
       }
    
}



extension ChatVC : UITextViewDelegate , UITextFieldDelegate {
    
    func textViewDidChange(_ textView: UITextView) {
        
        if textView.text.isEmpty == false {
            typingTimer?.invalidate()
            
            if !isTyping {
                isTyping = true
                sendTypingStarted()
            }
            
            typingTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: false) { [weak self] _ in
                self?.typingDidStop()
            }
        }
        
    }
    
    
    private func typingDidStop() {
        isTyping = false
        sendTypingStopped()
    }
    
    // MARK: - Socket Events
    private func sendTypingStarted() {
        print("Socket Emit: Typing started")
        SocketIOManager.sharedInstance.typingEmitter(user2Id: self.userIdChat, isShow: true)
    }
    
    private func sendTypingStopped() {
        print("Socket Emit: Typing stopped")
        SocketIOManager.sharedInstance.typingEmitter(user2Id: self.userIdChat, isShow: false)
    }
    
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.view.endEditing(true)
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        return true
        //return (msgTextField.text?.count ?? 0) + (text.count - range.length) <= 180
        
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == searchTF {
            if let text = textField.text,
               let textRange = Range(range, in: text) {
                let updatedText = text.replacingCharacters(in: textRange, with: string)
                handleSearchTextChange(updatedText)
            }
        }
        return true
    }
    
    func handleSearchTextChange(_ searchText: String) {
        let trimmedString = searchText.trimmingCharacters(in: .whitespaces)
        if trimmedString.isEmpty {
            self.listChatData = self.filterListChatData
        } else {
            self.listChatData = self.filterListChatData?.filter { val in
                val.message?.lowercased().contains(trimmedString.lowercased()) ?? false
            }
        }
        self.chatTableView.reloadData()
    }
}



//MARK: - API'S
extension ChatVC {
    
    // MARK: - socket FUCTIONS
    func setupChatData() {
        fetchMessages()
        sendMessageListener()
        setupCallListener()
        clearChatListener()
        showHideTypingListener()
        MsgReactionListener()
        SocketIOManager.sharedInstance.messageListemitter(user2Id:[self.userIdChat.description],page: currentPage)
        
        if RTMServices.shared.isInCall == false {
            SocketIOManager.sharedInstance.changeCallStatusEmitter()
        }
        
        
    }
    
    func scroolTOLast() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            if (self.listChatData?.count ?? 0  ) > 0 {
                let indexPath = IndexPath(row:( self.listChatData?.count ?? 0 ) - 1, section: 0)
                self.chatTableView.scrollToRow(at: indexPath, at: UITableView.ScrollPosition.bottom, animated: false)
            }
        }
    }
    
    //    private func fetchMessages() {
    //        SocketIOManager.sharedInstance.messageListlisner { [weak self] data in
    //            print("Chat History Listener called in CHATVC")
    //            guard let self = self else { return }
    //            self.totalPage = data.pagination?.totalPages ?? 0
    //            self.isBlockByMe = data.isBlockByMe ?? 0
    //            self.isBlockByOther = data.isBlockByOther ?? 0
    //            self.showMenuButtons()
    //            self.showCallOptionButtons()
    //            var data = data.messages?.reversed() ?? []
    //            let dispatchGroup = DispatchGroup()
    //
    //            if isTranslationOn {
    //                for i in 0..<(data.count) {
    //                    if data[i].msgType == 0 {
    //                        dispatchGroup.enter()
    //                        print("Group enter in message translation",[i])
    //                        TranslationService.shared.translateText(textToTranslate: data[i].message ?? appName) { translatedText, error in
    //                            DispatchQueue.main.async {
    //                                if error == nil {
    //                                    data[i].message = translatedText
    //                                }else {
    //                                    data[i].message = data[i].message ?? appName
    //                                }
    //                                print("Group leave from message translation",[i])
    //                                dispatchGroup.leave()
    //                            }
    //                        }
    //                    }
    //                }
    //            } else {
    //                dispatchGroup.enter()
    //                dispatchGroup.leave()
    //            }
    //
    //            dispatchGroup.notify(queue: .main) {
    //                if self.isLoading {
    //                    self.listChatData?.insert(contentsOf: data, at: 0)
    //                    self.filterListChatData?.insert(contentsOf: data, at: 0)
    //                } else {
    //                    self.listChatData = data
    //                    self.filterListChatData = data
    //                }
    //
    //                DispatchQueue.main.async {
    //                    MBProgressHUD.hide(for: self.view, animated: true)
    //                }
    //
    //                self.chatTableView.reloadData()
    //
    //                if (self.listChatData?.count ?? 0) > 0 {
    //                    if let unreadIndex = data.firstIndex(where: {$0.readStatus == 0 && $0.userid == self.userIdChat}) {
    //                        print(unreadIndex,"index unread msg is from another user")
    //                        SocketIOManager.sharedInstance.ReadUnreadMsg(user2Id: self.userIdChat, isRead: 1)
    //                    }
    //                    self.isLoading = true
    //                    self.isLoading = false
    //                    if self.currentPage == 1 {
    //                        self.scroolTOLast()
    //                    }
    //                    self.updateTableViewHeader()
    //                }
    //
    //
    //                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
    //                    self.chatTableView.reloadData()
    //                    if self.currentPage == 1 {
    //                        self.scroolTOLast()
    //                    }
    //                }
    //
    //            }
    //        }
    //
    //
    //        SocketIOManager.sharedInstance.ReadUnreadMsgLisner { [weak self] in
    //            guard let self = self else { return }
    //            print("All msg in chat readed successfully")
    //            self.listChatData = self.listChatData?.map { chatData in
    //                var updatedChatData = chatData
    //                updatedChatData.readStatus = 1
    //                return updatedChatData
    //            }
    //            self.filterListChatData = self.filterListChatData?.map { chatData in
    //                var updatedChatData = chatData
    //                updatedChatData.readStatus = 1
    //                return updatedChatData
    //            }
    //            self.chatTableView.reloadData()
    //        }
    //
    //        SocketIOManager.sharedInstance.EditMsgListner { [weak self] data in
    //            if let index = self?.selectedIndex ,index != -1{
    //                self?.selectedIndex = -1
    //                self?.listChatData?[index] = data
    //                self?.chatTableView.reloadData()
    //            }
    //        }
    //    }
    
    private func fetchMessages() {
        SocketIOManager.sharedInstance.messageListlisner { [weak self] data in
            guard let self = self else { return }
            print("Chat History Listener called in CHATVC")
            
            self.handleInitialData(from: data)
            
            let messages = data.messages?.reversed() ?? []
            
            
            if self.isTranslationOn {
                let dispatchGroup = DispatchGroup()
                self.translateMessages(messages: messages, group: dispatchGroup) { translatedMessages in
                    self.updateChatData(with: translatedMessages)
                    self.handleUnreadMessages(in: translatedMessages)
                    self.finalizeUIUpdates()
                }
                
            } else {
                print("message translation is off")
                self.updateChatData(with: messages)
                self.handleUnreadMessages(in: messages)
                self.finalizeUIUpdates()
            }
            
        }
        
        setupReadUnreadListener()
        setupEditMessageListener()
    }
    
    
    
    private func handleInitialData(from data: ChatHistoryModel) {
        self.totalPage = data.pagination?.totalPages ?? 0
        self.isBlockByMe = data.isBlockByMe ?? 0
        self.isBlockByOther = data.isBlockByOther ?? 0
        self.showMenuButtons()
        self.showCallOptionButtons()
    }
    
    private func translateMessages(messages: [GetMessageModelElement], group: DispatchGroup, completion: @escaping ([GetMessageModelElement]) -> Void) {
        var translatedMessages = messages
        var hasWork = false
        
        for i in 0..<translatedMessages.count {
            if translatedMessages[i].msgType == 0 {
                hasWork = true
                group.enter()
                print("Group enter in message translation", [i])
                
                TranslationService.shared.translateText(textToTranslate: translatedMessages[i].message ?? appName) { translatedText, error in
                    DispatchQueue.main.async {
                        translatedMessages[i].message = error == nil ? translatedText : (translatedMessages[i].message ?? appName)
                        print("Group leave from message translation", [i])
                        group.leave()
                    }
                }
            }
        }
        
        if !hasWork {
            completion(translatedMessages)
            return
        }
        
        group.notify(queue: .main) {
            completion(translatedMessages)
        }
    }
    
    
    private func updateChatData(with messages: [GetMessageModelElement]) {
        if self.isLoading {
            self.listChatData?.insert(contentsOf: messages, at: 0)
            self.filterListChatData?.insert(contentsOf: messages, at: 0)
        } else {
            self.listChatData = messages
            self.filterListChatData = messages
        }
        
        DispatchQueue.main.async {
            MBProgressHUD.hide(for: self.view, animated: true)
        }
        
        self.chatTableView.reloadData()
    }
    
    private func handleUnreadMessages(in messages: [GetMessageModelElement]) {
        if let unreadIndex = messages.firstIndex(where: { $0.readStatus == 0 && $0.userid == self.userIdChat }) {
            print(unreadIndex, "index unread msg is from another user")
            SocketIOManager.sharedInstance.ReadUnreadMsg(user2Id: self.userIdChat, isRead: 1)
        }
        
        self.isLoading = false
        
        if self.currentPage == 1 {
            self.scroolTOLast()
        }
        
        self.updateTableViewHeader()
    }
    
    private func finalizeUIUpdates() {
        self.chatTableView.reloadData()
        if self.currentPage == 1 {
            self.scroolTOLast()
        }
    }
    
    private func setupReadUnreadListener() {
        SocketIOManager.sharedInstance.ReadUnreadMsgLisner { [weak self] in
            guard let self = self else { return }
            print("All messages marked as read")
            
            self.listChatData = self.listChatData?.map { var m = $0; m.readStatus = 1; return m }
            self.filterListChatData = self.filterListChatData?.map { var m = $0; m.readStatus = 1; return m }
            self.chatTableView.reloadData()
        }
    }
    
    private func setupEditMessageListener() {
        SocketIOManager.sharedInstance.EditMsgListner { [weak self] data in
            guard let self = self else { return }
            if self.selectedIndex != -1 {
                self.listChatData?[self.selectedIndex] = data
                self.selectedIndex = -1
                self.chatTableView.reloadData()
            }
        }
    }
    
    
    
    
    
    private func sendMessageListener() {
        SocketIOManager.sharedInstance.sendMessageLisner { [weak self] data in
            guard let self = self else { return }
            
            let isDuplicate = self.listChatData?.contains(where: { $0.id == data.id }) ?? false
            guard !isDuplicate else { return }
            
            guard self.userIdChat == data.userid || self.userIdChat == data.user2ID else { return }
            
            var newData = data
            
            func appendAndUpdateUI() {
                self.listChatData?.append(newData)
                self.filterListChatData?.append(newData)
                self.chatTableView.reloadData()
                self.scroolTOLast()
                self.playSound()
            }
            
            if isTranslationOn && newData.msgType == 0 {
                TranslationService.shared.translateText(textToTranslate: newData.message ?? appName) { translatedText, error in
                    DispatchQueue.main.async {
                        if error == nil {
                            newData.message = translatedText
                        }
                        appendAndUpdateUI()
                    }
                }
            } else {
                DispatchQueue.main.async {
                    appendAndUpdateUI()
                }
            }
            
            if data.userid == self.userIdChat {
                SocketIOManager.sharedInstance.ReadUnreadMsg(user2Id: self.userIdChat, isRead: 1)
            }
        }
    }
    
    
    private func setupCallListener() {
        SocketIOManager.sharedInstance.callToUserListener { [weak self] resp in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                MBProgressHUD.hide(for: self.view, animated:true)
                
                
                let caller = Store.userDetails?.id ?? 0
                let callee = self.userIdChat.description
                let channel = "call_\(caller)_\(callee)"
                let isVideo = resp?.callType == 2
                
                RTMServices.shared.sendInvitation(to: callee, channel: channel, isVideo: isVideo) { result in
                    switch  result {
                    case .success(_) : print("Remote Invitation send successfully")
                    case .failure(let error): print("Remote invitation failure---",error.localizedDescription)
                    }
                }
                
                
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let window = windowScene.windows.first(where: { $0.isKeyWindow }) {
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "VideoCallVC") as! VideoCallVC
                    vc.dataModel = resp
                    vc.userImgUrl = self.userImage
                    channelId  = resp?.channelName ?? appName
                    agoraToken = resp?.videoToken ?? appName
                    window.addSubview(vc.view)
                }
            }
            
        }
    }
    
    private func clearChatListener() {
        SocketIOManager.sharedInstance.clearChatLisner { [weak self] in
            guard let self = self else { return }
            self.listChatData?.removeAll()
            self.filterListChatData?.removeAll()
            self.chatTableView.reloadData()
        }
        
        SocketIOManager.sharedInstance.deleteMsgLisner { [weak self] deleteMsgResp in
            if let msgId = deleteMsgResp.msgId {
                if let index = self?.listChatData?.firstIndex(where: {$0.id == msgId}){
                    
                    self?.listChatData?.remove(at: index)
                    self?.filterListChatData?.remove(at: index)
                    self?.selectedIndex = -1
                    self?.isMsgEdit = false
                    self?.chatTableView.reloadData()
                }
            }
        }
        
        SocketIOManager.sharedInstance.blockUnblockUserListener { [weak self] blockStatusResp in
            guard let self = self else { return }
            if let blockByMe = blockStatusResp.blockByMe {
                self.isBlockByMe = blockByMe
            }
            
            if let blockByOther = blockStatusResp.blockByOther {
                self.isBlockByOther = blockByOther
            }
            self.showMenuButtons()
            
        }
        
    }
    
    private func MsgReactionListener() {
        SocketIOManager.sharedInstance.messageReactionListener { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    guard let messageId = response.body?.messageId,
                          let senderId = response.body?.senderId,
                          let reaction = response.body?.reaction,
                          let index = self.listChatData?.firstIndex(where: { $0.id == messageId }) else { return }
                    
                    let newReaction = MsgReaction(
                        id: 0,
                        senderID: senderId,
                        receiverID: response.body?.receiverId,
                        messageID: messageId,
                        reaction: reaction,
                        created: 0,
                        updated: 0,
                        createdAt: "",
                        updatedAt: ""
                    )
                    
                    if var reactions = self.listChatData?[index].reactions {
                        print("Step1 there are existing reactions")
                        if let existingIndex = reactions.firstIndex(where: { $0.senderID == senderId }) {
                            reactions[existingIndex] = newReaction
                            print("Step2 Replace reaction if already exists for this sender")
                        } else {
                            print("Step3 Append if it's a new reaction from this sender")
                            reactions.append(newReaction)
                        }
                        self.listChatData?[index].reactions = reactions
                    } else {
                        print("Step4 Initialize reaction array if nil")
                        self.listChatData?[index].reactions = [newReaction]
                    }
                    
                    let indexPath = IndexPath(row: index, section: 0)
                    self.chatTableView.reloadRows(at: [indexPath], with: .none)
                    
                case .failure(let error):
                    print("MsgReactionListener---", error.localizedDescription)
                }
            }
        }
    }
    
    
    
    private func showHideTypingListener() {
        SocketIOManager.sharedInstance.typingListener { [weak self] response in
            guard let self = self else { return }
            if response.userID == self.userIdChat {
                UIView.transition(with: self.typingStatusLbl, duration: 0.3, options: [.beginFromCurrentState,.transitionCrossDissolve], animations: {
                    self.typingStatusLbl.isHidden = response.isShow == true ? false : true
                })
            } else {
                self.typingStatusLbl.isHidden = true
            }
        }
    }
}


extension ChatVC: UIScrollViewDelegate {
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0){
            self.messageDayVw.isHidden = true
        }
    }
    
    func updateTableViewHeader() {
        let headerView = self.tableView(chatTableView, viewForHeaderInSection: 0)
        chatTableView.tableHeaderView = headerView
    }
    
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if self.chatTableView.isDragging {
            if scrollView.contentOffset.y >= 0 {
                for cell in self.chatTableView.visibleCells.reversed() {
                    if let indexPath = self.chatTableView.indexPath(for: cell){
                        if let listing = listChatData?[indexPath.row]{
                            let timestamp: TimeInterval = TimeInterval(listing.createdAt ?? 0)
                            let date = dateFromTimestamp(timestamp)
                            let result = checkDate(date)
                            self.messageDayLbl.text = result
                            self.messageDayVw.isHidden = false
                            DispatchQueue.main.asyncAfter(deadline: .now() + 4.0){
                                self.messageDayVw.isHidden = true
                            }
                        }
                    }
                }
            }
            
            
            //MARK: Chat Pagination
            if scrollView.contentOffset.y <= 0 {
                self.messageDayVw.isHidden = true
                if !isLoading && self.currentPage < self.totalPage {
                    self.isLoading = true
                    self.updateTableViewHeader()
                    self.currentPage += 1
                    SocketIOManager.sharedInstance.messageListemitter(user2Id: [self.userIdChat.description], page: currentPage)
                }
            }
        }
    }
}

extension ChatVC: UIDocumentPickerDelegate {
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let fileURL = urls.first else {
            print("No file selected")
            return
        }
        
        // Start accessing the security-scoped resource if needed
        let didStartAccessing = fileURL.startAccessingSecurityScopedResource()
        
        defer {
            if didStartAccessing {
                fileURL.stopAccessingSecurityScopedResource()
            }
        }
        
        do {
            // Read file data
            let data = try Data(contentsOf: fileURL)
            
            // Get file name and extension
            let fileExtension = fileURL.pathExtension.lowercased()
            
            // Convert to base64
            let base64String = data.base64EncodedString()
            
            if !base64String.isEmpty {
                SocketIOManager.sharedInstance.send_messageFile_emitter(
                    user2Id: [self.userIdChat.description],
                    messageType: 2, // Assuming 2 is for files
                    message: base64String,
                    isForword: 0,
                    kextension: fileExtension
                )
            }
        } catch {
            print("Error reading file: \(error.localizedDescription)")
            // Show error to user
            DispatchQueue.main.async {
                CommonUtilities.shared.showAlert(message: "Could not read the selected file.")
            }
        }
    }
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        controller.dismiss(animated: true, completion: nil)
    }
}


extension ChatVC {
    
    @objc func handleAudioPlayerDidFinishPlaying() {
        // Handle audio player did finish playing
        print("Audio player did finish playing notification received")
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            for index in 0..<(self.listChatData?.count ?? 0) {
                self.listChatData?[index].isPlaying = false
                self.listChatData?[index].isLoading = false
            }
            self.chatTableView.reloadData()
        }
    }
    
    @objc func handleAudioPlayerDidStartedPlaying() {
        // Handle audio player did finish playing
        print("Audio player did Started playing notification received")
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            for index in 0..<(self.listChatData?.count ?? 0) {
                self.listChatData?[index].isLoading = false
            }
            self.chatTableView.reloadData()
        }
    }
    
    @objc func didTapPlayPause(sender: UIButton) {
        let index = sender.tag
        
        if self.listChatData?[index].isPlaying == true {
            for index in 0..<(self.listChatData?.count ?? 0) {
                self.listChatData?[index].isPlaying = false
                self.listChatData?[index].isLoading = false
            }
            MusicPlayerManager.shared.pauseMusic()
            chatTableView.reloadData()
        } else {
            MusicPlayerManager.shared.stopMusic()
            for index in 0..<(self.listChatData?.count ?? 0) {
                self.listChatData?[index].isPlaying = false
                self.listChatData?[index].isLoading = false
            }
            if let firstIndex = self.listChatData?.firstIndex(where: {$0.id == self.listChatData?[index].id ?? 0}) {
                self.listChatData?[firstIndex].isPlaying = true
                self.listChatData?[firstIndex].isLoading = true
                let url = "\(Socket_Image_Base_Url)\(self.listChatData?[index].message ?? "")"
                
                debugPrint("url needs to play", url)
                AudioPlayerManagerClass().saveAudio(urlString: url, fileName: (self.listChatData?[index].message ?? "")) { Error, URL in
                    self.listChatData?[firstIndex].audioUrl = URL?.absoluteString
                    MusicPlayerManager.shared.playMusic(url)
                    self.chatTableView.reloadData()
                }
            }
        }
    }
    
    
    private func removeKeyboardObserver() {
        NotificationCenter.default.removeObserver(self)
    }
    
    private func openMediaPlayer(with audioURL: URL) {
        let player = AVPlayer(url: audioURL)
        let playerViewController = AVPlayerViewController()
        playerViewController.player = player
        present(playerViewController, animated: true) {
            player.play()
        }
        self.playerViewController = playerViewController
    }
    
}
extension ChatVC {
    
    private func openAlert() {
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
    
    
    private func startRecording() {
        let audioSession = AVAudioSession.sharedInstance()
        
        do {
            try audioSession.setCategory(.record, mode: .default)
            try audioSession.setActive(true)
            
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let audioFilename = documentsPath.appendingPathComponent("recording.m4a")
            
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44100,
                AVNumberOfChannelsKey: 2,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            
            audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
            audioRecorder?.delegate = self
            audioRecorder?.record()
            
            startTime = Date()
            timer = Timer.scheduledTimer(timeInterval: 0.1, target: self, selector: #selector(updateTimer), userInfo: nil, repeats: true)
        } catch {
            print("Error starting recording: \(error.localizedDescription)")
        }
    }
    
    private func stopRecording() {
        audioRecorder?.stop()
        timer?.invalidate()
        durationLabel.text = "00:00"
        recorderBGview.isHidden = true
        sendMessageBGview.isHidden = false
    }
    
    @objc func updateTimer() {
        guard let startTime = startTime else { return }
        let currentTime = Date()
        let elapsedTime = currentTime.timeIntervalSince(startTime)
        
        let minutes = Int(elapsedTime / 60)
        let seconds = Int(elapsedTime.truncatingRemainder(dividingBy: 60))
        
        durationLabel.text = String(format: "%02d:%02d", minutes, seconds)
    }
    
    
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if flag && shouldSendAudio {
            let audioURL = recorder.url
            // Retrieve audio data
            do {
                let fileData = try Data(contentsOf: audioURL)
                let nsmu = NSMutableData(data: fileData)
                if let filepath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first {
                    let fileFullPath = filepath + "/" + "record.mp3"
                    if nsmu.write(toFile: fileFullPath, atomically: true)  {
                        let encodedString = fileData.base64EncodedString()
                        SocketIOManager.sharedInstance.send_messageFile_emitter(user2Id: [self.userIdChat.description], messageType: 3, message:encodedString, isForword: 0, kextension: fileFullPath.fileExtension())
                    }
                }
            } catch {
                print("Error: Could not retrieve audio data")
            }
        } else {
            print("Recording did not finish successfully or audio not intended to be sent")
        }
    }
}



extension ChatVC: AVAudioPlayerDelegate {
    
    func playAudio(at index: Int) {
        // Stop any currently playing audio
        stopCurrentAudio()
        
        // Get the URL string from the messagesList
        guard let audioURLString = listChatData?[index].message,
              let audioMessageURL = URL(string: "\(audioURLString)") else {
            print("Invalid audio URL")
            return
        }
        
        playAudioMessage(from: audioMessageURL,index: index)
        
    }
    
    func playAudioMessage(from url: URL,index:Int) {
        let audioPlayerManager = AudioPlayerManagerClass()
        audioPlayerManager.downloadAndSaveAudio(from: url) { [weak self] error, localUrl in
            guard let self = self else { return }
            if let error = error {
                print("Error downloading audio: \(error)")
                return
            }
            listChatData?[index].audioUrl = localUrl
            print("File downloaded and saved at: \(localUrl)")
            
            // Create URL for local audio file
            let localFileURL = URL(fileURLWithPath: localUrl)
            
            do {
                // Initialize AVAudioPlayer with the local file URL
                audioPlayerManager.audioPlayer = try AVAudioPlayer(contentsOf: localFileURL)
                audioPlayerManager.audioPlayer?.numberOfLoops = 0 // loop count, set -1 for infinite
                audioPlayerManager.audioPlayer?.volume = 1
                audioPlayerManager.audioPlayer?.prepareToPlay()
                
                // Set audio session category and activate it
                try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
                try AVAudioSession.sharedInstance().setActive(true)
                
                // Start playing the audio
                audioPlayerManager.audioPlayer?.play()
            } catch {
                print("Error playing audio: \(error)")
            }
            chatTableView.reloadData()
        }
    }
    
    func stopCurrentAudio() {
        if let index = currentPlayingIndex {
            audioPlayer?.stop()
            listChatData?[index].isPlaying = false
            listChatData?[index].currentTime = 0
            updatePlayPauseIcon(for: index)
            stopTimer()
            currentPlayingIndex = nil
        }
    }
    
    func pauseAudio() {
        if let player = audioPlayer, let index = currentPlayingIndex {
            player.pause()
            listChatData?[index].isPlaying = false
            listChatData?[index].currentTime = player.currentTime
            updatePlayPauseIcon(for: index)
            stopTimer()
        }
    }
    
    func resumeAudio() {
        if let player = audioPlayer, let index = currentPlayingIndex {
            player.play()
            listChatData?[index].isPlaying = true
            updatePlayPauseIcon(for: index)
            startTimer()
        }
    }
    
    func managePlayer() {
        if listChatData?.isEmpty == true {
            return
        }
        
        if let row = listChatData?.firstIndex(where: {$0.isPlaying ?? false}) {
            self.listChatData?[row].isPlaying = false
            chatTableView.reloadData()
            MusicPlayerManager.shared.stopMusic()
        }
    }
    
    
    func updatePlayPauseIcon(for index: Int) {
        let indexPath = IndexPath(row: index, section: 0)
        if let cell = chatTableView.cellForRow(at: indexPath) as? SenderAudioTVC {
            let isPlaying = listChatData?[index].isPlaying
            
            let buttonImage = isPlaying ?? false ? UIImage(systemName: "pause.circle.fill") : UIImage(systemName: "play.circle.fill" )
            cell.playPauseBtn.setImage(buttonImage, for: .normal)
            
        }
    }
    
    func startTimer() {
        timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateCurrentTime), userInfo: nil, repeats: true)
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    
    @objc func updateCurrentTime() {
        if let player = audioPlayer, let index = currentPlayingIndex {
            listChatData?[index].currentTime = player.currentTime
            // Update your UI to show current time
            // Example:
            // let timeLabel = getTimeLabelForIndex(index)
            // timeLabel.text = "\(formatTime(player.currentTime)) / \(formatTime(player.duration))"
        }
    }
    
    func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    // AVAudioPlayerDelegate
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if let index = currentPlayingIndex {
            listChatData?[index].isPlaying = false
            listChatData?[index].currentTime = 0
            updatePlayPauseIcon(for: index)
            currentPlayingIndex = nil
            stopTimer()
            if let player = audioPlayer, player.isPlaying {
                player.stop()
            }
            audioPlayer = nil
            DispatchQueue.main.async {
                self.chatTableView.reloadData()
            }
        }
    }
    
}

extension ChatVC {
    
    //MARK: Block user Popup alert
    private func blockUserAlert() {
        self.view.endEditing(true)
        let messageString = self.isBlockByMe == 0 ? NSLocalizedString("Are you sure you want to block this user?", comment: "") : NSLocalizedString("Are you sure you want to unblock this user?", comment: "")
        CommonUtilities.shared.showAlertCustomeBtn(message: messageString) { yesTapped in
            if Reachability.isConnectedToNetwork() {
                if SocketIOManager.sharedInstance.isConnected() {
                    SocketIOManager.sharedInstance.blockUnblockUser(type: self.isBlockByMe == 0 ? 1 : 0, user2Id: self.userIdChat)
                } else {
                    SocketIOManager.sharedInstance.connectMySocket()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                        SocketIOManager.sharedInstance.blockUnblockUser(type: self.isBlockByMe == 0 ? 1 : 0, user2Id: self.userIdChat)
                    }
                }
                let successMsg = self.isBlockByMe == 0 ? NSLocalizedString("User blocked successfully", comment: "") : NSLocalizedString("User unblocked successfully", comment: "")
                CommonUtilities.shared.showToast(message: successMsg,color: AppColors.yellowNew.value,textColor: .black)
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
        
        let saveAction = UIAlertAction(title: NSLocalizedString("Report", comment: ""), style: .default, handler: { alert -> Void in
            let firstTextField = alertController.textFields![0] as UITextField
            self.viewModel.reportUser(user2Id: self.userIdChat, comment: firstTextField.text?.trimmingCharacters(in: .whitespaces) ?? "") {
                CommonUtilities.shared.showAlert(message: NSLocalizedString("Your report has been received and will be reviewed by our team.", comment: ""))
            }
        })
        
        alertController.addTextField { (textField : UITextField!) -> Void in
            textField.placeholder = NSLocalizedString("Enter reason", comment: "")
            textField.keyboardType = .asciiCapable
            NotificationCenter.default.addObserver(forName: UITextField.textDidChangeNotification, object: textField, queue: OperationQueue.main, using: { _ in
                let textCount = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines).count ?? 0
                saveAction.isEnabled = textCount > 0
            })
        }
        let cancelAction = UIAlertAction(title: "Cancel", style: .default)
        saveAction.isEnabled = false
        alertController.addAction(saveAction)
        alertController.addAction(cancelAction)
        self.present(alertController, animated: true, completion: nil)
    }
    
    private func showTranslationPopup(text: String) {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "ChatTranslationPopupVC") as? ChatTranslationPopupVC
        else { return }
        vc.translatedText = text
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overFullScreen
        self.present(vc, animated: true)
    }
    
    
    private func sendIGSC(userID: Int) {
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

// MARK: - Handle Context Menu
extension ChatVC {
    
    private func createContextMenu(with data: GetMessageModelElement,at index: Int) -> UIMenu {
        var menuChildren: [UIMenuElement] = []
        
        self.selectedIndex = index
        //Reply action
        let replyAction = UIAction(title: NSLocalizedString("Reply", comment: ""),image: UIImage(systemName: "arrowshape.turn.up.left"), identifier: .init("Reply")) { _ in
            //self?.handleReplyMsgAction(with: data)
        }
        
        //Forward action
        let forwardAction = UIAction(title: NSLocalizedString("Forward", comment: ""), image: UIImage(systemName: "arrowshape.turn.up.forward"),identifier: .init("Forward")) {  _ in
            //self?.handleForwardAction(with: data)
        }
        
        //Copy action
        let copyAction = UIAction(title: NSLocalizedString("Copy", comment: ""), image: UIImage(systemName: "doc.on.doc"),identifier: .init("Copy")) {  _ in
            //self?.handleCopyAction(with: data)
        }
        
        //Edit action
        let editAction = UIAction(title: NSLocalizedString("Edit", comment: ""), image: UIImage(systemName: "pencil"),identifier: .init("Edit")) {  _ in
            //  self?.handleEditMsgAction(with: data)
        }
        
        //Delete action
        let deleteAction = UIAction(title: NSLocalizedString("Delete", comment: ""), image: UIImage(systemName: "xmark.bin"),identifier: .init("Delete"),attributes: [.destructive]) {  _ in
            // self?.handleDeleteAction(with: data, at: index)
        }
        
        
        menuChildren.append(replyAction)
        
        if ((data.msgType == 0 && data.quoteMessage == "") || data.msgType == 1 || data.msgType == 2 || data.msgType == 3 || data.msgType == 6 || data.msgType == 7) {
            menuChildren.append(forwardAction)
        }
        
        if (data.msgType == 0 || data.msgType == 6 || data.msgType == 8 || data.msgType == 10 || data.msgType == 11)  {
            menuChildren.append(copyAction)
        }
        
        if Store.userDetails?.userID ?? 0 == data.userid ?? 0 {
            if (data.msgType == 0 && data.quoteMessage == "") {
                menuChildren.append(editAction)
            }
        }
        menuChildren.append(deleteAction)
        return UIMenu(options: [.displayInline],children: menuChildren)
    }
    
    private func handleCopyAction(with data: GetMessageModelElement) {
        if !checkIsBlockedStatus() {
            managePlayer()
            if let textToCopy = data.message {
                UIPasteboard.general.string = textToCopy
                self.isMsgEdit = false
                CommonUtilities.shared.showToast(message: NSLocalizedString("Copied to clipboard", comment: ""),color: AppColors.yellowNew.value,textColor: .black)
            }
        }
    }
    
    private func handleDeleteAction(with data: GetMessageModelElement,at index: Int) {
        if !checkIsBlockedStatus(){
            managePlayer()
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "DeleteMsgAlertPopupVC") as! DeleteMsgAlertPopupVC
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overCurrentContext
            vc.senderID = data.userid ?? 0
            vc.callBack = { [weak self] deleteType in
                guard let self = self else { return }
                print(deleteType)
                if let msgId = data.id {
                    SocketIOManager.sharedInstance.deleteMsg(msgId: msgId, userId: self.userIdChat, type: deleteType)
                    self.listChatData?.remove(at: index)
                    self.filterListChatData?.remove(at: index)
                    self.selectedIndex = -1
                    self.isMsgEdit = false
                    self.chatTableView.reloadData()
                }
            }
            self.present(vc, animated: true)
        }
    }
    
    private func handleForwardAction(with data: GetMessageModelElement) {
        if !checkIsBlockedStatus() {
            managePlayer()
            guard let vc = self.storyboard?.instantiateViewController(withIdentifier: "MsgForwardedVC") as? MsgForwardedVC else { return }
            vc.msgData = data
            self.selectedIndex = -1
            self.isMsgEdit = false
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    private func handleEditMsgAction(with data: GetMessageModelElement) {
        if !checkIsBlockedStatus(){
            managePlayer()
            if Reachability.isConnectedToNetwork() {
                self.msgTextField.text = data.message ?? ""
                self.replyIndex = -1
                showHiddenView(view: self.replyVw, hidden: true)
                self.isMsgEdit = true
                self.msgTextField.becomeFirstResponder()
            } else {
                CommonUtilities.shared.showAlert(message: NSLocalizedString(noInternetConnection, comment: ""))
            }
        }
    }
    
    private func handleReplyMsgAction(with data: GetMessageModelElement?) {
        if !checkIsBlockedStatus() {
            managePlayer()
            showHiddenView(view: self.replyVw, hidden: false)
            if let msgData = data {
                
                self.replyIndex = self.selectedIndex
                
                if msgData.msgType == 0 || msgData.msgType == 5 || msgData.msgType == 6 || msgData.msgType == 10 {
                    self.replyImageVw.isHidden = true
                    self.replyMsglbl.text = msgData.message ?? ""
                } else if msgData.msgType == 1 {
                    self.replyMsglbl.text = "\u{2B12} Photo"
                    self.replyImageVw.isHidden = false
                    self.replyImageVw.imageLoad3(imageUrl: Socket_Image_Base_Url+(msgData.message ?? ""))
                } else if msgData.msgType == 2 {
                    self.replyMsglbl.text = "📄 PDF"
                    self.replyImageVw.isHidden = true
                } else if  msgData.msgType == 3 {
                    self.replyMsglbl.text = "\u{266A} Audio"
                    self.replyImageVw.isHidden = true
                } else if msgData.msgType == 7 {
                    self.replyMsglbl.text = "\u{25B6} Video"
                    self.replyImageVw.isHidden = false
                    self.replyImageVw.imageLoad3(imageUrl: Socket_Image_Base_Url+(msgData.thumbnail ?? ""))
                } else if msgData.msgType == 8 {
                    self.replyMsglbl.text = "⏩ Media"
                    self.replyImageVw.isHidden = false
                    self.replyImageVw.imageLoad3(imageUrl: reelMediaUrl+(msgData.mediaType == "1" ? msgData.media ?? "" : msgData.mediaThumbnail ?? ""))
                } else if msgData.msgType == 9 {
                    self.replyMsglbl.text = "⏩ Media"
                    self.replyImageVw.isHidden = false
                    self.replyImageVw.imageLoad3(imageUrl: reelMediaUrl+(msgData.mediaType == "1" ? msgData.media ?? "" : msgData.mediaThumbnail ?? ""))
                } else if msgData.msgType == 11 {
                    self.replyMsglbl.text = "⏩ Media"
                    self.replyImageVw.isHidden = false
                    self.replyImageVw.imageLoad3(imageUrl: storyMediaURL+(msgData.storyMedia ?? ""))
                } else if msgData.msgType == 12 {
                    self.replyMsglbl.text = "⏩ Media"
                    self.replyImageVw.isHidden = false
                    self.replyImageVw.imageLoad3(imageUrl: storyMediaURL+(msgData.storyMedia ?? ""))
                }
                
            } else {
                showHiddenView(view: self.replyVw, hidden: true)
            }
            self.selectedIndex = -1
            self.chatTableView.reloadData()
            self.isMsgEdit = false
            self.msgTextField.becomeFirstResponder()
        }
    }
    
}

extension ChatVC : ReactionPreviewDelegate, MCEmojiPickerDelegate {
    func didDismiss(on identifier: Any?, action: UIAction?, emoji: String?, moreButton: Bool) {
        guard let index = Int(identifier as? String ?? "0"), let data = (listChatData?[index]) else { return }
        if checkIsBlockedStatus() == true { return }
        if let emoji = emoji {
            print("User reacted with: \(emoji)")
            
            if let reactionObj = data.reactions, reactionObj.count != 0, let isFromMe = reactionObj.first(where: {$0.senderID == Store.userDetails?.id}) {
                if emoji == isFromMe.reaction {
                    print("Same emoji already exists")
                    return
                }
            }
            
            if Reachability.isConnectedToNetwork() {
                if SocketIOManager.sharedInstance.isConnected() {
                    SocketIOManager.sharedInstance.messageReactionEmitter(receiverId: data.userid ?? 0, messageId: data.id ?? 0, reaction: emoji)
                } else {
                    SocketIOManager.sharedInstance.connectMySocket()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                        SocketIOManager.sharedInstance.messageReactionEmitter(receiverId: data.userid ?? 0, messageId: data.id ?? 0, reaction: emoji)
                    }
                }
            } else {
                CommonUtilities.shared.showAlert(message: NSLocalizedString(noInternetConnection, comment: ""))
            }
        } else if let action = action {
            print("User selected: \(action.identifier.rawValue)")
            switch action.identifier.rawValue {
                
            case "Copy" : handleCopyAction(with: data)
            case "Reply" : handleReplyMsgAction(with: data)
            case "Forward" : handleForwardAction(with: data)
            case "Edit" : handleEditMsgAction(with: data)
            case "Delete": handleDeleteAction(with: data, at: index)
            default:
                break
            }
        } else if moreButton {
            self.view.endEditing(true)
            print("moreButton tapped")
            let emojiVC = MCEmojiPickerViewController()
            emojiVC.delegate = self
            emojiVC.arrowDirection = .down
            emojiVC.sourceView = self.msgTextField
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



