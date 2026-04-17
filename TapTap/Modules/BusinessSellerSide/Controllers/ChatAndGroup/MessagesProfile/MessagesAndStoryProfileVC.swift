//
//  MessagesAndStoryProfileVC.swift
//  TapTap
//
//  Created by cql136 on 28/07/22.
//

import UIKit
import SkeletonView
import MBProgressHUD
import Kingfisher
import AgoraRtmKit
import Combine
import Instructions

class MessagesAndStoryProfileVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tfSearch: UITextField!
    @IBOutlet weak var chatTableView: UITableView!
    @IBOutlet weak var storyCollectionView: UICollectionView!
    @IBOutlet weak var btnSelectContact: UIButton!
    @IBOutlet weak var storyVw: UIView!
    @IBOutlet weak var searchVw: UIView!
    @IBOutlet weak var btnMsgRequest: UIButton!
    @IBOutlet weak var reqCountVw: UIView!
    @IBOutlet weak var reqCountLbl: UILabel!
    @IBOutlet weak var sgmntCntrl: MultilineSegmentedControl!
    @IBOutlet weak var frndReqCountVw: UIView!
    @IBOutlet weak var btnAddStory: UIButton!
    @IBOutlet weak var btnContacts: UIButton!
    @IBOutlet weak var btnfrndReq: UIButton!
    @IBOutlet weak var sortCallLogsVw: UIView!
    @IBOutlet weak var groupCatCollVw: UICollectionView!
    @IBOutlet weak var groupCatHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var groupSgmntBgVw: UIView!
    @IBOutlet weak var myBubblesBtn: UIButton!
    @IBOutlet weak var publicBubblesBtn: UIButton!
    @IBOutlet weak var groupFilterBtn: UIButton!
    @IBOutlet weak var groupSgmntStackView: UIView!
    @IBOutlet weak var groupSgmntInnerView: UIView!
    
    //MARK: - VARIABLES
    enum chatListType: String {
        case userChat
        case groupChat
        case callLogs
    }
    
    private var selectedGroupInfo: (Int, String, String)?
    private var viewModel = ChatViewModel()
    private var groupVM = GroupChatViewModel()
    private var listBody = [StoryListingModelBody]()
    private var callLogsBody: [CallLogsModel]?
    private var filterCallLogsBody: [CallLogsModel]?
    private var userEntity = [UserEntity]()
    private var filterUserEntity = [UserEntity]()
    private var cancellables = Set<AnyCancellable>()
    var coachMarksController = CoachMarksController()
    var highlightGlowLayer: CALayer?
    weak var overlayViewRef: UIView?
    
    let colorsArray = [#colorLiteral(red: 1, green: 1, blue: 1, alpha: 1), #colorLiteral(red: 1, green: 0.7803921569, blue: 0.2745098039, alpha: 1), #colorLiteral(red: 0.9607843137, green: 0.7176470588, blue: 0.7450980392, alpha: 1), #colorLiteral(red: 0.5960784314, green: 0.631372549, blue: 0.9450980392, alpha: 1), #colorLiteral(red: 0.2745098174, green: 0.4862745106, blue: 0.1411764771, alpha: 1), #colorLiteral(red: 0.9254902005, green: 0.2352941185, blue: 0.1019607857, alpha: 1)]
    var mediaInfo: ImageStructInfo?
    var listType: chatListType = .userChat
    var selectedCategoryIndex = -1
    var categoryFilter: String?
    var subCategoryFilter: String?
    var catListNameArr = ["Social", "Business", "Hobbies", "Education", "Community", "Marketplace", "General"]
    var catListIconArr = ["SocialCat", "work_businessCat", "interest_hobbiesCat", "EducationCat", "community_group_cat", "marketplaceCat", "generalCat"]
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setup()
        self.bindViewModel()
        UIApplication.shared.applicationIconBadgeNumber = 0
        sgmntCntrl.removeSegment(at: 2, animated: false)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if self.tabBarController?.tabBar.isHidden == true {
            self.tabBarController?.tabBar.isHidden = false
        }
        
        self.getChatUserList()
        self.storyApiCall()
        self.setGroupButtons(button1: self.myBubblesBtn, button2: self.publicBubblesBtn)
        self.callGroupListAPI(type: 1)
        if Reachability.isConnectedToNetwork() {
            if SocketIOManager.sharedInstance.isConnected() {
                self.setSocketData()
                self.callLogsListener()
                self.setupCallingListener()
            } else {
                SocketIOManager.sharedInstance.connectMySocket()
                self.userConnectListener()
            }
        } else {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(noInternetConnection, comment: ""))
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(appMovedToForeground), name: UIApplication.willEnterForegroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.videoCallStatus(notification:)), name: Notification.Name("videoCallStatus"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(chatPushPresent(_:)), name: Notification.Name("WebRTCChatPush"), object: nil)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        ForceUpdateManager.shared.checkForUpdate()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self)
        self.categoryFilter = nil
        self.subCategoryFilter = nil
        self.stopInstruction()
    }
    
    deinit {
        print("MessagesAndStoryProfileVC deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    @objc func chatPushPresent(_ notification: Notification) {
        guard let info = notification.userInfo, let senderName = info["userName"] as? String, let senderId = info["userId"] as? Int  else { return }
        let senderImage = ((userImageURL) + (info["userImage"] as? String ?? ""))
        let myUserId = Store.userDetails?.id?.description ?? "0"
        let otherUserId = String(senderId)
        let sorted = [myUserId, otherUserId].sorted()
        let roomId = "chat_\(sorted[0])_\(sorted[1])"
        let _ = CoreDataHelper.shared.viewContextGetOrCreateUser(toUserID: otherUserId, roomId: roomId, name: senderName, profileImage: senderImage, lastMessage: "Tap to view message")
        self.getChatUserList()
    }
    
    @objc func videoCallStatus(notification: Notification) {
        if let data = notification.object as? [String: Any] {
            if let result = data["videoCallStatus"] as? Bool {
                if result == false {
                    SocketIOManager.sharedInstance.changeCallStatusEmitter()
                }
            }
        }
    }
    
    @objc func appMovedToForeground() {
        print("appMovedToForeground")
        ForceUpdateManager.shared.checkForUpdate()
    }
    
    //MARK: - ACTION
    
    @IBAction func btnMsgRequestAction(_ sender: UIButton){
        let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
        guard let vc = stry.instantiateViewController(withIdentifier: "FriendRequestVC") as? FriendRequestVC else { return }
        vc.hidesBottomBarWhenPushed = true
        vc.accessibilityHint = "MsgReq"
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
    
    @IBAction func segementAction(_ sender: UISegmentedControl) {
        self.tfSearch.text = ""
        self.categoryFilter = nil
        self.subCategoryFilter = nil
        self.tfSearch.resignFirstResponder()
        self.userEntity = filterUserEntity
        self.callLogsBody = filterCallLogsBody
        self.chatTableView.backgroundView = nil
        switch sender.selectedSegmentIndex {
        case 0 :
            self.listType = .userChat
            self.getChatUserList()
            self.sortCallLogsVw.isHidden = true
            self.chatTableView.reloadData()
            self.btnSelectContact.isHidden = false
            self.hideCategoryView()
        case 1 :
            self.listType = .groupChat
            self.setGroupButtons(button1: self.myBubblesBtn, button2: self.publicBubblesBtn)
            self.callGroupListAPI(type: 1)
            let isShown = UserDefaults.standard.object(forKey: "isShowInstruction") as? Bool ?? false
            if !isShown {
                self.setUpInstruction { [weak self] in
                    self?.startInstruction()
                }
            }
            
        case 2 :
            self.listType = .callLogs
            self.sortCallLogsVw.isHidden = false
            self.btnSelectContact.isHidden = true
            self.chatTableView.showAnimatedGradientSkeleton()
            self.hideCategoryView()
            SocketIOManager.sharedInstance.callLogsEmitter()
        default : break
        }
    }
    
    @IBAction func myBubbleAction(_ sender: UIButton) {
        self.setGroupButtons(button1: self.myBubblesBtn, button2: self.publicBubblesBtn)
        self.tfSearch.text = ""
        self.categoryFilter = nil
        self.subCategoryFilter = nil
        self.tfSearch.resignFirstResponder()
        self.selectedCategoryIndex = -1
        self.groupVM.filterGroupListBody(category: nil, subCategory: nil, searchKeyword: nil)
        self.groupCatCollVw.reloadData()
        self.chatTableView.reloadData()
        self.setNoData(count: self.groupVM.groupListBody.count)
        self.callGroupListAPI(type: 1)
    }
    
    @IBAction func publicBubbleAction(_ sender: UIButton) {
        self.setGroupButtons(button1: self.publicBubblesBtn, button2: self.myBubblesBtn)
        self.tfSearch.text = ""
        self.categoryFilter = nil
        self.subCategoryFilter = nil
        self.tfSearch.resignFirstResponder()
        self.selectedCategoryIndex = -1
        self.groupVM.filterGroupListBody(category: nil, subCategory: nil, searchKeyword: nil)
        self.groupCatCollVw.reloadData()
        self.chatTableView.reloadData()
        self.setNoData(count: self.groupVM.groupListBody.count)
        self.callGroupListAPI(type: 2)
    }
    
    
    @IBAction func groupFilterAction(_ sender: UIButton) {
        self.view.endEditing(true)
        self.tfSearch.resignFirstResponder()
        self.selectedCategoryIndex = -1
        self.groupCatCollVw.reloadData()
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupCategoryVC") as? GroupCategoryVC else { return }
        vc.screenType = .category
        vc.categoryName = self.categoryFilter ?? ""
        vc.hidesBottomBarWhenPushed = true
        vc.accessibilityHint = "chat"
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overFullScreen
        vc.callBack = { [weak self] groupCatName in
            guard let self = self else { return }
            self.categoryFilter = groupCatName
            self.openSubCategory()
        }
        
        vc.callBackClear = { [weak self] in
            guard let self = self else { return }
            self.tfSearch.text = ""
            self.categoryFilter = nil
            self.subCategoryFilter = nil
            self.groupVM.filterGroupListBody(category: nil, subCategory: nil, searchKeyword: nil)
            self.chatTableView.reloadData()
            self.setNoData(count: self.groupVM.groupListBody.count)
        }
        self.present(vc, animated: true)
        
    }
    
    private func openSubCategory() {
        
        guard let category = self.categoryFilter, !category.isEmpty else { return }
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupCategoryVC") as? GroupCategoryVC else { return }
        vc.screenType = .subCategory
        vc.categoryName = self.categoryFilter ?? ""
        vc.subCategoryName = self.subCategoryFilter ?? ""
        vc.hidesBottomBarWhenPushed = true
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overFullScreen
        vc.callBack = { [weak self] groupSubCatName in
            guard let self = self else { return }
            self.subCategoryFilter = groupSubCatName
            self.groupVM.filterGroupListBody(category: self.categoryFilter, subCategory: self.subCategoryFilter,searchKeyword: self.tfSearch.text ?? "")
            self.chatTableView.reloadData()
            self.setNoData(count: self.groupVM.groupListBody.count)
        }
        self.present(vc, animated: true)
        
    }
    
    
    @IBAction func btnInviteAction(_ sender: UIButton) {
        guard let vc = self.storyboard?.instantiateViewController(withIdentifier: "InviteUserVC") as? InviteUserVC else { return }
        self.tfSearch.text = ""
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnCameraAction(_ sender: UIButton) {
        self.openMediaOptions()
    }
    
    @IBAction func btnFriendReqAction(_ sender: UIButton) {
        let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
        guard let vc = stry.instantiateViewController(withIdentifier: "FriendRequestVC") as? FriendRequestVC else { return }
        vc.hidesBottomBarWhenPushed = true
        vc.accessibilityHint = "tabFriendReq"
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    
    @IBAction func btnSelectContact(_ sender: UIButton) {
        guard let vc = storyboard?.instantiateViewController(withIdentifier: "SelectContactVC") as? SelectContactVC else { return }
        self.tfSearch.text = ""
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
}

extension MessagesAndStoryProfileVC: SkeletonCollectionViewDataSource {
    
    func collectionSkeletonView(_ skeletonView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 5
    }
    
    func collectionSkeletonView(_ skeletonView: UICollectionView, cellIdentifierForItemAt indexPath: IndexPath) -> ReusableCellIdentifier {
        return "MessagesStoryCVC"
    }
    
}

//MARK: - EXTENSION COLLECTIONVIEW DELEGATE DATASOURCE FLOWLAYOUT
extension MessagesAndStoryProfileVC : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == storyCollectionView {
            return listBody.count == 0 ? 1 : listBody.count
        } else {
            return catListNameArr.count
        }
        
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == storyCollectionView {
            guard let cell = storyCollectionView.dequeueReusableCell(withReuseIdentifier: "MessagesStoryCVC", for: indexPath) as? MessagesStoryCVC else { return UICollectionViewCell() }
            
            cell.callBackbtn = { [weak self] in
                self?.openMediaOptions()
            }
            
            if listBody.count == 0 {
                cell.storyProfileImage.imageLoad3(imageUrl: Store.userDetails?.image ?? "")
                cell.btnAdd.isHidden = false
                cell.storyLable.text = NSLocalizedString("My status", comment: "")
                cell.addStoryBorder(storyCount: (1),color: .white)
                
            } else {
                cell.storyLable.text = listBody[indexPath.row].user?.id == Store.userDetails?.id  ? NSLocalizedString("My status", comment: "") : listBody[indexPath.row].user?.username ?? ""
                cell.storyProfileImage.imageLoad3(imageUrl: listBody[indexPath.row].user?.image ?? "")
                cell.addStoryBorder(storyCount: (listBody[indexPath.row].stories?.count ?? 0),color: colorsArray[indexPath.row % colorsArray.count])
                
                cell.btnAdd.isHidden = listBody[indexPath.row].user?.id == Store.userDetails?.id ? false : true
                
            }
            return cell
        } else {
            let cell = groupCatCollVw.dequeueReusableCell(withReuseIdentifier: "GroupCatListCVC", for: indexPath) as! GroupCatListCVC
            cell.catNameLbl.text = catListNameArr[indexPath.row]
            cell.catImgVw.image = UIImage(named: catListIconArr[indexPath.row])
            cell.bgVw.alpha = selectedCategoryIndex == indexPath.row ? 0.4 : 1.0
            return cell
        }
        
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if collectionView == storyCollectionView {
            return CGSize(width: (storyCollectionView.bounds.width / 2) - 10, height: storyCollectionView.bounds.height)
        } else {
            let width = max(groupCatCollVw.bounds.width, 1)
            let itemWidth = max((width / 4) - 4, 1)
            let size = CGSize(width: itemWidth, height: groupCatCollVw.bounds.height)
            return size
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return collectionView == storyCollectionView ? 10 : 4
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return collectionView == storyCollectionView ? 10 : 4
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == storyCollectionView {
            if listBody.count == 0 || listBody[indexPath.row].stories?.first?.media == "" {
                self.openMediaOptions()
            } else  {
                if indexPath.row == 0 {
                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                    guard let vc = storyBoard.instantiateViewController(withIdentifier: "ShowMyStoryVC") as? ShowMyStoryVC else {  return  }
                    vc.hidesBottomBarWhenPushed = true
                    self.navigationController?.pushViewController(vc, animated: true)
                } else {
                    
                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                    guard let vc = storyBoard.instantiateViewController(withIdentifier: "NewStoryViewVC") as? NewStoryViewVC else { return }
                    vc.index = listBody[indexPath.row].user?.id ?? 0
                    vc.accessibilityHint = "home"
                    vc.hidesBottomBarWhenPushed = true
                    self.navigationController?.pushViewController(vc, animated: true)
                }
            }
        } else {
            self.categoryFilter = nil
            self.subCategoryFilter = nil
            self.selectedCategoryIndex = self.selectedCategoryIndex == indexPath.row ? -1 : indexPath.row
            let filterText = self.selectedCategoryIndex == indexPath.row ? catListNameArr[indexPath.row] : ""
            self.categoryFilter = filterText
            self.groupVM.filterGroupListBody(category: self.categoryFilter, subCategory: nil, searchKeyword: self.tfSearch.text ?? "")
            self.groupCatCollVw.reloadData()
            self.chatTableView.reloadData()
            self.setNoData(count: self.groupVM.groupListBody.count)
        }
    }
    
}

extension MessagesAndStoryProfileVC : SkeletonTableViewDelegate, SkeletonTableViewDataSource {
    
    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> ReusableCellIdentifier {
        return (listType == .userChat) ? "MessageProfileTVC" : (listType == .callLogs) ? "CallLogsTVC" : "MyGroupsTVC"
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 6
    }
}

//MARK: - EXTENSION TABLEVIEW DELEGATE , DATASOURCE
extension MessagesAndStoryProfileVC : UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if listType == .userChat {
            
            if (self.userEntity.count) == 0 {
                tableView.setNoDataMessage(NSLocalizedString("No chat found", comment: ""), txtColor: .white)
            } else {
                tableView.backgroundView = nil
            }
            
            return self.userEntity.count
        } else if listType == .callLogs {
            if (callLogsBody?.count ?? 0) == 0 {
                tableView.setNoDataMessage(NSLocalizedString("No call logs found", comment: ""), txtColor: .white)
            } else {
                tableView.backgroundView = nil
            }
            
            return self.callLogsBody?.count ?? 0
        } else {
            
            return self.groupVM.groupListBody.count
        }
        
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 96
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if listType == .userChat {
            guard let cell = chatTableView.dequeueReusableCell(withIdentifier: "MessageProfileTVC") as? MessageProfileTVC else { return  UITableViewCell() }
            cell.messageListing = self.userEntity[indexPath.row]
            cell.profileImg.isUserInteractionEnabled = true
            let gesture = UITapGestureRecognizer(target: self, action: #selector(profileTap))
            cell.profileImg.addGestureRecognizer(gesture)
            return cell
        } else if listType == .callLogs {
            guard let cell = chatTableView.dequeueReusableCell(withIdentifier: "CallLogsTVC") as? CallLogsTVC else { return  UITableViewCell() }
            cell.callLogListing = self.callLogsBody?[indexPath.row]
            return cell
        } else {
            guard let cell = chatTableView.dequeueReusableCell(withIdentifier: "MyGroupsTVC") as? MyGroupsTVC else { return  UITableViewCell() }
            cell.listing = self.groupVM.groupListBody[indexPath.row]
            cell.btnJoin.isUserInteractionEnabled = false
            // cell.btnJoin.tag = indexPath.row
            //cell.btnJoin.addTarget(self, action: #selector(btnJoinGroup(_:)), for: .touchUpInside)
            return cell
        }
    }
    
    @objc func btnJoinGroup(_ sender: UIButton) {
        let index = sender.tag
        self.view.endEditing(true)
        guard groupVM.groupListBody.indices.contains(index) else { return }
        
        let group = groupVM.groupListBody[index]
        
        guard let groupId = group.id, let isJoin = group.isJoin, isJoin == 0 else { return }
        
        if (group.memberCount ?? 0) >= 8 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Group limit exceed", comment: ""))
            return
        }
        selectedGroupInfo = (groupId, group.groupName ?? "", group.groupImage ?? "")
        groupVM.joinGroupAPI(groupId: groupId)
    }
    
    @objc func profileTap(_ gesture: UITapGestureRecognizer) {
        self.view.endEditing(true)
        let location = gesture.location(in: chatTableView)
        guard let indexPath = chatTableView.indexPathForRow(at: location) else { return }
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let data = self.userEntity[indexPath.row]
        guard let userId = data.id ,let intId = Int(userId) ,intId != (Store.userDetails?.id ?? 0) else { return }
        
        guard let vc = storyboard.instantiateViewController(identifier: "ProfileInfoVC") as? ProfileInfoVC else { return }
        vc.hidesBottomBarWhenPushed = true
        vc.profileID = intId
        navigationController?.pushViewController(vc, animated: true)
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if listType == .userChat {
            if let userID = userEntity[indexPath.row].id {
                
                guard let vc = self.storyboard?.instantiateViewController(withIdentifier: "WebRTCChatVC") as? WebRTCChatVC else { return }
                tfSearch.text = ""
                vc.otherUserID = userID
                vc.isTranslationOn = userEntity[indexPath.row].isTranslator == 1 ? true : false
                vc.userName = userEntity[indexPath.row].name ?? ""
                vc.userImage = userEntity[indexPath.row].profileImage ?? ""
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
                
            }
        } else if listType == .callLogs {
            if let data = callLogsBody?[indexPath.row], RTMServices.shared.isInCall == false {
                self.checkRTMStatus(data: data)
            }
        } else if listType == .groupChat {
            let groupData = self.groupVM.groupListBody[indexPath.row]
            if let groupId = groupData.groupID, let isJoined = groupData.isJoin {
                if isJoined == 1 {
                    let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
                    guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupChatVC") as? GroupChatVC else { return }
                    vc.groupId = groupId
                    vc.groupImg = self.groupVM.groupListBody[indexPath.row].groupImage ?? ""
                    vc.groupName = self.groupVM.groupListBody[indexPath.row].groupName ?? appName
                    vc.hidesBottomBarWhenPushed = true
                    self.navigationController?.pushViewController(vc, animated: true)
                } else {
                    joinGroupID = groupId
                    self.joinGroupFromLink()
                }
            }
        }
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        if listType == .userChat {
            return true
        } else {
            return false
        }
    }
    
    
    func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        if self.listType == .userChat {
            let pinAction = UIContextualAction(style: .normal, title: "", handler:  { (action, view, completionHandler) in
                if let roomId = self.userEntity[indexPath.row].roomId {
                    let pinStatus = self.userEntity[indexPath.row].isPinned == 0 ? 1 : 0
                    CoreDataHelper.shared.pinUserChat(for: roomId, pinStatus: Int16(pinStatus)) { [weak self] success in
                        guard let self = self else { return }
                        if success {
                            self.getChatUserList()
                        }
                        
                    }
                }
                
                completionHandler(true)
            })
            
            pinAction.image = self.userEntity[indexPath.row].isPinned == 0 ? UIImage(named: "chatPin") : UIImage(named: "chatUnpin")
            
            pinAction.backgroundColor = AppColors.chatPinColor.value
            let configuration = UISwipeActionsConfiguration(actions : [pinAction] )
            configuration.performsFirstActionWithFullSwipe = false
            return configuration
        }
        return UISwipeActionsConfiguration()
    }
    
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        if self.listType == .userChat {
            
            let translationAction = UIContextualAction(style: .normal, title: "", handler:  { (action, view, completionHandler) in
                if let roomId = self.userEntity[indexPath.row].roomId {
                    let isTranslator = self.userEntity[indexPath.row].isTranslator == 0 ? 1 : 0
                    CoreDataHelper.shared.translateUserChat(for: roomId, isTranslator: Int16(isTranslator)) { [weak self] success in
                        guard let self = self else { return }
                        if success {
                            self.userEntity[indexPath.row].isTranslator = Int16(isTranslator)
                            self.chatTableView.reloadRows(at: [indexPath], with: .automatic)
                        }
                        
                    }
                }
                completionHandler(true)
            })
            
            let deleteAction = UIContextualAction(style: .normal, title: "", handler:  { (action, view, completionHandler) in
                if let roomId = self.userEntity[indexPath.row].roomId {
                    CoreDataHelper.shared.deleteUserAndChats(for: roomId) { [weak self] success in
                        guard let self = self else { return }
                        if success {
                            self.userEntity.remove(at: indexPath.row)
                            self.chatTableView.reloadData()
                        }
                    }
                }
                completionHandler(true)
            })
            
            deleteAction.image = UIImage(named: "deleteChat")
            deleteAction.backgroundColor = AppColors.chatDeleteColor.value
            translationAction.image = userEntity[indexPath.row].isTranslator == 0 ? UIImage(named: "translateOnIcon") : UIImage(named: "translateOffIcon")
            translationAction.backgroundColor = AppColors.translationColor.value
            let configuration = UISwipeActionsConfiguration(actions: [deleteAction,translationAction])
            configuration.performsFirstActionWithFullSwipe = false
            return configuration
        }
        
        return UISwipeActionsConfiguration()
    }
    
}

//MARK: - API'S
extension MessagesAndStoryProfileVC {
    
    func hideCategoryView() {
        groupSgmntBgVw.isHidden = true
        groupCatHeightConstraint.constant = 0
        UIView.animate(withDuration: 0.25) {
            self.view.layoutIfNeeded()
        }
    }
    
    func showCategoryView() {
        groupSgmntBgVw.isHidden = false
        groupCatHeightConstraint.constant = 70
        UIView.animate(withDuration: 0.25) {
            self.view.layoutIfNeeded()
        }
    }
    
    
    private func openMediaOptions() {
        imagePickerClass(true, false, true).showPicker(self) { [weak self] image, type, url, mediaType,duration in
            guard let self = self else { return }
            let formatter = DateFormatter()
            formatter.dateFormat = dateFormat.fullDate.rawValue
            let date = formatter.string(from: Date())
            if type == "image" {
                
                self.openPhotoFilter(image: image) { [weak self] image in
                    guard let self = self else { return }
                    self.mediaInfo = ImageStructInfo.init(fileName: "Img\(date).jpeg", type:"image/jpeg", data: image.toData(), key: "media")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        if let media = self.mediaInfo {
                            self.addStoryAPI(media: media, type: 1, duration: 0)
                        }
                    }
                    
                }
            } else {
                do {
                    let media = try Data(contentsOf: url)
                    self.mediaInfo = ImageStructInfo.init(fileName: "video\(date).mp4", type:"video/mp4", data: media, key: "media")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        if let media = self.mediaInfo {
                            self.addStoryAPI(media: media, type: 2, duration: duration)
                        }
                    }
                } catch {
                    print("video error",error)
                }
            }
        }
    }
    
    private func openPhotoFilter(image: UIImage,onSucess:@escaping(UIImage)->()) {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "FilterPhotoVC") as? FilterPhotoVC else {
            return
        }
        vc.callBack = { [weak self] filteredImg in
            guard let _ = self else { return }
            onSucess(filteredImg)
        }
        let fixedCropped = UIImage(data: image.toData()) ?? image
        vc.baseImage = fixedCropped
        vc.originalImage = fixedCropped
        vc.modalPresentationStyle = .overFullScreen
        self.navigationController?.present(vc, animated: false)
    }
    
    private func showAddShopPopup() {
        if selectType == "seller" {
            if explorePopup {
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "ManageYourShopVC") as! ManageYourShopVC
                vc.callBackOKBtn = {
                    explorePopup = false
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "ShopDetailsVC") as! ShopDetailsVC
                    self.navigationController?.pushViewController(vc, animated: true)
                }
                vc.modalPresentationStyle = .overFullScreen
                vc.modalTransitionStyle = .crossDissolve
                self.navigationController?.present(vc, animated: true)
            }
        }
    }
    
    private func addStoryAPI(media:ImageStructInfo,type:Int,duration:Int) {
        self.viewModel.postStoryApi(media: media, type: type,duration: duration) { [weak self] in
            guard let self = self else { return }
            CommonUtilities.shared.showToast(message: NSLocalizedString("Status added", comment: ""),textColor: .black)
            self.storyApiCall()
        }
    }
    
    private func storyApiCall() {
        storyCollectionView.showAnimatedGradientSkeleton()
        viewModel.getStoriesAPI { [weak self] data in
            guard let self = self else { return }
            self.listBody.removeAll()
            self.storyCollectionView.hideSkeleton()
            self.showRequestsCount()
            var newData = data
            if let myStoryIndex = data?.firstIndex(where: {$0.user?.id == Store.userDetails?.id}) {
                guard let obj = newData?[myStoryIndex] else { return }
                newData?.remove(at: myStoryIndex)
                newData?.insert(obj, at: 0) // show login user object at first
                self.listBody = newData ?? []
                
            } else {
                self.listBody = data ?? []
                let userImg = (Store.userDetails?.image?.contains("http") == true) ? (Store.userDetails?.image ?? "") : (userImageURL + (Store.userDetails?.image ?? ""))
                let user = User(id: Store.userDetails?.id ?? 0, username: Store.userDetails?.name ?? "", image: userImg)
                let StoryListingModelStory = StoryListingModelStory(id: 0,media: "", videoDuration: "", type: 0, created: 0)
                let obj = StoryListingModelBody(id: 0,user: user,stories: [StoryListingModelStory])
                self.listBody.insert(obj, at: 0) // add dummy object to show login user object
                
            }
            
            DispatchQueue.main.async {
                self.storyCollectionView.reloadData()
            }
        }
    }
    
    // MARK: - socket FUCTIONS
    func setSocketData() {
        if RTMServices.shared.isInCall == false {
            SocketIOManager.sharedInstance.changeCallStatusEmitter()
        }
        
    }
    
    private func userConnectListener() {
        SocketIOManager.sharedInstance.connect_user_listen { [weak self] in
            guard let self = self else { return }
            self.callLogsListener()
            self.setupCallingListener()
        }
    }
    
    private func setupCallingListener() {
        SocketIOManager.sharedInstance.callToUserListener { [weak self] resp in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                MBProgressHUD.hide(for: self.view, animated:true)
                
                
                let caller = Store.userDetails?.id ?? 0
                let callee = resp?.receiverID?.description ?? ""
                let channel = "call_\(caller)_\(callee)"
                let isVideo = resp?.callType == 2
                
                RTMServices.shared.sendInvitation(to: callee, channel: channel, isVideo: isVideo) { result in
                    switch  result {
                    case .success : print("Remote Invitation send successfully")
                    case .failure(let error): print("Remote invitation failure---",error.localizedDescription)
                    }
                }
                
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let window = windowScene.windows.first(where: { $0.isKeyWindow }) {
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "VideoCallVC") as! VideoCallVC
                    vc.dataModel = resp
                    channelId  = resp?.channelName ?? appName
                    agoraToken = resp?.videoToken ?? appName
                    window.addSubview(vc.view)
                }
            }
        }
    }
    
    private func callLogsListener() {
        SocketIOManager.sharedInstance.callLogsListener { [weak self] response in
            guard let self = self else { return }
            self.chatTableView.hideSkeleton()
            self.callLogsBody = response?.filter({$0.senderName != "" && $0.receiverName != ""})
            self.filterCallLogsBody = response?.filter({$0.senderName != "" && $0.receiverName != ""})
            self.chatTableView.isHidden = false
            self.chatTableView.reloadData()
        }
    }
    
}


//MARK: Search
extension MessagesAndStoryProfileVC:  UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if let text = textField.text,
           let textRange = Range(range, in: text) {
            let updatedText = text.replacingCharacters(in: textRange,with: string)
            let trimmedString = updatedText.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "\n", with: "")
            if listType == .userChat {
                if trimmedString == "" {
                    self.userEntity = self.filterUserEntity
                } else {
                    self.userEntity = self.filterUserEntity.filter({ val in
                        (val.name?.lowercased().contains(trimmedString.lowercased()) as? Bool ?? false) || (val.lastMessage?.lowercased().contains(trimmedString.lowercased()) as? Bool ?? false)
                    })
                }
            } else if listType == .callLogs {
                if trimmedString == "" {
                    callLogsBody = filterCallLogsBody
                } else {
                    self.callLogsBody = self.callLogsBody?.filter({ val in
                        let senderObj = val.senderName?.lowercased().contains(trimmedString.lowercased()) as? Bool ?? false
                        let receiverObj = val.receiverName?.lowercased().contains(trimmedString.lowercased()) as? Bool ?? false
                        return senderObj || receiverObj
                    })
                }
            } else if listType == .groupChat {
                self.groupVM.filterGroupListBody(category: self.categoryFilter, subCategory: self.subCategoryFilter, searchKeyword: trimmedString.lowercased())
                self.setNoData(count: self.groupVM.groupListBody.count)
            }
            
            self.chatTableView.reloadData()
        }
        return true
    }
    
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return false
    }
    
}


extension MessagesAndStoryProfileVC  {
    
    
    //MARK: - FUNCTION
    private func setup() {
        Store.userDetails?.role = 1
        self.chatTableView.delegate = self
        self.chatTableView.dataSource = self
        self.tfSearch.delegate = self
        self.tfSearch.returnKeyType = .done
        self.chatTableView.register(UINib(nibName: "CallLogsTVC", bundle: nil), forCellReuseIdentifier: "CallLogsTVC")
        self.chatTableView.register(UINib(nibName: "MyGroupsTVC", bundle: nil), forCellReuseIdentifier: "MyGroupsTVC")
        
        let font = UIFont(name: "SpaceGrotesk-Light", size: 16) ?? UIFont.systemFont(ofSize: CGFloat(16),weight: .regular)
        self.sgmntCntrl.setTitle("Bubbles", forSegmentAt: 1)
        self.sgmntCntrl.setBackgroundImage(UIImage(color: .clear),for: .normal,barMetrics: .default)
        self.sgmntCntrl.setBackgroundImage(UIImage(color: AppColors.viewBGGrey.value),for: .selected,barMetrics: .default)
        self.sgmntCntrl.setDividerImage(UIImage(color: .clear),forLeftSegmentState: .normal,rightSegmentState: .normal,barMetrics: .default)
        
        
        let normalAttribute: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: AppColors.textColor.value]
        let selectedAttribute: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: AppColors.yellowNew.value]
        self.sgmntCntrl.layer.cornerRadius = 0
        self.sgmntCntrl.tintColor = .clear
        self.sgmntCntrl.setTitleTextAttributes(normalAttribute, for: .normal)
        self.sgmntCntrl.setTitleTextAttributes(selectedAttribute, for: .selected)
        
        if isJoinGroupLink {
            self.joinGroupFromLink()
        }
        
        self.checkIsFromShareExtension()
        
        //        RTMServices.shared.getRtmToken { [weak self] token in
        //            guard let _ = self else { return }
        //            RTMServices.shared.loginRTM(token: token ?? "") { isLogin in }
        //        }
        
    }
    
    func setGroupButtons(button1: UIButton, button2: UIButton) {
        
        UIView.animate(withDuration: 0.25, delay: 0, options: [.curveEaseInOut]) {
            
            button1.backgroundColor = AppColors.yellowNew.value
            button2.backgroundColor = .clear
            
            button1.setTitleColor(.black, for: .normal)
            button2.setTitleColor(.white, for: .normal)
            
            button1.tintColor = .black
            button2.tintColor = .white
            
            button1.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
            button2.transform = .identity
        } completion: { _ in
            UIView.animate(withDuration: 0.15) {
                button1.transform = .identity
            }
        }
    }
    
    
    private func getChatUserList() {
        self.userEntity = CoreDataHelper.shared.fetchUsers(for: String(Store.userDetails?.id ?? 0))
        self.filterUserEntity = self.userEntity
        self.chatTableView.hideSkeleton()
        self.chatTableView.reloadData()
    }
    
    private func bindViewModel() {
        self.groupVM.$groupListState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleGroupListState(state)
            }.store(in: &cancellables)
        
        
        self.groupVM.$joinGroupState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleJoinGroupState(state)
            }.store(in: &cancellables)
        
    }
    
    func callGroupListAPI(type: Int) {
        if self.listType == .groupChat {
            self.showCategoryView()
            self.selectedCategoryIndex = -1
            self.sortCallLogsVw.isHidden = true
            self.chatTableView.reloadData()
            self.groupCatCollVw.reloadData()
            self.btnSelectContact.isHidden = false
            self.groupVM.getGroupList(type: type)
        }
    }
    
    
    private func handleGroupListState(_ state: AppState<GroupChatListModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.chatTableView.showAnimatedGradientSkeleton()
        case .success:
            self.chatTableView.hideSkeleton()
            self.chatTableView.reloadData()
            self.setNoData(count: self.groupVM.groupListBody.count)
        case .failure(let error):
            print("handleGroupListState error---",error.localizedDescription)
            self.chatTableView.hideSkeleton()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default: break
            
        }
    }
    
    private func handleJoinGroupState(_ state: AppState<NewCommonModel>) {
        switch state {
        case .loading:
            self.showLoadingIndicator()
        case .success:
            self.hideLoadingIndicator()
            
            if let (groupId, groupName, groupImage) = selectedGroupInfo {
                let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
                guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupChatVC") as? GroupChatVC else { return }
                vc.groupId =  groupId
                vc.groupImg = groupImage
                vc.groupName = groupName
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
            }
        default:
            self.hideLoadingIndicator()
        }
    }
    
    private func joinGroupFromLink() {
        if let groupID = joinGroupID {
            isJoinGroupLink = false
            self.dismiss(animated: true)
            let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "JoinGroupPopUpVC") as? JoinGroupPopUpVC else { return }
            vc.groupID = groupID
            vc.callBack = { [weak self] resuestType, groupData in
                guard let self = self else { return }
                switch resuestType {
                case .limitExceed :
                    CommonUtilities.shared.showAlert(message: NSLocalizedString("Maximum 100 users can join this group", comment: ""))
                case .joinGroup:
                    self.goToGroupChat(info: groupData)
                case .requestGroup:
                    CommonUtilities.shared.showAlert(message: NSLocalizedString("Request sent successfully", comment: ""))
                case .openChat:
                    self.goToGroupChat(info: groupData)
                }
            }
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overFullScreen
            self.present(vc, animated: true)
        }
    }
    
    private func checkIsFromShareExtension() {
        guard isShareExtLink else { return }
        isShareExtLink = false
        self.dismiss(animated: true)
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "ShareExtViewControler") as? ShareExtViewControler else { return }
        vc.callBack = { [weak self] in
            guard let self = self else { return }
            if self.listType == .userChat {
                self.getChatUserList()
            }
        }
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overFullScreen
        self.present(vc, animated: true)
        
    }
    
    private func goToGroupChat(info: GroupInfoBody?) {
        if let groupInfo = info, let groupId =  groupInfo.id {
            let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupChatVC") as? GroupChatVC else { return }
            vc.groupId =  groupId
            vc.groupImg = groupInfo.image ?? ""
            vc.groupName = groupInfo.name ?? appName
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    
    
    private func setNoData(count: Int) {
        if count == 0 {
            self.chatTableView.setNoDataMessage(NSLocalizedString("No group found", comment: ""), txtColor: .white)
        } else {
            self.chatTableView.backgroundView = nil
        }
    }
    
    func showRequestsCount() {
        viewModel.getFriendReqCountAPI { [weak self] reqCountData in
            guard let self = self else { return }
            self.frndReqCountVw.isHidden = reqCountData?.friendRequestCount == 0 ? true : false
            //self.reqCountVw.isHidden = reqCountData?.messageRequestCount == 0 ? true : false
            //self.reqCountLbl.text = reqCountData?.messageRequestCount?.description ?? "0"
        }
    }
}



extension MessagesAndStoryProfileVC {
    
    private func checkRTMStatus(data:CallLogsModel) {
        guard let user2Id = data.senderID == Store.userDetails?.id ? data.receiverID : data.senderID else { return }
        
        if RTMServices.shared.isRtmLogin {
            self.sendCallRequest(user2Id: user2Id,callType: data.callType ?? 1)
        } else {
            RTMServices.shared.getRtmToken { [weak self] token in
                guard let self = self else { return }
                RTMServices.shared.loginRTM(token: token ?? "") { isLogin in
                    self.sendCallRequest(user2Id: user2Id,callType: data.callType ?? 1)
                }
            }
        }
        
    }
    
    
    private func sendCallRequest(user2Id: Int,callType: Int) {
        
        if Reachability.isConnectedToNetwork() {
            DispatchQueue.main.async {
                MBProgressHUD.showAdded(to: self.view, animated: true)
            }
            if SocketIOManager.sharedInstance.isConnected() {
                SocketIOManager.sharedInstance.callToUserEmitter(user2Id: user2Id, callType: callType)
            } else {
                SocketIOManager.sharedInstance.connectMySocket()
                DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                    SocketIOManager.sharedInstance.callToUserEmitter(user2Id: user2Id, callType: callType)
                }
            }
        } else {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(noInternetConnection, comment: ""))
        }
    }
    
}


