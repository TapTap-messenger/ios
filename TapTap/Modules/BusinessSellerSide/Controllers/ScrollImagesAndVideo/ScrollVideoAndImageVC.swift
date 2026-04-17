//
//  ScrollVideoAndImageVC.swift
//  TapTap
//
//  Created by CQL on 02/08/23.
//

import UIKit
import AVKit
import MBProgressHUD
import Combine
import Instructions

class ScrollVideoAndImageVC: UIViewController, UITextFieldDelegate {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tblView: UITableView!
    
    //MARK: - VARIABLES
    private var viewModel = HomeListViewModel()
    private var walletViewModel = WalletViewModel()
    private var mailBoxVM = EncrpMailBoxViewModel()
    private var cancellables = Set<AnyCancellable>()
    var instructionWorkItem: DispatchWorkItem?
    var postId : Int?
    var index = 0
    var coachMarksController = CoachMarksController()
    var coachTargetView: (UIView?, UIView?, UIView?, UIView?)
    var activePostType: Int?

    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        self.bindViewModel()
        self.setUpView()
    }
    
    deinit {
        print("ScrollVideoAndImageVC deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        self.stopInstruction()
        self.dismiss(animated: true, completion: nil)
    }
        
    
    @objc func btnReactionAction(_ sender: UIButton) {
        self.view.endEditing(true)
        let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "EmojiPopupVc") as? EmojiPopupVc else { return }
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.callBack = { [weak self] reaction in
            guard let self = self else { return }
            let post = self.viewModel.trendsBody[sender.tag]
            
            guard let myUserId = Store.userDetails?.id, let user2Id = post.userID else { return }
            let roomId = self.getRoomId(userA: String(myUserId), userB: String(user2Id))
            
            guard let postMedia = post.media, let mediatype = post.mediatype else { return }
            
            let msgType = mediatype == 1 ? ChatMessageType.postImage.rawValue : ChatMessageType.postVideo.rawValue
            let mediaType = mediatype == 1 ? ChatMediaMsgType.postImage.rawValue : ChatMediaMsgType.postVideo.rawValue
            
            self.saveAndSendMsg(toUserID: String(user2Id), senderId: String(myUserId), receiverId: String(user2Id), userName: post.username ?? "", userImage: post.userImage ?? "", roomID: roomId, message: reaction, msgType: msgType, mediaUrl: postMedia, mediaType: mediaType)
            
            CommonUtilities.shared.showToast(message: NSLocalizedString("Reaction sent", comment: ""),color: AppColors.yellowNew.value,textColor: .black)
            
        }
        self.present(vc, animated: true)
    }
    
    @objc func btnFrndReqAction(_ sender: UIButton) {
        self.view.endEditing(true)
        
        let postObj = self.viewModel.trendsBody[sender.tag]
        
        let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "ShareMediaVC") as? ShareMediaVC else { return }
        vc.modalPresentationStyle = .pageSheet
        vc.shareMedia = .post(postObj)
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.medium()]
            sheet.prefersGrabberVisible = true
        }
        self.present(vc, animated: true, completion: nil)
        
    }
    
    @objc func btnReportPost(_ sender: UIButton) {
        if let postID = self.viewModel.trendsBody[sender.tag].id {
            let optionMenu = UIAlertController(title: NSLocalizedString("Report", comment: ""), message: NSLocalizedString("Why are you reporting this post?", comment: ""), preferredStyle: .alert)
            
            let _ = optionMenu.addAction(UIAlertAction.init(title: "Nudity or sexual activity", style: .default, handler: { [weak self] _ in
                guard let self = self else { return }
                self.viewModel.reportPost(postId: postID, comment: "Nudity or sexual activity", type: 1)
                
            }))
            
            let _ =  optionMenu.addAction(UIAlertAction.init(title: "Language that incite hatred", style: .default, handler: { [weak self] _ in
                guard let self = self else { return }
                self.viewModel.reportPost(postId: postID, comment: "Language that incite hatred", type: 1)
                
            }))
            
            let _ = optionMenu.addAction(UIAlertAction.init(title: "Dangerous organizations", style: .default, handler: { [weak self] _ in
                guard let self = self else { return }
                self.viewModel.reportPost(postId: postID, comment: "Dangerous organizations", type: 1)
                
            }))
            
            let _ =  optionMenu.addAction(UIAlertAction.init(title: "Bullying or harassment", style: .default, handler: { [weak self] _ in
                guard let self = self else { return }
                self.viewModel.reportPost(postId: postID, comment: "Bullying or harassment", type: 1)
                
            }))
            
            let _ =  optionMenu.addAction(UIAlertAction.init(title: "Intellectual property infringement", style: .default, handler: { [weak self] _ in
                guard let self = self else { return }
                self.viewModel.reportPost(postId: postID, comment: "Intellectual property infringement", type: 1)
                
            }))
            
            self.present(optionMenu, animated: true, completion: {
                optionMenu.view.superview?.isUserInteractionEnabled = true
                optionMenu.view.superview?.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.dismissOnTapOutside)))
            })
        }
    }
    
    @objc func dismissOnTapOutside(){
        self.dismiss(animated: true, completion: nil)
    }
    
    @objc func btnSendComment(_ sender: UIButton) {
        self.view.endEditing(true)
        
        let point = sender.convert(CGPoint.zero, to: tblView)
        if let indexPath = tblView.indexPathForRow(at: point) {
            let cell = tblView.cellForRow(at: indexPath) as! ScrollVideoAndImageTVC
            if cell.tfEnterMessage.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
                CommonUtilities.shared.showAlert(message:NSLocalizedString(RegexMessage.emptyMsg.rawValue, comment: ""))
            } else {
                let post = self.viewModel.trendsBody[sender.tag]
                guard let myUserId = Store.userDetails?.id, let user2Id = post.userID else { return }
                let roomId = self.getRoomId(userA: String(myUserId), userB: String(user2Id))
                
                guard let postMedia = post.media, let mediatype = post.mediatype else { return }
                
                let msgType = mediatype == 1 ? ChatMessageType.postImage.rawValue : ChatMessageType.postVideo.rawValue
                let mediaType = mediatype == 1 ? ChatMediaMsgType.postImage.rawValue : ChatMediaMsgType.postVideo.rawValue
                
                self.saveAndSendMsg(toUserID: String(user2Id), senderId: String(myUserId), receiverId: String(user2Id), userName: post.username ?? "", userImage: post.userImage ?? "", roomID: roomId, message: cell.tfEnterMessage.text ?? "", msgType: msgType, mediaUrl: postMedia, mediaType: mediaType)
                
                cell.tfEnterMessage.text = ""
                cell.tfEnterMessage.resignFirstResponder()
                cell.btnSend.isHidden = true
                cell.btnReaction.isHidden = false
                cell.btnFrndReq.isHidden = false
                cell.sendCoinBtn.isHidden = true
                CommonUtilities.shared.showToast(message: NSLocalizedString("Message sent", comment: ""),color: AppColors.yellowNew.value,textColor: .black)
                
            }
        }
    }
    
    @objc func btnProfileTapped(_ sender: UITapGestureRecognizer) {
        self.view.endEditing(true)
        guard let point = sender.view?.convert(CGPoint.zero, to: self.tblView) else { return  }
        guard let IndexPath = self.tblView.indexPathForRow(at: point) else { return  }
        guard let cell = self.tblView.cellForRow(at: IndexPath) as? ScrollVideoAndImageTVC else { return  }
        cell.stopPlayer { [weak self] in
            guard let self = self else { return }
            let tag = sender.view?.tag ?? 0
            let index = self.viewModel.trendsBody[tag]
            let stry = UIStoryboard(name: "Main", bundle: nil)
            let vc = stry.instantiateViewController(identifier: "ProfileInfoVC") as! ProfileInfoVC
            vc.hidesBottomBarWhenPushed = true
            vc.profileID = index.userID ?? 0
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @objc func btnSendCoinTapped(_ sender: UIButton) {
        self.view.endEditing(true)
        let point = sender.convert(CGPoint.zero, to: self.tblView)
        guard let IndexPath = self.tblView.indexPathForRow(at: point) else { return  }
        guard let cell = self.tblView.cellForRow(at: IndexPath) as? ScrollVideoAndImageTVC else { return  }
        cell.stopPlayer { [weak self] in
            guard let self = self else { return }
             let userInfo = self.viewModel.trendsBody[sender.tag]
                self.walletViewModel.getWalletAddressOther(userID: (userInfo.userID ?? 0).description,showLoader: true) { [weak self] result in
                    guard let self = self else { return }
                    switch result {
                    case .success(let response):
                        DispatchQueue.main.async {
                            
                                let stry = UIStoryboard(name: "Payments", bundle: nil)
                                guard let vc = stry.instantiateViewController(withIdentifier: "SendCoinToPostVC") as? SendCoinToPostVC else { return }
                                vc.hidesBottomBarWhenPushed = true
                                vc.userDataObj = userInfo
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
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        
        let point = textField.convert(CGPoint.zero, to: self.tblView)
        guard let IndexPath = self.tblView.indexPathForRow(at: point) else { return false }
        
        guard let cell = self.tblView.cellForRow(at: IndexPath) as? ScrollVideoAndImageTVC else { return false }
        
        if let groupId = self.viewModel.trendsBody[IndexPath.row].groupId, groupId != 0 {
            self.showAttachedGroup(groupID: groupId, cell: cell)
            return false
        }
        
        cell.btnSend.isHidden = false
        cell.btnReaction.isHidden = true
        cell.btnFrndReq.isHidden = true
        cell.sendCoinBtn.isHidden = true
        return true
    }
    
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        if textField.text?.isEmpty == true {
            let point = textField.convert(CGPoint.zero, to: self.tblView)
            guard let IndexPath = self.tblView.indexPathForRow(at: point) else { return false }
            guard let cell = self.tblView.cellForRow(at: IndexPath) as? ScrollVideoAndImageTVC else { return false }
            cell.btnSend.isHidden = true
            cell.btnReaction.isHidden = false
            cell.btnFrndReq.isHidden = false
            cell.sendCoinBtn.isHidden = true
        }
        return true
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.text = ""
        let point = textField.convert(CGPoint.zero, to: self.tblView)
        guard let IndexPath = self.tblView.indexPathForRow(at: point) else { return false }
        guard let cell = self.tblView.cellForRow(at: IndexPath) as? ScrollVideoAndImageTVC else { return false }
        cell.btnSend.isHidden = true
        cell.btnReaction.isHidden = false
        cell.btnFrndReq.isHidden = false
        cell.sendCoinBtn.isHidden = true
        textField.resignFirstResponder()
        return true
    }
}



//MARK: - TBL DELEGATE DATASOURCE
extension ScrollVideoAndImageVC : UITableViewDelegate , UITableViewDataSource,  UIScrollViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.viewModel.trendsBody.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ScrollVideoAndImageTVC", for: indexPath) as! ScrollVideoAndImageTVC
        
        //set data
        cell.commentVw.isHidden = self.viewModel.trendsBody[indexPath.row].userID == Store.userDetails?.id ? true : false
        
        cell.tfEnterMessage.placeholder = (self.viewModel.trendsBody[indexPath.row].groupId == 0 || self.viewModel.trendsBody[indexPath.row].groupId == nil) ? NSLocalizedString("Send a message", comment: "") : NSLocalizedString("Tap to view bubble", comment: "")
        
        cell.heightConstraint.constant = self.tblView.frame.size.height
        cell.btnSend.tag = indexPath.row
        cell.btnReaction.tag = indexPath.row
        cell.btnFrndReq.tag = indexPath.row
        cell.sendCoinBtn.tag = indexPath.row
        cell.reportBtn.tag = indexPath.row
        
        cell.sendCoinBtn.addTarget(self, action: #selector(btnSendCoinTapped), for: .touchUpInside)
        cell.btnReaction.addTarget(self, action: #selector(btnReactionAction), for: .touchUpInside)
        cell.btnFrndReq.addTarget(self, action: #selector(btnFrndReqAction), for: .touchUpInside)
        cell.btnSend.addTarget(self, action: #selector(btnSendComment), for: .touchUpInside)
        cell.reportBtn.addTarget(self, action: #selector(btnReportPost), for: .touchUpInside)
        cell.tfEnterMessage.delegate = self
        cell.tfEnterMessage.autocorrectionType = .no
        cell.tfEnterMessage.spellCheckingType = .no        
        cell.keyboardHandling()
        
        // BACK BTN ACTION
        cell.callBackBack = { [weak self] in
            guard let self = self else { return }
            cell.player?.pause()
            cell.playerLayer?.removeFromSuperlayer()
            NotificationCenter.default.removeObserver(cell.self)
            self.navigationController?.popViewController(animated: true)
        }
        
        
        cell.loaderCallBack = { showLoader in
            print("Show loader status is-------",showLoader)
            DispatchQueue.main.async {
                if showLoader {
                    MBProgressHUD.showAdded(to: cell.videoPlayer, animated: true)
                } else {
                    MBProgressHUD.hide(for: cell.videoPlayer, animated: true)
                }
            }
        }
        
        cell.layoutIfNeeded()
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        
        if let feedsCell = cell as? ScrollVideoAndImageTVC {
            feedsCell.tfEnterMessage.text = ""
            print("tf text is ---\(feedsCell.tfEnterMessage.text ?? "")")
            let listing = self.viewModel.trendsBody[indexPath.row]
            if listing.mediatype == 2 {
                if let videoUrlget = listing.media, !videoUrlget.isEmpty {
                    feedsCell.PlayVideo(url: videoUrlget)
                }
            } else  if listing.mediatype == 1{
                if let imgUrlget = listing.media, !imgUrlget.isEmpty {
                    DispatchQueue.main.async {
                        MBProgressHUD.hide(for: feedsCell.videoPlayer, animated: true)
                    }
                    feedsCell.imgThumbNail.isHidden = false
                    feedsCell.player?.pause()
                    feedsCell.playerLayer?.removeFromSuperlayer()
                    feedsCell.imgThumbNail.imageLoad3(imageUrl: imgUrlget)
                }
                
            }
            
            if SocketIOManager.sharedInstance.isConnected() {
                SocketIOManager.sharedInstance.postViewEmitter(postId: listing.id ?? 0)
            } else {
                SocketIOManager.sharedInstance.connectMySocket()
                DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                    SocketIOManager.sharedInstance.postViewEmitter(postId: listing.id ?? 0)
                }
            }
            
        }
        
        
    }
    
    func tableView(_ tableView: UITableView, didEndDisplaying cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        print("cell didEndDisplaying",indexPath.row)
        if let feedsCell = cell as? ScrollVideoAndImageTVC {
            feedsCell.imgThumbNail.isHidden = true
            feedsCell.player?.pause()
            feedsCell.playerLayer?.removeFromSuperlayer()
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard scrollView == tblView else { return }

        for cell in tblView.visibleCells {
            guard let indexPath = tblView.indexPath(for: cell),
                  let postCell = cell as? ScrollVideoAndImageTVC else { continue }

            if isCellFullyVisible(cell) {
                let groupId = viewModel.trendsBody[indexPath.row].groupId ?? 0
                tryShowInstruction(groupId: groupId, cell: postCell)
            }
        }
    }

   // func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
      //  guard scrollView == tblView else { return }

     //   instructionWorkItem?.cancel()

      //  if coachMarksController.isStarted {
      //      coachMarksController.stop(immediately: true)
     //   }
  //  }

    func isCellFullyVisible(_ cell: UITableViewCell) -> Bool {
        let cellRect = tblView.convert(cell.frame, to: tblView.superview)
        return tblView.frame.contains(cellRect)
    }

    
    func checkVisibleCellsForInstruction() {

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {

            for cell in self.tblView.visibleCells {
                guard let indexPath = self.tblView.indexPath(for: cell),
                      let postCell = cell as? ScrollVideoAndImageTVC else { continue }

                if self.isCellFullyVisible(cell) {
                    let groupId = self.viewModel.trendsBody[indexPath.row].groupId ?? 0
                    self.tryShowInstruction(groupId: groupId, cell: postCell)
                    break
                }
            }
        }
    }

    
    
}

extension ScrollVideoAndImageVC {
    
    
    //MARK: - FUNCTION
    private func setUpView() {
        tblView.delegate = self
        tblView.dataSource = self
        tblView.isPagingEnabled = true
        tblView.showsVerticalScrollIndicator = false
        tblView.keyboardDismissMode = .onDrag
        self.setUpInstruction()
        self.viewModel.getPublicTrends()
    }
    
    
    private func bindViewModel() {
        self.viewModel.$trendsState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleTrendsState(state)
            }.store(in: &cancellables)
        
        self.viewModel.$trendsBody
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.tblView.reloadData()
                self.scrollToPost()
                self.checkVisibleCellsForInstruction()
            }
            .store(in: &cancellables)
        
        
        self.viewModel.$reportState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleReportState(state)
            }.store(in: &cancellables)
        
        
        
        
    }
    
    private func handleTrendsState(_ state: AppState<HomeListModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.showLoadingIndicator()
        case .success:
            self.hideLoadingIndicator()
            self.viewModel.shuffleTrendsListing(index: self.index)
            self.tblView.reloadData()
        case .failure(let error):
            print("error",error)
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
            self.navigationController?.popViewController(animated: true)
        default: break
            
        }
    }
    
    private func handleReportState(_ state: AppState<NewCommonModel>) {
        switch state {
        case .loading:
            print("Report API Loading started")
            self.showLoadingIndicator()
        case .success(_):
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Your report has been received and will be reviewed by our team.", comment: ""))
        case .failure(let error):
            print("Report error--",error.localizedDescription)
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default : break
            
        }
        
    }
    
    
    private func scrollToPost() {
        guard let postID = self.postId else { return }

        DispatchQueue.main.async {
            self.tblView.layoutIfNeeded()
            
            if let postIndex = self.viewModel.trendsBody.firstIndex(where: { $0.id == postID }) {
                let indexPath = IndexPath(row: postIndex, section: 0)

                if self.tblView.numberOfRows(inSection: 0) > postIndex {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                        self.tblView.scrollToRow(at: indexPath, at: .middle, animated: false)
                    }
                }
            }
        }
    }


    
}


extension ScrollVideoAndImageVC {
    
    
    private func getRoomId(userA: String, userB: String) -> String {
        let sorted = [userA, userB].sorted()
        return "chat_\(sorted[0])_\(sorted[1])"
    }
    
    private func saveAndSendMsg(toUserID: String, senderId: String, receiverId: String, userName: String ,userImage: String, roomID: String, message: String, msgType: Int, mediaUrl: String, mediaType: Int16) {
        let msgID = UUID().uuidString
        let timestamp = Int64(Date().timeIntervalSince1970)
        
        
        CoreDataHelper.shared.backgroundSaveMessage(msgId: msgID, toUserID: toUserID, senderId: senderId, receiverId: receiverId, userName: userName, userImage: userImage, roomID: roomID, text: message, isSentByMe: true, msgType: msgType, timestamp: timestamp, replyToId: "", mediaPostUrl: mediaUrl, chatMediaType: mediaType) { _ in }
        
        
        self.sendMailBoxMedia(msgID: msgID, roomId: roomID, senderId: senderId, receiverId: receiverId, messageType: msgType, message: message, mediaUrl: mediaUrl, extensionStr: msgType == 1 ? ".png" : ".mp4" , timestamp: timestamp, replyToId: "")
        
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
extension ScrollVideoAndImageVC {
    
    private func showAttachedGroup(groupID: Int, cell: ScrollVideoAndImageTVC?) {
       
            let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "JoinGroupPopUpVC") as? JoinGroupPopUpVC else { return }
            vc.groupID = groupID
            vc.callBack = { [weak self] resuestType, groupData in
                guard let self = self else { return }
                switch resuestType {
                case .limitExceed :
                    CommonUtilities.shared.showAlert(message: NSLocalizedString("Maximum 100 users can join this group", comment: ""))
                case .joinGroup:
                    self.goToGroupChat(info: groupData, cell: cell)
                case .requestGroup:
                    CommonUtilities.shared.showAlert(message: NSLocalizedString("Request sent successfully", comment: ""))
                case .openChat:
                    self.goToGroupChat(info: groupData, cell: cell)
                }
            }
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            self.present(vc, animated: true)
        
    }
    
    private func goToGroupChat(info: GroupInfoBody?, cell: ScrollVideoAndImageTVC?) {
        if let groupInfo = info, let groupId =  groupInfo.id {
            cell?.player?.pause()
            let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupChatVC") as? GroupChatVC else { return }
            vc.groupId =  groupId
            vc.groupImg = groupInfo.image ?? ""
            vc.groupName = groupInfo.name ?? appName
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    
}
