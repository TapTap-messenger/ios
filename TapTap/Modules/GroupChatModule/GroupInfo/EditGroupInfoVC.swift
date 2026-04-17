//
//  EditGroupInfoVC.swift
//  TapTap
//
//  Created by cqlm2 on 30/07/25.
//

import UIKit
import IQKeyboardManagerSwift
import Combine


class EditGroupInfoVC: UIViewController, UpdateGroupPermissionProtocol {
    
    func updateMsgInterval(interval: Int) {
        self.groupDetailBody?.messageInterval = interval
    }
    
    func updatePermission(sendMsg: Int, sendMedia: Int, addMember: Int, pinMsg: Int) {
        self.groupDetailBody?.sendMessage = sendMsg
        self.groupDetailBody?.sendMedia = sendMedia
        self.groupDetailBody?.addMember = addMember
        self.groupDetailBody?.pinMessages = pinMsg
    }
    

    @IBOutlet weak var groupImgVw: UIImageView!
    @IBOutlet weak var groupNameTF: UITextField!
    @IBOutlet weak var groupDescTxtVw: IQTextView!
    @IBOutlet weak var groupTypeLbl: UILabel!
    @IBOutlet weak var msgTypeLbl: UILabel!
    
    private var viewModel = GroupChatViewModel()
    private var cancellables = Set<AnyCancellable>()
    private var isPhotoUpdate = false
    private var isLoginAdmin = false
    var groupDetailBody: GroupInfoBody?
    var msgTimerType = 0
    var msgGroupType = 0
    var groupSaveContent = 1
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupInfo()
        self.bindViewModel()
    }
    
    @IBAction func btnPickPhoto(_ sender: UIButton) {
        self.view.endEditing(true)
        ImagePicker().pickImage(self) { [weak self] (image) in
            guard let self = self else { return }
            self.isPhotoUpdate = true
            self.groupImgVw.image = image
        }
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.view.endEditing(true)
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnEditGroupType(_ sender: UIButton) {
        self.view.endEditing(true)
        
        if !self.isLoginAdmin {
          //  CommonUtilities.shared.showAlert(message: NSLocalizedString("Only admin can change group settings", comment: ""))
            return
        }
        
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupTypeVC") as? GroupTypeVC else { return }
        vc.selectedIndex = self.msgGroupType
        vc.groupMemberCount = self.groupDetailBody?.groupmembers?.count ?? 0
        vc.groupSaveContent = self.groupSaveContent
        vc.hidesBottomBarWhenPushed = true
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.callBack = { [weak self] timeType,saveContent,typeTitle in
            guard let self = self else { return }
            self.msgGroupType = timeType
            self.groupSaveContent = saveContent
            self.groupTypeLbl.text = typeTitle
            print("msgGroupType----",timeType)
        }
        self.present(vc, animated: true)
        
    }
    
    @IBAction func btnEditMsgType(_ sender: UIButton) {
        self.view.endEditing(true)
        
        if !self.isLoginAdmin {
          //  CommonUtilities.shared.showAlert(message: NSLocalizedString("Only admin can change group settings", comment: ""))
            return
        }
        
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "MessageTimerVC") as? MessageTimerVC else { return }
        vc.hidesBottomBarWhenPushed = true
        vc.selectedIndex = self.msgTimerType
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.callBack = { [weak self] timeType,timeTitle in
            guard let self = self else { return }
            self.msgTimerType = timeType
            self.msgTypeLbl.text = timeTitle
            print("msgTimerType----",timeType)
        }
        self.present(vc, animated: true)
    }
    
    @IBAction func btnPermission(_ sender: UIButton) {
        self.view.endEditing(true)
        
        if !self.isLoginAdmin {
           // CommonUtilities.shared.showAlert(message: NSLocalizedString("Only admin can change group settings", comment: ""))
            return
        }
        
        if let info = self.groupDetailBody {
            let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupPermissionVC") as? GroupPermissionVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.groupDetailBody = info
            vc.delegate = self
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func btnUpdateInfo(_ sender: UIButton) {
        self.view.endEditing(true)
        self.editGroupInfoAPI()
    }
    
}

extension EditGroupInfoVC {
    
    private func setupInfo() {
        if let info = self.groupDetailBody {
            self.groupDescTxtVw.delegate = self
            self.groupImgVw.layer.borderColor = UIColor.white.cgColor
            self.groupImgVw.layer.borderWidth = 0.5
            self.groupImgVw.imageLoad3(imageUrl: info.image ?? "")
            self.groupNameTF.text = info.name ?? appName
            self.groupDescTxtVw.text = info.description ?? ""
            self.msgTimerType = info.temporaryMessage ?? 0
            self.msgGroupType = info.groupType ?? 0
            self.groupSaveContent = info.saveContent ?? 0
            
            self.isLoginAdmin = info.groupmembers?.contains {
                $0.isAdmin == 1 && $0.userID == Store.userDetails?.id
            } ?? false
            
            switch info.groupType {
            case 0 : self.groupTypeLbl.text = NSLocalizedString("Private", comment: "")
            case 1 : self.groupTypeLbl.text = NSLocalizedString("Public", comment: "")
            case 2 : self.groupTypeLbl.text = NSLocalizedString("Limited (100 users)", comment: "")
            default : break
            }
            
            switch info.temporaryMessage {
            case 0 : self.msgTypeLbl.text = NSLocalizedString("24 hours", comment: "")
            case 1 : self.msgTypeLbl.text = NSLocalizedString("7 days", comment: "")
            case 2 : self.msgTypeLbl.text = NSLocalizedString("90 days", comment: "")
            case 3 : self.msgTypeLbl.text = NSLocalizedString("Disable", comment: "")
            default : break
            }
            
            
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    private func bindViewModel() {
        
        self.viewModel.$editGroupState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleEditGroupState(state)
            }.store(in: &cancellables)
        
    }
    
    private func handleEditGroupState(_ state: AppState<NewCommonModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.showLoadingIndicator()
        case .success(_):
            print(" Group Created ---")
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Group info updated successfully", comment: ""), isSuccess: .success)
            self.navigationController?.popViewController(animated: true)
        case .failure(let error):
            print("handleFriendListState error---",error.localizedDescription)
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        case .validationError(let error):
            print("handleFriendListState validationError---",error.localizedDescription)
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default: break
            
        }
    }
    
    
    private func editGroupInfoAPI() {
        guard let info = self.groupDetailBody,let groupID = info.id else { return }
        let groupName = self.groupNameTF.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let groupDesc = self.groupDescTxtVw.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let groupImg = self.groupImgVw.image ?? UIImage()
        self.viewModel.editGroupInfoAPI(groupId: groupID, isPhotoUpdate: self.isPhotoUpdate, image: groupImg, name: groupName, description: groupDesc, groupType: self.msgGroupType, msgType: self.msgTimerType, saveContent: self.groupSaveContent, sendMessage: info.sendMessage ?? 0, sendMedia: info.sendMedia ?? 0, addMember: info.addMember ?? 0, pinMessage: info.pinMessages ?? 0,messageInterval: info.messageInterval ?? 0)
        
    }
    
    
}


extension EditGroupInfoVC: UITextViewDelegate {
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        return (textView.text?.count ?? 0) + (text.count - range.length) <= 180
    }
    
}

