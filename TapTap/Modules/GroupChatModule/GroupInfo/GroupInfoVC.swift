//
//  GroupInfoVC.swift
//  TapTap
//
//  Created by cqlm2 on 30/07/25.
//

import UIKit
import Combine

class GroupInfoVC: UIViewController {
    
    @IBOutlet weak var searchVw: UIView!
    @IBOutlet weak var membersTV: UITableView!
    @IBOutlet weak var tblheight: NSLayoutConstraint!
    @IBOutlet weak var groupImgVw: UIImageView!
    @IBOutlet weak var groupNameLbl: UITextField!
    @IBOutlet weak var groupDescTxtVw: UITextView!
    @IBOutlet weak var memberCountLbl: UILabel!
    @IBOutlet weak var addMemberBtn: UIButton!
    @IBOutlet weak var linkLbl: UILabel!
    @IBOutlet weak var mainVw: UIView!
    @IBOutlet weak var btnEditInfo: UIButton!
    @IBOutlet weak var searchTF: UITextField!
    @IBOutlet weak var deleteGrpVw: UIView!
    
    var groupID : Int?
    private var viewModel = GroupChatViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initLoads()
        bindViewModel()
    }
    
    deinit {
        print("GroupInfoVC deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    override func viewWillAppear(_ animated: Bool) {
        membersTV.addObserver(self, forKeyPath: "contentSize", options: .new, context: nil)
        getGroupInfo()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        membersTV.removeObserver(self, forKeyPath: "contentSize")
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnEditInfo(_ sender: UIButton) {
        searchTF.text = ""
        self.view.endEditing(true)
        self.viewModel.searchGroupMembers(query: "")
        if let groupInfo = self.viewModel.groupDetailBody {
            let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "EditGroupInfoVC") as? EditGroupInfoVC else { return }
            vc.groupDetailBody = groupInfo
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func btnSearch(_ sender: UIButton) {
        searchVw.isHidden.toggle()
        searchTF.text = ""
        self.viewModel.searchGroupMembers(query: "")
    }
    
    @IBAction func btnMedia(_ sender: UIButton) {
        searchTF.text = ""
        self.view.endEditing(true)
        self.viewModel.searchGroupMembers(query: "")
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let groupID = self.groupID , let vc = storyBoard.instantiateViewController(withIdentifier: "GroupMediaListVC") as? GroupMediaListVC else { return }
        vc.groupID = String(groupID)
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
    
    @IBAction func btnExit(_ sender: UIButton) {
        searchTF.text = ""
        self.view.endEditing(true)
        self.viewModel.searchGroupMembers(query: "")
        if let groupInfo = viewModel.groupDetailBody,let groupID = groupInfo.id {
            let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "LeaveGroupPopupVC") as? LeaveGroupPopupVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overCurrentContext
            vc.callBack = { [weak self] in
                guard let self = self else { return }
                self.viewModel.leaveGroupAPI(groupId: groupID)
            }
            self.present(vc, animated: true)
        }
        
    }
    
    
    @IBAction func btnDeleteGroup(_ sender: UIButton) {
        searchTF.text = ""
        self.view.endEditing(true)
        self.viewModel.searchGroupMembers(query: "")
        if let groupInfo = viewModel.groupDetailBody, let groupID = groupInfo.id {
            let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "DeleteGroupPopupVC") as? DeleteGroupPopupVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.modalTransitionStyle = .crossDissolve
            vc.modalPresentationStyle = .overCurrentContext
            vc.callBack = { [weak self] in
                guard let self = self else { return }
                self.viewModel.deleteGroupAPI(groupId: groupID)
            }
            self.present(vc, animated: true)
        }
    }
    
    @IBAction func btnShareLink(_ sender: UIButton) {
        searchTF.text = ""
        self.view.endEditing(true)
        self.viewModel.searchGroupMembers(query: "")
        let shareLink = "\(inviteGroupUrl)\(self.groupID?.description ?? "")"
        let items = [shareLink] as [Any]
        let ac = UIActivityViewController(activityItems: items, applicationActivities: nil)
        present(ac, animated: true)
    }
    
    @IBAction func btnAddMember(_ sender: UIButton) {
        searchTF.text = ""
        self.view.endEditing(true)
        self.viewModel.searchGroupMembers(query: "")
        
        if let groupInfo = viewModel.groupDetailBody {
            
            if groupInfo.groupType == 2 && ((groupInfo.groupmembers?.count ?? 0) == 100) {
                CommonUtilities.shared.showAlert(message: "This group is limited to 100 members only")
                return
            }
            
            let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "SelectGroupContactsVC") as? SelectGroupContactsVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.isFrom = .addMembers
            vc.groupInfo = groupInfo
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    
}

extension GroupInfoVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.groupDetailBody?.groupmembers?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = membersTV.dequeueReusableCell(withIdentifier: String(describing: SelectContactsTVC.self), for: indexPath) as! SelectContactsTVC
        cell.selcetedCircleImage.isHidden = true
        
        if let member = viewModel.groupDetailBody?.groupmembers?[indexPath.row] {
            let isCurrentUserAdmin = viewModel.groupDetailBody?.groupmembers?.contains {
                $0.isAdmin == 1 && $0.userID == Store.userDetails?.id
            } ?? false
            
            cell.configure(with: member, isCurrentUserAdmin: isCurrentUserAdmin)
        }
        cell.removeBtn.tag = indexPath.row
        cell.removeBtn.addTarget(self, action: #selector(removeMember(_:)), for: .touchUpInside)
        cell.contentView.backgroundColor = .clear
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let memberData = viewModel.groupDetailBody?.groupmembers?[indexPath.row], let memberId = memberData.userID, memberId != Store.userDetails?.id else { return }
        
        self.view.endEditing(true)
        let stry = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = stry.instantiateViewController(identifier: "ProfileInfoVC") as? ProfileInfoVC else { return }
        vc.hidesBottomBarWhenPushed = true
        vc.profileID = memberId
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}


//MARK: - Extension Functions
extension GroupInfoVC {
    
    private func initLoads() {
        groupImgVw.layer.borderColor = UIColor.white.cgColor
        groupImgVw.layer.borderWidth = 0.5
        membersTV.delegate = self
        membersTV.dataSource = self
        membersTV.register(UINib(nibName: String(describing: SelectContactsTVC.self), bundle: nil), forCellReuseIdentifier: String(describing: SelectContactsTVC.self))
        searchTF.addTarget(self, action: #selector(searchTextChanged(_:)), for: .editingChanged)
        self.groupImgVw.isUserInteractionEnabled = true
        let gestureProfilePic = UITapGestureRecognizer(target: self, action: #selector(profileImgTapped(_:)))
        self.groupImgVw.addGestureRecognizer(gestureProfilePic)
    }
    
    private func getGroupInfo() {
        if let groupID = self.groupID {
            self.viewModel.getGroupDetails(groupId: groupID)
        } else {
            self.navigationController?.popViewController(animated: true)
        }
        
    }
    
    private func bindViewModel() {
        self.viewModel.$groupDetailState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleGroupInfoState(state)
            }.store(in: &cancellables)
        
        
        self.viewModel.$removeMemberState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleRemoveUserState(state)
            }.store(in: &cancellables)
        
        
        self.viewModel.$leaveGroupState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleLeaveGroupState(state)
            }.store(in: &cancellables)
        
        
        self.viewModel.$deleteGroupState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleLeaveGroupState(state)
            }.store(in: &cancellables)
        
        self.viewModel.$groupDetailBody
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.memberCountLbl.text = "\(self.viewModel.groupDetailBody?.groupmembers?.count ?? 0) \(NSLocalizedString("Members", comment: ""))"
                self.membersTV.reloadData()
            }.store(in: &cancellables)
        
    }
    
    private func handleLeaveGroupState(_ state: AppState<NewCommonModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.showLoadingIndicator()
        case .success:
            print("User removed  successfully---")
            self.hideLoadingIndicator()
            CoreDataHelper.shared.clearGroupChat(forGroupId: String(self.groupID ?? 0)) { _ in }
            self.navigationController?.popToRootViewController(animated: true)
            
        case .failure(let error):
            print("handleRemoveUserState error---",error.localizedDescription)
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default: break
            
        }
    }
    
    
    private func handleRemoveUserState(_ state: AppState<NewCommonModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.showLoadingIndicator()
        case .success:
            print("User removed  successfully---")
            self.hideLoadingIndicator()
            CommonUtilities.shared.showToast(message: NSLocalizedString("Member removed", comment: ""),color: AppColors.yellowNew.value,textColor: .black)
        case .failure(let error):
            print("handleRemoveUserState error---",error.localizedDescription)
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default: break
            
        }
    }
    
    private func handleGroupInfoState(_ state: AppState<GroupInfoModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.showLoadingIndicator()
        case .success:
            print("Friend List fetch ---")
            self.setupGroupData()
            self.hideLoadingIndicator()
        case .failure(let error):
            print("handleGroupInfoState error---",error.localizedDescription)
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default: break
            
        }
    }
    
    private func setupGroupData() {
        guard let groupData = viewModel.groupDetailBody else { return }
        
        self.groupImgVw.imageLoad3(imageUrl: groupData.image ?? "")
        self.groupNameLbl.text = groupData.name ?? appName
        self.groupDescTxtVw.text = groupData.description ?? ""
        self.linkLbl.text = "\(inviteGroupUrl)\(groupData.id?.description ?? "")"
        self.memberCountLbl.text = "\(groupData.groupmembers?.count ?? 0) \(NSLocalizedString("Members", comment: ""))"
        
        let isCurrentUserAdmin = groupData.groupmembers?.contains {
            $0.isAdmin == 1 && $0.userID == Store.userDetails?.id
        } ?? false
        
        self.deleteGrpVw.isHidden = !isCurrentUserAdmin
        let canAddMembers = isCurrentUserAdmin || groupData.addMember == 1
        self.addMemberBtn.isHidden = !canAddMembers
        self.mainVw.isHidden = false
        
    }
    
    
    @objc private func profileImgTapped(_ gesture : UITapGestureRecognizer) {
        if let groupImg = viewModel.groupDetailBody?.image {
            let sb = UIStoryboard(name: "Main", bundle: nil)
            guard let vc = sb.instantiateViewController(withIdentifier: "ImagePreviewerVC") as? ImagePreviewerVC else { return }
            vc.imageUrl = groupImg
            vc.modalPresentationStyle = .overFullScreen
            vc.modalTransitionStyle = .crossDissolve
            self.present(vc, animated: true)
        }
    }
    
    @objc private func removeMember(_ sender: UIButton) {
        let index = sender.tag
        if let groupInfo = viewModel.groupDetailBody?.groupmembers?[index],let groupID = groupInfo.groupID, let userID = groupInfo.userID {
            
            CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString("Are you sure you want to remove \(groupInfo.username ?? appName) form this group?", comment: "")) { yesTapped in
                self.viewModel.removeMemberAPI(groupId: groupID, userId: userID)
            } CancelMove: { noTapped in
                print("noTapped")
            }
        }
    }
    
    
    @objc private func searchTextChanged(_ textField: UITextField) {
        self.viewModel.searchGroupMembers(query: textField.text ?? "")
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if (keyPath == "contentSize") {
            if let newvalue = change?[.newKey]{
                let newsize  = newvalue as! CGSize
                self.tblheight.constant = newsize.height
            }
        }
    }
    
    
}
