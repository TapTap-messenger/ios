//
//  JoinGroupPopUpVC.swift
//  TapTap
//
//  Created by cqlm2 on 17/09/25.
//

import UIKit
import Combine
import SkeletonView
import Instructions

class JoinGroupPopUpVC: UIViewController {

    @IBOutlet weak var groupImgVw: UIImageView!
    @IBOutlet weak var groupNameLbl: UILabel!
    @IBOutlet weak var groupAdminNameLbl: UILabel!
    @IBOutlet weak var groupMemberCountLbl: UILabel!
    @IBOutlet weak var btnJoin: UIButton!
    @IBOutlet weak var categoryLbl: UILabel!
    @IBOutlet weak var bgVw: UIView!
    

    enum ResponseType {
        case joinGroup
        case requestGroup
        case openChat
        case limitExceed
    }
    
    var groupID : Int?
    var callBack: ((ResponseType,GroupInfoBody?)->())?
    var coachMarksController = CoachMarksController()
    private var requestType: ResponseType = .requestGroup
    private var viewModel = GroupChatViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUI()
        bindViewModel()
        getGroupInfo()
    }
    

    deinit {
        print("JoinGroupPopUpVC deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true)
        }
    }
    
    @IBAction func btnDismissAction(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnJoinAction(_ sender: UIButton) {
        guard let groupData = viewModel.groupDetailBody, let groupID = groupData.id else { return }
        
        if groupData.groupmembers?.contains(where: {$0.userID == Store.userDetails?.id}) == true { // Already joined
            
            self.dismiss(animated: true) {
                self.callBack?(.openChat,groupData)
            }
            
        } else if groupData.groupType == 0 { // Private
            
            self.viewModel.reqToJoinGroupAPI(groupId: groupID)
            
        } else if groupData.groupType == 1 { // Public
            
            self.viewModel.joinGroupAPI(groupId: groupID)
            
        } else if groupData.groupType == 2 { //Limited to 100
            
            if (groupData.groupmembers?.count ?? 0) >= 100 {
                
                self.dismiss(animated: true) {
                    self.callBack?(.limitExceed,groupData)
                }
                
            } else {
                self.viewModel.joinGroupAPI(groupId: groupID)
            }
        }
        
    }

}
extension JoinGroupPopUpVC {
    
    private func setUI() {
        groupImgVw.layer.borderColor = UIColor.white.cgColor
        groupImgVw.layer.borderWidth = 0.5
    }
    
    private func showSkelton() {
        self.groupImgVw.showAnimatedGradientSkeleton()
        self.groupNameLbl.showAnimatedGradientSkeleton()
        self.categoryLbl.showAnimatedGradientSkeleton()
        self.groupMemberCountLbl.showAnimatedGradientSkeleton()
        self.groupAdminNameLbl.showAnimatedGradientSkeleton()
        self.btnJoin.showAnimatedGradientSkeleton()
    }
    
    private func hideSkelton() {
        self.groupImgVw.hideSkeleton()
        self.groupNameLbl.hideSkeleton()
        self.categoryLbl.hideSkeleton()
        self.groupMemberCountLbl.hideSkeleton()
        self.groupAdminNameLbl.hideSkeleton()
        self.btnJoin.hideSkeleton()
    }
    
    private func bindViewModel() {
        
        self.viewModel.$groupDetailState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleGroupInfoState(state)
            }.store(in: &cancellables)
        
        self.viewModel.$joinGroupState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleJoinGroupState(state)
            }.store(in: &cancellables)
        
        self.viewModel.$reqToJoinGroupState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleRequestJoinGroupState(state)
            }.store(in: &cancellables)
        
    }
    
    private func getGroupInfo() {
        if let groupID = self.groupID {
            self.viewModel.getGroupDetails(groupId: groupID)
        } else {
            self.dismiss(animated: true)
        }
        
    }
    
    
    private func handleGroupInfoState(_ state: AppState<GroupInfoModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.showSkelton()
        case .success:
            print("GroupInfo fetch ---")
            self.hideSkelton()
            self.setupGroupData()
        case .failure(let error):
            print("handleGroupInfoState error---",error.localizedDescription)
            self.hideSkelton()
            self.dismiss(animated: true) {
                CommonUtilities.shared.showAlert(message: error.localizedDescription)
            }
            
        default: break
            
        }
    }
    
    private func handleRequestJoinGroupState(_ state: AppState<NewCommonModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.showLoadingIndicator()
        case .success:
            print("JoinGroup successfully ---")
            guard let groupData = viewModel.groupDetailBody else { return }
            self.hideLoadingIndicator()
            self.dismiss(animated: true) {
                self.callBack?(.requestGroup,groupData)
            }
        case .failure(let error):
            print("handleGroupListState error---",error.localizedDescription)
            self.hideLoadingIndicator()
            self.dismiss(animated: true) {
                CommonUtilities.shared.showAlert(message: error.localizedDescription)
            }
            
        default: break
            
        }
    }
    
    private func handleJoinGroupState(_ state: AppState<NewCommonModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.showLoadingIndicator()
        case .success:
            print("JoinGroup successfully ---")
            guard let groupData = viewModel.groupDetailBody else { return }
            self.hideLoadingIndicator()
            self.dismiss(animated: true) {
                self.callBack?(.joinGroup,groupData)
            }
        case .failure(let error):
            print("handleGroupListState error---",error.localizedDescription)
            self.hideLoadingIndicator()
            self.dismiss(animated: true) {
                CommonUtilities.shared.showAlert(message: error.localizedDescription)
            }
            
        default: break
            
        }
    }
    
    

    
    private func setupGroupData() {
    
        guard let groupData = viewModel.groupDetailBody else { return }
        self.groupImgVw.imageLoad3(imageUrl: groupData.image ?? "")
        self.groupNameLbl.text = groupData.name ?? appName
        self.categoryLbl.text = groupData.category ?? ""
        self.groupMemberCountLbl.text = "\(groupData.groupmembers?.count ?? 0) \(NSLocalizedString("Member", comment: ""))"
        self.btnJoin.isHidden = (groupData.groupmembers?.count ?? 0) >= 8
        let buttonTitle = groupData.groupType == 0 ? NSLocalizedString("Request to join", comment: "") : NSLocalizedString("Join Group", comment: "")
        
        if groupData.groupmembers?.contains(where: {$0.userID == Store.userDetails?.id}) == true {
            self.btnJoin.setTitle( NSLocalizedString("Open", comment: ""), for: .normal)
        } else {
            self.btnJoin.setTitle(buttonTitle, for: .normal)
        }
        
        if let obj = groupData.groupmembers?.first(where: {$0.isAdmin == 1}) {
            self.groupAdminNameLbl.text = "\(NSLocalizedString("Created by", comment: "")) \(obj.username ?? "")"
        } else {
            self.groupAdminNameLbl.text = ""
        }
        
        self.setAndStartInstrcution()
    }
    
    private func setAndStartInstrcution() {
        let isShown = UserDefaults.standard.object(forKey: "isShowJoinGroupInstruction") as? Bool ?? false
        if !isShown {
            self.setUpInstruction { [weak self] in
                self?.startInstruction()
            }
        }
    }
    
    
}
