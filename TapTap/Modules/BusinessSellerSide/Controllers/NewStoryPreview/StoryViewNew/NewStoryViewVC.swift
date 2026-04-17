//
//  NewStoryViewVC.swift
//  TapTap
//
//  Created by cqlm2 on 29/05/25.
//

import UIKit
import MBProgressHUD
import AVKit
import Combine
import Instructions

class NewStoryViewVC: UIViewController, UITextFieldDelegate {
    
    //MARK: - OUTLETS
    @IBOutlet weak var collView: UICollectionView!
    
    //MARK: - VARIABLES
    private var mailBoxVM = EncrpMailBoxViewModel()
    private var walletViewModel = WalletViewModel()
    private var viewModel = HomeListViewModel()
    private var cancellables = Set<AnyCancellable>()
    var coachMarksController = CoachMarksController()
    var coachTargetView: (UIView?, UIView?, UIView?, UIView?)
    var instructionWorkItem: DispatchWorkItem?
    var index = 0
    var storyId : Int?
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpInstruction()
        self.bindViewModel()
        self.setUpView()
    }
    
    
    deinit {
        print("NewStoryViewVC deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        self.dismiss(animated: true)
    }
    
    
    @objc func btnShareStoryAction(_ sender: UIButton) {
        self.view.endEditing(true)
                let storyObj = self.viewModel.showsBody[sender.tag]
                let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                guard let vc = storyBoard.instantiateViewController(withIdentifier: "ShareMediaVC") as? ShareMediaVC else { return }
                vc.modalPresentationStyle = .pageSheet
                vc.shareMedia = .story(storyObj)
                if let sheet = vc.sheetPresentationController {
                    sheet.detents = [.medium()]
                    sheet.prefersGrabberVisible = true
                }
                self.present(vc, animated: true, completion: nil)
        
    }
    
    @objc func btnReactionAction(_ sender: UIButton) {
        self.view.endEditing(true)
        let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "EmojiPopupVc") as? EmojiPopupVc else { return }
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.callBack = { [weak self] reaction in
            guard let self = self else { return }
            
            let storyObj = self.viewModel.showsBody[sender.tag]
            
            guard let myUserId = Store.userDetails?.id, let user2Id = storyObj.user?.id else { return }
            let roomId = self.getRoomId(userA: String(myUserId), userB: String(user2Id))
            
            guard let storyMedia = storyObj.media, let mediatype = storyObj.type else { return }
            
            let msgType = mediatype == 1 ? ChatMessageType.storyImage.rawValue : ChatMessageType.storyVideo.rawValue
            let mediaType = mediatype == 1 ? ChatMediaMsgType.storyImage.rawValue : ChatMediaMsgType.storyVideo.rawValue
            
            self.saveAndSendMsg(toUserID: String(user2Id), senderId: String(myUserId), receiverId: String(user2Id), userName: storyObj.user?.username ?? "", userImage: storyObj.user?.image ?? "", roomID: roomId, message: reaction, msgType: msgType, mediaUrl: storyMedia, mediaType: mediaType)
            
            CommonUtilities.shared.showToast(message: NSLocalizedString("Reaction sent", comment: ""),color: AppColors.yellowNew.value,textColor: .black)

        }
        self.present(vc, animated: true)
    }
    
    @objc func btnSendCoinAction(_ sender: UIButton) {
        
        self.view.endEditing(true)
        let point = sender.convert(CGPoint.zero, to: self.collView)
        if let indexPath = collView.indexPathForItem(at: point) {
            guard let cell = collView.cellForItem(at: indexPath) as? NewStoryViewCVC else { return }
            cell.stopPlayer {
                let userInfo = self.viewModel.showsBody[sender.tag]
                self.walletViewModel.getWalletAddressOther(userID: String(userInfo.user?.id ?? 0),showLoader: true) { [weak self] result in
                    guard let self = self else { return }
                    switch result {
                    case .success(let response):
                        DispatchQueue.main.async {
                            
                            DispatchQueue.main.async {
                                if let user = userInfo.user {
                                    let stry = UIStoryboard(name: "Payments", bundle: nil)
                                    guard let vc = stry.instantiateViewController(withIdentifier: "SendCoinToPostVC") as? SendCoinToPostVC else { return }
                                    vc.hidesBottomBarWhenPushed = true
                                    let obj = HomeListModelBody(userID: user.id ?? 0, username: user.username ?? "", userImage: (userImageURL)+(user.image ?? ""))
                                    vc.userDataObj = obj
                                    vc.storyId = userInfo.id ?? 0
                                    vc.otherUserWalletAddress = response.igscoinWallet
                                    self.navigationController?.pushViewController(vc, animated: true)
                                }
                                
                            }
                        }
                        
                    case .failure(let error):
                        DispatchQueue.main.async {
                            DispatchQueue.main.async {
                                CommonUtilities.shared.showAlert(message: NSLocalizedString("No wallet found", comment: ""))
                                print(error.localizedDescription)
                            }
                        }
                    }
                }
            }
        }
    }
    
    @objc func btnReportPost(_ sender: UIButton) {
        if let postID = self.viewModel.showsBody[sender.tag].id {
            let optionMenu = UIAlertController(title: NSLocalizedString("Report", comment: ""), message: NSLocalizedString("Why are you reporting this story?", comment: ""), preferredStyle: .alert)
            
            let _ = optionMenu.addAction(UIAlertAction.init(title: "Nudity or sexual activity", style: .default, handler: { (action) in
                
                self.viewModel.reportPost(postId: postID, comment: "Nudity or sexual activity", type: 2)
                
                
            }))
            
            let _ =  optionMenu.addAction(UIAlertAction.init(title: "Language that incite hatred", style: .default, handler: { (action) in
                self.viewModel.reportPost(postId: postID, comment: "Language that incite hatred", type: 2)
                
            }))
            
            let _ = optionMenu.addAction(UIAlertAction.init(title: "Dangerous organizations", style: .default, handler: { (action) in
                self.viewModel.reportPost(postId: postID, comment: "Dangerous organizations", type: 2)
                
            }))
            
            let _ =  optionMenu.addAction(UIAlertAction.init(title: "Bullying or harassment", style: .default, handler: { (action) in
                self.viewModel.reportPost(postId: postID, comment: "Bullying or harassment", type: 2)

            }))
            
            let _ =  optionMenu.addAction(UIAlertAction.init(title: "Intellectual property infringement", style: .default, handler: { (action) in
                self.viewModel.reportPost(postId: postID, comment: "Intellectual property infringement", type: 2)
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
        
        let point = sender.convert(CGPoint.zero, to: collView)
        
        if let indexPath = collView.indexPathForItem(at: point) {
            guard let cell = collView.cellForItem(at: indexPath) as? NewStoryViewCVC else { return }

            if cell.tfEnterMessage.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
                CommonUtilities.shared.showAlert(message:NSLocalizedString(RegexMessage.emptyMsg.rawValue, comment: ""))
            } else {
                
                let storyObj = self.viewModel.showsBody[sender.tag]
                
                guard let myUserId = Store.userDetails?.id, let user2Id = storyObj.user?.id else { return }
                let roomId = self.getRoomId(userA: String(myUserId), userB: String(user2Id))
                
                guard let storyMedia = storyObj.media, let mediatype = storyObj.type else { return }
                
                let msgType = mediatype == 1 ? ChatMessageType.storyImage.rawValue : ChatMessageType.storyVideo.rawValue
                let mediaType = mediatype == 1 ? ChatMediaMsgType.storyImage.rawValue : ChatMediaMsgType.storyVideo.rawValue
                
                self.saveAndSendMsg(toUserID: String(user2Id), senderId: String(myUserId), receiverId: String(user2Id), userName: storyObj.user?.username ?? "", userImage: storyObj.user?.image ?? "", roomID: roomId, message: cell.tfEnterMessage.text ?? "", msgType: msgType, mediaUrl: storyMedia, mediaType: mediaType)
                
                cell.tfEnterMessage.text = ""
                cell.tfEnterMessage.resignFirstResponder()
                cell.btnSend.isHidden = true
                cell.btnReaction.isHidden = false
                cell.btnSendCoin.isHidden = true
                cell.btnShareStory.isHidden = false
                CommonUtilities.shared.showToast(message: NSLocalizedString("Message sent", comment: ""),color: AppColors.yellowNew.value,textColor: .black)
            }
        }
    }
    
    @objc func btnProfileTapped(_ sender: UITapGestureRecognizer) {
        guard let point = sender.view?.convert(CGPoint.zero, to: self.collView) else { return  }
        guard let IndexPath = self.collView.indexPathForItem(at: point) else { return  }
        guard let cell = self.collView.cellForItem(at: IndexPath) as? NewStoryViewCVC else { return  }
        cell.stopPlayer {
            let tag = sender.view?.tag ?? 0
            let stry = UIStoryboard(name: "Main", bundle: nil)
            let vc = stry.instantiateViewController(identifier: "ProfileInfoVC") as! ProfileInfoVC
            vc.hidesBottomBarWhenPushed = true
            vc.profileID = self.viewModel.showsBody[tag].user?.id ?? 0
            self.navigationController?.pushViewController(vc, animated: true)
        }
        
    }
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        let point = textField.convert(CGPoint.zero, to: self.collView)
        guard let IndexPath = self.collView.indexPathForItem(at: point) else { return false }
        guard let cell = self.collView.cellForItem(at: IndexPath) as? NewStoryViewCVC else { return false }
        cell.btnSend.isHidden = false
        cell.btnReaction.isHidden = true
        cell.btnShareStory.isHidden = true
        cell.btnSendCoin.isHidden = true
        return true
    }
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        if textField.text?.isEmpty == true {
            let point = textField.convert(CGPoint.zero, to: self.collView)
            guard let IndexPath = self.collView.indexPathForItem(at: point) else { return false }
            guard let cell = self.collView.cellForItem(at: IndexPath) as? NewStoryViewCVC else { return false }
            cell.btnSend.isHidden = true
            cell.btnReaction.isHidden = false
            cell.btnShareStory.isHidden = false
            cell.btnSendCoin.isHidden = true
        }
        return true
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.text = ""
        let point = textField.convert(CGPoint.zero, to: self.collView)
        guard let IndexPath = self.collView.indexPathForItem(at: point) else { return false }
        guard let cell = self.collView.cellForItem(at: IndexPath) as? NewStoryViewCVC else { return false }
        cell.btnSend.isHidden = true
        cell.btnReaction.isHidden = false
        cell.btnShareStory.isHidden = false
        cell.btnSendCoin.isHidden = true
        textField.resignFirstResponder()
        return true
    }
}


extension NewStoryViewVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.viewModel.showsBody.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "NewStoryViewCVC", for: indexPath) as? NewStoryViewCVC else { return UICollectionViewCell() }
        
        cell.storyData = self.viewModel.showsBody[indexPath.row]
        cell.commentVw.isHidden = self.viewModel.showsBody[indexPath.row].user?.id == Store.userDetails?.id ? true : false
      //  cell.heightConstraint.constant = self.collView.frame.size.height
        cell.btnSend.tag = indexPath.row
        cell.btnReaction.tag = indexPath.row
        cell.btnShareStory.tag = indexPath.row
        cell.btnSendCoin.tag =  indexPath.row
        cell.btnReport.tag = indexPath.row
        
        cell.btnShareStory.addTarget(self, action: #selector(btnShareStoryAction), for: .touchUpInside)
        cell.btnReaction.addTarget(self, action: #selector(btnReactionAction), for: .touchUpInside)
        cell.btnSendCoin.addTarget(self, action: #selector(btnSendCoinAction), for: .touchUpInside)
        cell.btnSend.addTarget(self, action: #selector(btnSendComment), for: .touchUpInside)
        cell.btnReport.addTarget(self, action: #selector(btnReportPost), for: .touchUpInside)
        cell.tfEnterMessage.delegate = self
        cell.tfEnterMessage.autocorrectionType = .no
        cell.tfEnterMessage.spellCheckingType = .no
        // translateText(text: listData?[indexPath.row].username ?? "", lbl: cell.userName)
        cell.userName.text = self.viewModel.showsBody[indexPath.row].user?.username ?? ""
        cell.imgUser.imageLoad2(imageUrl:(userImageURL)+(self.viewModel.showsBody[indexPath.row].user?.image ?? ""))
        cell.imgUser.isUserInteractionEnabled = true
        cell.imgUser.tag = indexPath.row
        let gesture = UITapGestureRecognizer(target: self, action: #selector(btnProfileTapped(_:)))
        cell.imgUser.addGestureRecognizer(gesture)
        cell.keyboardHandling()
        
        // BACK BTN ACTION
        cell.callBackBack = {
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
        
        self.tryShowInstruction(cell: cell)
        
        cell.layoutIfNeeded()
        
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        
        if let feedsCell = cell as? NewStoryViewCVC {
            feedsCell.tfEnterMessage.text = ""
            print("tf text is ---\(feedsCell.tfEnterMessage.text ?? "")")
            let listing = self.viewModel.showsBody[indexPath.row]
            if listing.type == 2 {
                if let videoUrlget = listing.media, !videoUrlget.isEmpty {
                    feedsCell.PlayVideo(url: videoUrlget)
                }
            } else  if listing.type == 1 {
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
            
            if listing.user?.id != Store.userDetails?.id {
                if SocketIOManager.sharedInstance.isConnected() {
                    SocketIOManager.sharedInstance.postViewEmitter(postId: listing.id ?? 0,type: 2)
                } else {
                    SocketIOManager.sharedInstance.connectMySocket()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                        SocketIOManager.sharedInstance.postViewEmitter(postId: listing.id ?? 0,type: 2)
                    }
                }
            }
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didEndDisplaying cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        print("cell didEndDisplaying",indexPath.row)
        if let feedsCell = cell as? NewStoryViewCVC {
            
            feedsCell.imgThumbNail.isHidden = true
            feedsCell.player?.pause()
            feedsCell.playerLayer?.removeFromSuperlayer()
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.frame.size.width, height: collectionView.frame.size.height)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
}
extension NewStoryViewVC {
    
    //MARK: - FUNCTION
    private func setUpView() {
        collView.showsVerticalScrollIndicator = false
        collView.delegate = self
        collView.dataSource = self
        collView.isPagingEnabled = true
        collView.keyboardDismissMode = .onDrag
        viewModel.getPrivateShows()
    }
    
    private func bindViewModel() {
        self.viewModel.$showsState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleShowsState(state)
            }.store(in: &cancellables)
        
        
        self.viewModel.$showsBody
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.collView.reloadData()
            }
            .store(in: &cancellables)
        
        
        self.viewModel.$reportState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleReportState(state)
            }.store(in: &cancellables)
        
        
    }
    
    private func handleShowsState(_ state: AppState<StoryListingModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.showLoadingIndicator()
        case .success(_):
            self.hideLoadingIndicator()
            
            if self.accessibilityHint == "home" {
                self.viewModel.shufflePrivateShows(userId: self.index)
            } else {
                self.viewModel.serializePrivateShows(index: self.index)
            }
            
            self.collView.reloadData()
            self.scrollToStory()
        case .failure(let error):
            print("error",error)
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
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
    
    
    private func scrollToStory() {
        guard let storyId = self.storyId else { return }

        DispatchQueue.main.async {
            if let storyIndex = self.viewModel.showsBody.firstIndex(where: { $0.id == storyId }) {
                let indexPath = IndexPath(item: storyIndex, section: 0)

                if self.collView.numberOfItems(inSection: 0) > storyIndex {
                    self.collView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: false)
                }
            }
        }
    }

    
    
}

extension NewStoryViewVC {
    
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
