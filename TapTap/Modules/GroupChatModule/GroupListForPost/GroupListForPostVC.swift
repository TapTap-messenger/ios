//
//  GroupListForPostVC.swift
//  TapTap
//
//  Created by cqlm2 on 21/01/26.
//

import UIKit
import Combine
import SkeletonView

class GroupListForPostVC: UIViewController {
    
    @IBOutlet weak var tblVw: UITableView!
    
    private var groupVM = GroupChatViewModel()
    private var cancellables = Set<AnyCancellable>()
    private var selectedIndex = -1
    var callBack: ((GroupChatListBody?) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tblVw.showsVerticalScrollIndicator = false
        self.bindViewModel()
        self.groupVM.getGroupList(type: 1)
    }
    
    
    @IBAction func btnDismiss(_ sender: UIButton) {
        self.dismiss(animated: true) {
            self.callBack?(nil)
        }
    }
    
    @IBAction func btnAddNewGroup(_ sender: UIButton) {
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "SelectGroupContactsVC") as? SelectGroupContactsVC else { return }
        vc.hidesBottomBarWhenPushed = true
        vc.isFrom = .addPublicPost
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnSelect(_ sender: UIButton) {
        if self.selectedIndex == -1 {
            return
        }
        self.dismiss(animated: true) {
            self.callBack?(self.groupVM.groupListBody[self.selectedIndex])
        }
    }
    
}

extension GroupListForPostVC: SkeletonTableViewDataSource {
    
    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> ReusableCellIdentifier {
        return "GroupListForPostTVC"
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 8
    }
    
}

extension GroupListForPostVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.groupVM.groupListBody.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tblVw.dequeueReusableCell(withIdentifier: "GroupListForPostTVC") as? GroupListForPostTVC else { return  UITableViewCell() }
        cell.listing = self.groupVM.groupListBody[indexPath.row]
        cell.radioIcon.image = self.selectedIndex == indexPath.row ? UIImage(named: "ic_circlefill") : UIImage(named: "circle_ic")
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.selectedIndex = indexPath.row
        self.tblVw.reloadData()
    }
    
}

extension GroupListForPostVC {
    
    private func bindViewModel() {
        self.groupVM.$groupListState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleGroupListState(state)
            }.store(in: &cancellables)
    }
    
    
    private func handleGroupListState(_ state: AppState<GroupChatListModel>) {
        switch state {
            
        case .loading:
            self.tblVw.showAnimatedGradientSkeleton()
        case .success:
            self.groupVM.filterGroupForAdmin()
            self.tblVw.hideSkeleton()
            self.tblVw.reloadData()
            self.setNoData(count: self.groupVM.groupListBody.count)
        case .failure(let error):
            print("handleGroupListState error---",error.localizedDescription)
            self.tblVw.hideSkeleton()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default: break
            
        }
    }
    
    private func setNoData(count: Int) {
        if count == 0 {
            self.tblVw.setNoDataMessage(NSLocalizedString("No group found", comment: ""), txtColor: .white)
        } else {
            self.tblVw.backgroundView = nil
        }
    }
    
}
