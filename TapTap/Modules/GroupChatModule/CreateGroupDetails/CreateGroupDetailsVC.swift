//
//  GroupDetailsVC.swift
//  Taptap
//
//  Created by GauravDhiman on 18/07/25.
//

import UIKit
import Combine
import IQKeyboardManagerSwift

class CreateGroupDetailsVC: UIViewController {
    
    //MARK: Outlets
    @IBOutlet weak var membersTV: UITableView!
    @IBOutlet weak var groupNameTF: UITextField!
    @IBOutlet weak var tblheight: NSLayoutConstraint!
    @IBOutlet weak var groupImgVw: UIImageView!
    @IBOutlet weak var groupTypeLbl: UILabel!
    @IBOutlet weak var msgTimerLbl: UILabel!
    @IBOutlet weak var categoryTypeLbl: UILabel!
    @IBOutlet weak var subCatTypeLbl: UILabel!
    @IBOutlet weak var subCatVw: UIView!
    @IBOutlet weak var descTxtVw: IQTextView!
    
    private var viewModel = GroupChatViewModel()
    private var cancellables = Set<AnyCancellable>()
    var onGroupCreated: ((GroupChatListBody?) -> Void)?
    var userIds: [FriendListModelBody] = []
    var msgTimerType = 0
    var msgGroupType = 0
    var groupSaveContent = 1
    var isFrom: isNavFrom = .createGroup
    
    enum isNavFrom {
        case createGroup
        case addPublicPost
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initLoads()
        bindViewModel()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        membersTV.addObserver(self, forKeyPath: "contentSize", options: .new, context: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        membersTV.removeObserver(self, forKeyPath: "contentSize")
    }
    
    //MARK: Actions
    
    @IBAction func didTapBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func didTapCamera(_ sender: Any) {
        ImagePicker().pickImage(self) { [weak self] (image) in
            guard let self = self else { return }
            self.groupImgVw.image = image
        }
    }
    
    @IBAction func didTapCreateGroup(_ sender: Any) {
        createGroupAPI()

    }
    
    @IBAction func didTapGroupType(_ sender: Any) {
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupTypeVC") as? GroupTypeVC else { return }
        vc.hidesBottomBarWhenPushed = true
        vc.selectedIndex = self.msgGroupType
        vc.groupMemberCount = self.userIds.count + 1 // for admin count
        vc.groupSaveContent = self.groupSaveContent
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
    
    @IBAction func didTapTemporaryMessage(_ sender: Any) {
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "MessageTimerVC") as? MessageTimerVC else { return }
        vc.hidesBottomBarWhenPushed = true
        vc.selectedIndex = self.msgTimerType
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.callBack = { [weak self] timeType,timeTitle in
            guard let self = self else { return }
            self.msgTimerType = timeType
            self.msgTimerLbl.text = timeTitle
            print("msgTimerType----",timeType)
        }
        self.present(vc, animated: true)
    }
    
    @IBAction func didTapCategory(_ sender: Any) {
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupCategoryVC") as? GroupCategoryVC else { return }
        vc.screenType = .category
        vc.categoryName = self.categoryTypeLbl.text ?? ""
        vc.hidesBottomBarWhenPushed = true
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.callBack = { [weak self] groupCatName in
            guard let self = self else { return }
            if groupCatName != self.categoryTypeLbl.text {
                self.subCatTypeLbl.text = ""
                self.subCatVw.alpha = 0.4
                
            }
            self.categoryTypeLbl.text = groupCatName
            self.openSubCategory()
        }
        self.present(vc, animated: true)
    }
    
    @IBAction func didTapSubCategory(_ sender: Any) {
        self.openSubCategory()
    }
    
    @IBAction func didTapAddContacts(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

//MARK: - Extension Functions
extension CreateGroupDetailsVC {
    
    private func initLoads() {
        membersTV.delegate = self
        membersTV.dataSource = self
        descTxtVw.delegate = self
        membersTV.register(UINib(nibName: String(describing: SelectContactsTVC.self), bundle: nil), forCellReuseIdentifier: String(describing: SelectContactsTVC.self))
        membersTV.reloadData()
    }
    
    private func bindViewModel() {
        
        self.viewModel.$createGroupState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleCreateGroupState(state)
            }.store(in: &cancellables)
        
    }
    
    private func handleCreateGroupState(_ state: AppState<CreateGroupModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.showLoadingIndicator()
        case .success(let response):
            print(" Group Created ---")
            self.hideLoadingIndicator()
            
            if isFrom == .addPublicPost {
                let obj = GroupChatListBody(groupID: response?.body?.id ?? 0,groupName: response?.body?.name ?? "", groupImage: response?.body?.image ?? "")
                self.onGroupCreated?(obj)
            } else {
                self.navigateToGroupChat(response)
            }
            
           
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
    
    private func createGroupAPI() {
        let groupName = self.groupNameTF.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let groupDesc = self.descTxtVw.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let groupImg = self.groupImgVw.image ?? UIImage()
        let membersIds = self.userIds.compactMap({$0.userId?.description ?? "0"}).joined(separator: ",")
        let category = self.categoryTypeLbl.text ?? ""
        let subCategory = self.subCatTypeLbl.text ?? ""
        self.viewModel.createGroupAPI(image: groupImg, name: groupName, memberIds: membersIds, description: groupDesc, groupType: self.msgGroupType, msgType: self.msgTimerType,saveContent: self.groupSaveContent,category: category,subCategory: subCategory)
    }
    
    
    private func navigateToGroupChat(_ info: CreateGroupModel?) {
        if let groupID = info?.body?.id {
            let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupChatVC") as? GroupChatVC else { return }
            vc.groupId = groupID
            vc.groupName = info?.body?.name ?? appName
            vc.groupImg = info?.body?.image ?? ""
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
       
    }
    
    
    private func openSubCategory() {
        
        guard let category = self.categoryTypeLbl.text, !category.isEmpty else { return }
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupCategoryVC") as? GroupCategoryVC else { return }
        vc.screenType = .subCategory
        vc.categoryName = self.categoryTypeLbl.text ?? ""
        vc.subCategoryName = self.subCatTypeLbl.text ?? ""
        vc.hidesBottomBarWhenPushed = true
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.callBack = { [weak self] groupSubCatName in
            guard let self = self else { return }
            self.subCatVw.alpha = 1.0
            self.subCatTypeLbl.text = groupSubCatName
        }
        self.present(vc, animated: true)
        
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if (keyPath == "contentSize") {
            if let newvalue = change?[.newKey]{
                let newsize  = newvalue as! CGSize
                tblheight.constant = newsize.height
            }
        }
    }
    
    
}

//MARK: Extension Tableview
extension CreateGroupDetailsVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return userIds.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = membersTV.dequeueReusableCell(withIdentifier: String(describing: SelectContactsTVC.self), for: indexPath) as! SelectContactsTVC
        cell.listing = userIds[indexPath.row]
        cell.selcetedCircleImage.isHidden = true
        cell.adminLabel.isHidden = true
        cell.selectionStyle = .none
        return cell
    }
}


extension CreateGroupDetailsVC: UITextViewDelegate {
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        return (textView.text?.count ?? 0) + (text.count - range.length) <= 180
    }
    
}
