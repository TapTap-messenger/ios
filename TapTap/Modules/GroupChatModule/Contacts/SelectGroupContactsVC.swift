//
//  SelectGroupContactsVC.swift
//  TapTap
//
//

import UIKit
import Combine
import SkeletonView

class SelectGroupContactsVC: UIViewController {
    
    // MARK: - Outlets
    @IBOutlet weak var contactTV: UITableView!
    @IBOutlet weak var collVw: UICollectionView!
    @IBOutlet weak var collVwHeight: NSLayoutConstraint!
    @IBOutlet weak var searchTF: UITextField!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var btnCreate: UIButton!
    
    // MARK: - Properties
    enum isNavFrom {
        case createGroup
        case addMembers
        case addPublicPost
    }
    
    private var viewModel = GroupChatViewModel()
    private var cancellables = Set<AnyCancellable>()
    private var userIds: [FriendListModelBody] = []
    var groupInfo: GroupInfoBody?
    var isFrom: isNavFrom = .createGroup
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupView()
        self.registerXib()
        self.bindViewModel()
        self.fetchFriendList()
    }
    
    deinit {
        print("SelectGroupContactsVC deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        collVw.addObserver(self, forKeyPath: "contentSize", options: .new, context: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        collVw.removeObserver(self, forKeyPath: "contentSize")
    }
    
    // MARK: - Actions
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnCreateGroup(_ sender: UIButton) {
        if userIds.isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select atleast one friend", comment: ""))
            return
        }
        
        if self.isFrom == .createGroup || self.isFrom == .addPublicPost {
            if userIds.count > 7 {
                CommonUtilities.shared.showAlert(message: NSLocalizedString("You can select a maximum of 7 members only", comment: ""))
                return
            }
            let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "CreateGroupDetailsVC") as? CreateGroupDetailsVC else { return }
            vc.userIds = self.userIds
            vc.isFrom = self.isFrom == .addPublicPost ? .addPublicPost : .createGroup
            vc.onGroupCreated = { [weak self] groupInfo in
                guard let self = self else { return }
                
                self.navigationController?
                            .viewControllers
                            .compactMap { $0 as? GroupListForPostVC }
                            .first?
                            .callBack?(groupInfo)
                        self.navigationController?.dismiss(animated: true)
                
            }
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        } else if self.isFrom == .addMembers {
            if let groupInfo = self.groupInfo, let groupID = groupInfo.id {
                
                let totalCount = ((self.userIds.count) + (groupInfo.groupmembers?.count ?? 0))
                
                if totalCount > 8 {
                    CommonUtilities.shared.showAlert(message: NSLocalizedString("You can select a maximum of 7 members only", comment: ""))
                    return
                }
                
//                if groupInfo.groupType == 2 && totalCount > 100 {
//                    CommonUtilities.shared.showAlert(message: NSLocalizedString("Maximum 100 member can be in this group", comment: ""))
//                    return
//                }
                
                let membersIds = self.userIds.compactMap({$0.userId?.description ?? "0"}).joined(separator: ",")
                self.viewModel.addGroupMemberAPI(groupId: groupID, memberIds: membersIds)
            }
        }
        
    }
    
    @objc func profileTap(_ gesture: UITapGestureRecognizer) {
        self.view.endEditing(true)
        
        let location = gesture.location(in: contactTV)
        
        guard let indexPath = contactTV.indexPathForRow(at: location) else { return }
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let user = viewModel.groupedFriends[indexPath.section].value[indexPath.row]
        
        guard let userId = user.userId, userId != Store.userDetails?.id else { return }
        
        guard let vc = storyboard.instantiateViewController(identifier: "ProfileInfoVC") as? ProfileInfoVC else { return }
        
        vc.hidesBottomBarWhenPushed = true
        vc.profileID = userId
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - Functions
extension SelectGroupContactsVC {
    
    private func registerXib() {
        searchTF.addTarget(self, action: #selector(searchTextChanged(_:)), for: .editingChanged)
        contactTV.delegate = self
        contactTV.dataSource = self
        contactTV.register(UINib(nibName: String(describing: SelectContactsTVC.self), bundle: nil), forCellReuseIdentifier: String(describing: SelectContactsTVC.self))
        contactTV.register(UINib(nibName: String(describing: ContactsHeaderCell.self), bundle: nil),
                           forCellReuseIdentifier: String(describing: ContactsHeaderCell.self))
    }
    
    private func setupView() {
        let buttonTitle = self.isFrom == .addMembers ? NSLocalizedString("Done", comment: "") :
        NSLocalizedString("Create group", comment: "")
        self.btnCreate.setTitle(buttonTitle, for: .normal)
        self.titleLbl.text = self.isFrom == .addMembers ? NSLocalizedString("Add more members", comment: "") : NSLocalizedString("Select contacts", comment: "")
    }
    
    private func fetchFriendList() {
        self.viewModel.getFriendList()
    }
    
    private func bindViewModel() {
        
        self.viewModel.$friendListState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleFriendListState(state)
            }.store(in: &cancellables)
        
        
        self.viewModel.$addMemberState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleAddMemeberState(state)
            }.store(in: &cancellables)
        
        self.viewModel.$groupedFriends
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.contactTV.reloadData()
                self.setNoData()
            }
            .store(in: &cancellables)
        
    }
    
    private func handleAddMemeberState(_ state: AppState<NewCommonModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.showLoadingIndicator()
        case .success(_):
            print("Friend List fetch ---")
            self.hideLoadingIndicator()
            self.navigationController?.popViewController(animated: true)
        case .failure(let error):
            print("handleFriendListState error---",error.localizedDescription)
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default: break
            
        }
    }
    
    
    private func handleFriendListState(_ state: AppState<FriendListModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.contactTV.showAnimatedGradientSkeleton()
        case .success(_):
            print("Friend List fetch ---")
            self.contactTV.hideSkeleton()
        case .failure(let error):
            print("handleFriendListState error---",error.localizedDescription)
            self.contactTV.hideSkeleton()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default: break
            
        }
    }
    
    private func setNoData() {
        if viewModel.groupedFriends.isEmpty {
            self.contactTV.setNoDataMessage(NSLocalizedString("No list found",comment: ""), txtColor: .white)
        } else {
            self.contactTV.backgroundView = nil
        }
    }
    
    @objc private func searchTextChanged(_ textField: UITextField) {
        self.viewModel.searchFriends(query: textField.text ?? "")
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if (keyPath == "contentSize") {
            if let newvalue = change?[.newKey]{
                let newsize  = newvalue as! CGSize
                self.collVwHeight.constant = newsize.height > 104 ? 104 : newsize.height
            }
        }
    }
    
    
}

extension SelectGroupContactsVC: SkeletonTableViewDataSource {
    
    func collectionSkeletonView(_ skeletonView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 6
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> ReusableCellIdentifier {
        return String(describing: SelectContactsTVC.self)
    }
    
    
}

extension SelectGroupContactsVC: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return viewModel.groupedFriends.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard section < viewModel.groupedFriends.count else { return 0 }
        return viewModel.groupedFriends[section].value.count
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: String(describing: SelectContactsTVC.self),
            for: indexPath
        ) as? SelectContactsTVC else { return UITableViewCell() }
        
        let user = viewModel.groupedFriends[indexPath.section].value[indexPath.row]
        
        cell.selectionStyle = .none
        cell.listing = user
        cell.selcetedCircleImage.isHidden = false
        cell.adminLabel.isHidden = true
        cell.contactImage.isUserInteractionEnabled = true
        let gesture = UITapGestureRecognizer(target: self, action: #selector(profileTap))
        cell.contactImage.addGestureRecognizer(gesture)
        
        let isSelected = userIds.contains(where: { $0.userId == user.userId })
        cell.selcetedCircleImage.image = isSelected ? UIImage(named: "yellowCircle") : UIImage(named: "unSelctedCircle")
        
        // Grey out if already in group
        if (isFrom == .addMembers),
           groupInfo?.groupmembers?.contains(where: { $0.userID == user.userId }) == true {
            cell.isUserInteractionEnabled = false
            cell.contentView.alpha = 0.5
            cell.selcetedCircleImage.image = UIImage(named: "yellowCircle") // show tick
            cell.adminLabel.isHidden = true
        } else {
            cell.isUserInteractionEnabled = true
            cell.contentView.alpha = 1.0
            cell.adminLabel.isHidden = true
        }
        
        return cell
    }
    
    
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        guard section < viewModel.groupedFriends.count,
              let cell = tableView.dequeueReusableCell(
                  withIdentifier: String(describing: ContactsHeaderCell.self)
              ) as? ContactsHeaderCell else {
            return nil
        }
        
        cell.titleLabel.text = viewModel.groupedFriends[section].key
        return cell.contentView
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 30
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let user = viewModel.groupedFriends[indexPath.section].value[indexPath.row]
        
        if user.groupStatus == 0 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("This user doesn’t allow being added to groups", comment: ""))
            return
        }
        
        // Prevent tapping on already-in-group members
        if (isFrom == .addMembers),
           groupInfo?.groupmembers?.contains(where: { $0.userID == user.userId }) == true {
            return
        }
        
        if let index = userIds.firstIndex(where: { $0.id == user.id }) {
            userIds.remove(at: index)
        } else {
            userIds.append(user)
        }
        
        tableView.reloadRows(at: [indexPath], with: .none)
        self.collVw.reloadData()
        if userIds.count > 6 {
            let indexPath = IndexPath(item: userIds.count - 1 , section: 0)
            self.collVw.scrollToItem(at: indexPath, at: .bottom, animated: true)
        }
    }
    
    
}

extension SelectGroupContactsVC: UICollectionViewDelegate, UICollectionViewDataSource , UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return userIds.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collVw.dequeueReusableCell(withReuseIdentifier: "SelectContactsCVC", for: indexPath) as? SelectContactsCVC else {
            return UICollectionViewCell()
        }
        cell.listing = userIds[indexPath.row]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        userIds.remove(at: indexPath.row)
        collectionView.reloadData()
        contactTV.reloadData()
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (collectionView.frame.size.width / 2) - 4, height: 30)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 4
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 4
    }
    
}
