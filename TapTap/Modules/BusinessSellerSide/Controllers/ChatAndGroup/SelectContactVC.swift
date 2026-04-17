//
//  SelectContactVC.swift
//  TapTap
//
//  Created by cql136 on 26/07/22.
//

import UIKit

class SelectContactVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var contactTableView: UITableView!
    @IBOutlet weak var lblHeder: UILabel!
    @IBOutlet weak var searchField: UITextField!
    @IBOutlet weak var searchVw: UIView!
    @IBOutlet weak var createGroupVw: UIView!
    @IBOutlet weak var backBtnn: UIButton!
    
    //MARK: - VARIABLES
    private var viewModel = TopUserTopSeller()
    private var addFriendVM = AuthViewModel()
    private var allUsers: [TotalUserListModelBody] = []        // full API list
    private var filteredUsers: [TotalUserListModelBody] = []   // search results
    private var groupedAllUsers: [(key: String, value: [TotalUserListModelBody])] = []
    
    private var friendListData : [FriendListModelBody] = []
    var isnotFriendList = true
    var userID = Int()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if isnotFriendList {
            lblHeder.text = NSLocalizedString("New Chats", comment: "")
            searchVw.isHidden = false
            createGroupVw.isHidden = false
            searchField.delegate = self
            searchField.returnKeyType = .done
            searchField.autocorrectionType = .no
            contactTableView.register(UINib(nibName: String(describing: ContactsHeaderCell.self), bundle: nil),
                               forCellReuseIdentifier: String(describing: ContactsHeaderCell.self))
            
        } else {
            lblHeder.text = NSLocalizedString("All friends", comment: "")
            searchVw.isHidden = true
            createGroupVw.isHidden = true
            
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if isnotFriendList {
            listApiCall()
        } else {
            getFriendListApiCall()
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        view.endEditing(true) 
    }

    
    //MARK:  - ACTION
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    
    @IBAction func btnCreateGroup(_ sender: UIButton) {
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "SelectGroupContactsVC") as? SelectGroupContactsVC else { return }
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc func btnAddFriend(_ sender: UIButton) {
        let point = sender.convert(CGPoint.zero, to: contactTableView)
        guard let indexPath = contactTableView.indexPathForRow(at: point) else { return }
        
        if isnotFriendList {
            guard indexPath.section < groupedAllUsers.count,
                  indexPath.row < groupedAllUsers[indexPath.section].value.count else { return }
            let data = groupedAllUsers[indexPath.section].value[indexPath.row]
            
            if data.friendshipStatus == 0 {
                // Add Friend
                if let friendID = data.id {
                    addFriendVM.addFriendAPI(userId: friendID, status: 1) { [weak self] in
                        guard let self = self else { return }
                        self.updateFriendshipStatus(for: friendID, to: 1)
                        self.contactTableView.reloadRows(at: [indexPath], with: .none)
                    }
                }
            } else if data.friendshipStatus == 2 {
                // Remove Friend
                if let friendID = data.id {
                    CommonUtilities.shared.showAlertCustomeBtn(
                        message: NSLocalizedString("Are you sure to want to remove this user from friend list", comment: "")
                    ) { _ in
                        self.addFriendVM.unfollowUserAPI(userId: friendID) { [weak self] in
                            guard let self = self else { return }
                            self.updateFriendshipStatus(for: friendID, to: 0)
                            self.contactTableView.reloadRows(at: [indexPath], with: .none)
                        }
                    } CancelMove: { _ in
                        print("No tapped")
                    }
                }
            }
        } else {
            // Friend list screen
            if let userId = friendListData[indexPath.row].userId {
                CommonUtilities.shared.showAlertCustomeBtn(
                    message: NSLocalizedString("Are you sure to want to remove this user from friend list", comment: "")
                ) { _ in
                    self.addFriendVM.unfollowUserAPI(userId: userId) { [weak self] in
                        guard let self = self else { return }
                        self.friendListData.remove(at: indexPath.row)
                        self.contactTableView.deleteRows(at: [indexPath], with: .automatic)
                    }
                } CancelMove: { _ in
                    print("No tapped")
                }
            }
        }
    }

    @objc func profileTap(_ gesture: UITapGestureRecognizer) {
        self.view.endEditing(true)
       
        let location = gesture.location(in: contactTableView)
        
        guard let indexPath = contactTableView.indexPathForRow(at: location) else { return }
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        
        if isnotFriendList == false {
            // Friend list section
            let userId = friendListData[indexPath.row].userId
            guard let userId, userId != Store.userDetails?.id else { return }
            
            guard let vc = storyboard.instantiateViewController(identifier: "ProfileInfoVC") as? ProfileInfoVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.profileID = userId
            navigationController?.pushViewController(vc, animated: true)
            
        } else {
            // Grouped section
            let data = groupedAllUsers[indexPath.section].value[indexPath.row]
            let userId = data.id
            guard let userId, userId != Store.userDetails?.id else { return }
            
            guard let vc = storyboard.instantiateViewController(identifier: "ProfileInfoVC") as? ProfileInfoVC else { return }
            
            vc.hidesBottomBarWhenPushed = true
            vc.profileID = userId
            navigationController?.pushViewController(vc, animated: true)
        }
        
        
    }


    
    
//    @objc func btnAddFriend(_ sender: UIButton) {
//        print("btnAddFriend tag is-----------",sender.tag)
//        
//        let point = sender.convert(CGPoint.zero, to: contactTableView)
//            
//            // Find the indexPath
//            guard let indexPath = contactTableView.indexPathForRow(at: point) else { return }
//        
//        
//        if isnotFriendList {
//            
//            guard sender.tag < (listData?.count ?? 0) else {
//                print("Error: sender.tag (\(sender.tag)) is out of range for listData (count: \(listData?.count ?? 0))")
//                return
//            }
//            
//            if let friendshipStatus = listData?[sender.tag].friendshipStatus {
//                
//                if friendshipStatus == 0 {
//                    if let friendID = listData?[sender.tag].id {
//                        addFriendVM.addFriendAPI(userId: friendID, status: 1) {
//                            
//                            if let index = self.listData?.firstIndex(where: {$0.id == friendID}) {
//                                self.listData?[index].friendshipStatus = 1
//                            }
//                            
//                            if let index = self.filteredData?.firstIndex(where: {$0.id == friendID}) {
//                                self.filteredData?[index].friendshipStatus = 1
//                            }
//                            let point = sender.convert(CGPoint.zero, to: self.contactTableView)
//                            if let indexPath = self.contactTableView.indexPathForRow(at: point) {
//                                let cell = self.contactTableView.cellForRow(at: indexPath) as! SelectContactTVC
//                                cell.btnAddFriend.setImage(UIImage(named: "requestWaiting"), for: .normal)
//                                cell.btnAddFriend.isUserInteractionEnabled = false
//                            }
//                        }
//                    }
//                } else if friendshipStatus == 2 {
//                    if let friendID = listData?[sender.tag].id {
//                        CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString("Are you sure to want to remove this user from friend list", comment: "")) { yess in
//                            self.addFriendVM.unfollowUserAPI(userId: friendID) {
//                                
//                                if let index = self.listData?.firstIndex(where: {$0.id == friendID}) {
//                                    self.listData?[index].friendshipStatus = 0
//                                }
//                                
//                                if let index = self.filteredData?.firstIndex(where: {$0.id == friendID}) {
//                                    self.filteredData?[index].friendshipStatus = 0
//                                }
//                                let point = sender.convert(CGPoint.zero, to: self.contactTableView)
//                                if let indexPath = self.contactTableView.indexPathForRow(at: point) {
//                                    let cell = self.contactTableView.cellForRow(at: indexPath) as! SelectContactTVC
//                                    cell.btnAddFriend.setImage(UIImage(named: "addFriendIcon"), for: .normal)
//                                    cell.btnAddFriend.isUserInteractionEnabled = true
//                                }
//                            }
//                        } CancelMove: { no in
//                            print("No tapped")
//                        }
//                    }
//                }
//            }
//        } else {
//            if let userId = friendListData[sender.tag]?.userId {
//                CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString("Are you sure to want to remove this user from friend list", comment: "")) { yess in
//                    self.addFriendVM.unfollowUserAPI(userId: userId) {
//                        self.friendListData.remove(at: sender.tag)
//                        self.contactTableView.reloadData()
//                    }
//                } CancelMove: { no in
//                    print("No tapped")
//                }
//            }
//        }
//    }
}

//MARK: - EXTENSION TABLE DELEGATE,DATASOURCE
extension SelectContactVC: UITableViewDelegate,UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return isnotFriendList ? (groupedAllUsers.count) : 1
    }
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isnotFriendList {
            guard section < groupedAllUsers.count else { return 0 }
            return groupedAllUsers[section].value.count
        } else {
            return friendListData.count
        }
    
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        guard section < groupedAllUsers.count,
              let cell = tableView.dequeueReusableCell(
                  withIdentifier: String(describing: ContactsHeaderCell.self)
              ) as? ContactsHeaderCell else {
            return nil
        }
        
        cell.titleLabel.text = groupedAllUsers[section].key
        return cell.contentView
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return isnotFriendList ? (30) : 0
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard let cell = contactTableView.dequeueReusableCell(withIdentifier: "SelectContactTVC") as? SelectContactTVC else {
            return UITableViewCell()
        }
        cell.btnAddFriend.removeTarget(nil, action: nil, for: .allEvents)
        cell.btnAddFriend.addTarget(self, action: #selector(btnAddFriend(_:)), for: .touchUpInside)
        cell.contactProfileImage.isUserInteractionEnabled = true
        let gesture = UITapGestureRecognizer(target: self, action: #selector(profileTap))
        cell.contactProfileImage.addGestureRecognizer(gesture)
        if isnotFriendList {
            
            //let data = listData?[indexPath.row]
            let data = groupedAllUsers[indexPath.section].value[indexPath.row]
            cell.contactProfileImage.imageLoad2(imageUrl: data.image ?? "")
            cell.contactNameLbl.text = data.username ?? appName
            
            if data.friendshipStatus == 0 {
                cell.btnAddFriend.setImage(UIImage(named: "addFriendIcon"), for: .normal)
                cell.btnAddFriend.isUserInteractionEnabled = true
            } else if data.friendshipStatus == 1 {
                cell.btnAddFriend.setImage(UIImage(named: "requestWaiting"), for: .normal)
                cell.btnAddFriend.isUserInteractionEnabled = false
            } else {
                cell.btnAddFriend.setImage(UIImage(named: "RemoveFriend"), for: .normal)
                cell.btnAddFriend.isUserInteractionEnabled = true
            }
            
        }
        //FriendList
        else {
            cell.btnAddFriend.setImage(UIImage(named: "RemoveFriend"), for: .normal)
            cell.btnAddFriend.isUserInteractionEnabled = true
            cell.contactNameLbl.text = friendListData[indexPath.row].userName ?? ""
            cell.contactProfileImage.imageLoad3(imageUrl: friendListData[indexPath.row].userImage ?? "")
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if isnotFriendList == false {
            let data = friendListData[indexPath.row]
            
            guard let userID = data.userId , userID != Store.userDetails?.id else { return }
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "WebRTCChatVC") as? WebRTCChatVC else { return }
            vc.userName = data.userName ?? ""
            vc.userImage = data.userImage ?? ""
            vc.otherUserID = String(userID)
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        } else {
           // let data = listData?[indexPath.row]
            let data = groupedAllUsers[indexPath.section].value[indexPath.row]
            guard let userID = data.id, userID != Store.userDetails?.id, data.friendshipStatus == 2 else { return }
            
                let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "WebRTCChatVC") as? WebRTCChatVC else { return }
                vc.userName = data.username ?? ""
                vc.userImage = data.image ?? ""
                vc.otherUserID = String(userID)
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

//search 
extension SelectContactVC: UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if let searchBarText = textField.text,
           let textRange = Range(range, in: searchBarText) {
            
            let updatedText = searchBarText.replacingCharacters(in: textRange, with: string)
            let trimmedString = updatedText.trimmingCharacters(in: .whitespacesAndNewlines)
            
            if trimmedString.isEmpty {
                filteredUsers = allUsers
            } else {
                filteredUsers = allUsers.filter { user in
                    user.username?.range(of: trimmedString, options: .caseInsensitive) != nil
                }
            }
            
            setNoResult()
            groupedAllUsers = makeGroupedAllUsers(from: filteredUsers)
            contactTableView.reloadData()
        }
        return true
    }

    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    
    
    
}

//MARK: - API'S
extension SelectContactVC {
    
    
    private func listApiCall() {
        self.contactTableView.delegate = self
        self.contactTableView.dataSource = self
        viewModel.getTotalUserListApi { [weak self] data in
            guard let self = self else { return }
            self.searchField.becomeFirstResponder()
            
            let users = data?.filter({ $0.id != Store.userDetails?.id ?? 0 && $0.id != nil}).reversed() ?? []
            self.allUsers = users
            self.filteredUsers = users
            self.groupedAllUsers = self.makeGroupedAllUsers(from: self.filteredUsers)
            self.contactTableView.reloadData()
        }
    }

    
    private func setNoResult() {
        DispatchQueue.main.async {
            if (self.groupedAllUsers.isEmpty) {
                self.contactTableView.setNoDataMessage(NSLocalizedString("No user found",comment: ""), txtColor: .white)
            } else {
                self.contactTableView.backgroundView = nil
            }
        }
    }
    
    
    private func getFriendListApiCall() {
        self.contactTableView.delegate = self
        self.contactTableView.dataSource = self
        addFriendVM.getFriendList { [weak self] data in
            guard let self = self else { return }
            self.friendListData = data?.filter({$0.userId != nil}).sorted {
                ($0.userName ?? "").localizedStandardCompare($1.userName ?? "") == .orderedAscending
            } ?? []
            if self.friendListData.count == 0 {
                self.contactTableView.setNoDataMessage(NSLocalizedString("No list found",comment: ""), txtColor: .white)
            }
            else {
                self.contactTableView.backgroundView = nil
            }
            
            self.contactTableView.reloadData()
        }
    }
    
    
    private func updateFriendshipStatus(for userId: Int, to newStatus: Int) {
        // 1. Update in allUsers
        if let index = allUsers.firstIndex(where: { $0.id == userId }) {
            allUsers[index].friendshipStatus = newStatus
        }

        // 2. Update in filteredUsers
        if let index = filteredUsers.firstIndex(where: { $0.id == userId }) {
            filteredUsers[index].friendshipStatus = newStatus
        }

        // 3. Rebuild groupedAllUsers
        groupedAllUsers = makeGroupedAllUsers(from: filteredUsers)
    }

    
    
    private func makeGroupedAllUsers(from list: [TotalUserListModelBody]) -> [(key: String, value: [TotalUserListModelBody])] {
        let groupedDict = Dictionary(grouping: list) { friend -> String in
            guard let firstChar = friend.username?.first else { return "#" }
            return String(firstChar).uppercased()
        }
        
        return groupedDict
            .map { (key: $0.key, value: $0.value.sorted { ($0.username ?? "") < ($1.username ?? "") }) }
            .sorted {
                if $0.key == "#" { return false }   // "#" should come last
                if $1.key == "#" { return true }    // "#" should come last
                return $0.key < $1.key              // otherwise normal A–Z
            }
    }
    
}
