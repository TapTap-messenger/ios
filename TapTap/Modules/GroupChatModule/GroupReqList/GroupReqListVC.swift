//
//  GroupReqListVC.swift
//  TapTap
//
//  Created by cqlm2 on 17/09/25.
//

import UIKit
import Combine
import SkeletonView

class GroupReqListVC: UIViewController {

    @IBOutlet weak var tblVw: UITableView!
    
    var groupID : Int?
    private var viewModel = GroupChatViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        bindViewModel()
        getGroupReqList()
    }
    
    @IBAction func btnBackAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @objc private func btnDeclineAction(_ sender: UIButton) {
        guard let groupID = self.viewModel.groupReqListBody[sender.tag].groupID, let userID = self.viewModel.groupReqListBody[sender.tag].userID  else { return }
        
        viewModel.responseToGroupReqAPI(groupId: groupID, userId: userID, action: 2)
    }
    
    @objc private func btnAcceptAction(_ sender: UIButton) {
        guard let groupID = self.viewModel.groupReqListBody[sender.tag].groupID, let userID = self.viewModel.groupReqListBody[sender.tag].userID  else { return }
        
        viewModel.responseToGroupReqAPI(groupId: groupID, userId: userID, action: 1)
        
    }

}
extension GroupReqListVC {
    
    private func getGroupReqList() {
        if let groupID = self.groupID {
            self.viewModel.groupReqListAPI(groupId: groupID)
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    private func bindViewModel() {
        self.viewModel.$groupReqListState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleReqListState(state)
            }.store(in: &cancellables)
        
        self.viewModel.$respondeToGroupReqState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleRespondeReqState(state)
            }.store(in: &cancellables)
        
        self.viewModel.$groupReqListBody
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.tblVw.reloadData()
                self.setNoDataMsg(count: self.viewModel.groupReqListBody.count)
            }.store(in: &cancellables)
        
    }
    
    
    private func handleReqListState(_ state: AppState<GroupRequestsModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.tblVw.showAnimatedGradientSkeleton()
        case .success:
            print("RequestList fetch  successfully---")
            self.tblVw.hideSkeleton()
        case .failure(let error):
            print("handleReqListState error---",error.localizedDescription)
            self.tblVw.hideSkeleton()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default: break
            
        }
    }
    
    
    private func handleRespondeReqState(_ state: AppState<NewCommonModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.showLoadingIndicator()
        case .success:
            print("RequestList fetch  successfully---")
            self.hideLoadingIndicator()
        case .failure(let error):
            print("handleReqListState error---",error.localizedDescription)
            self.hideLoadingIndicator()
            self.getGroupReqList()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default: break
            
        }
    }
    
    private func setNoDataMsg(count: Int) {
        if count == 0 {
            self.tblVw.setNoDataMessage("No request found", txtColor: .white)
        } else {
            self.tblVw.backgroundView = nil
        }
    }
    
}

extension GroupReqListVC: SkeletonTableViewDataSource {
    
    func collectionSkeletonView(_ skeletonView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 5
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> ReusableCellIdentifier {
        return String(describing: GroupReqListTVC.self)
    }
    
    
}

extension GroupReqListVC : UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.viewModel.groupReqListBody.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tblVw.dequeueReusableCell(withIdentifier: String(describing: GroupReqListTVC.self), for: indexPath) as? GroupReqListTVC else {
            return UITableViewCell()
        }
        cell.listing = self.viewModel.groupReqListBody[indexPath.row]
        cell.btnAccept.tag = indexPath.row
        cell.btnReject.tag = indexPath.row
        cell.btnAccept.addTarget(self, action: #selector(btnAcceptAction(_:)), for: .touchUpInside)
        cell.btnReject.addTarget(self, action: #selector(btnDeclineAction(_:)), for: .touchUpInside)
        return cell
    }
    
    
    
    
}
