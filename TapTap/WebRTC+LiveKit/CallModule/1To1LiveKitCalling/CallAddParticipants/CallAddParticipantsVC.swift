//
//  CallAddParticipantsVC.swift
//  TapTap
//
//  Created by cqlm2 on 26/02/26.
//

import UIKit
import Combine
import SkeletonView
import LiveKit

class CallAddParticipantsVC: UIViewController {
    
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var collVw: UICollectionView!
    @IBOutlet weak var collBgVw: UIView!
    @IBOutlet weak var searchTF: UITextField!
    @IBOutlet weak var maxCountLbl: UILabel!
    
    private var viewModel = GroupChatViewModel()
    private var cancellables = Set<AnyCancellable>()
    private let maxParticipants = 7
    weak var callingVC: LiveKitCallVC?
    private var existingParticipantIds: Set<Int> = []
    private var selectedIds: Set<Int> = []
    var callBack: (([Int]) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.collVw.delegate = nil
        self.collVw.dataSource = nil
        self.observeParticipants()
        //self.extractExistingParticipants()
        self.updateCountLabel()
        self.bindViewModel()
        self.fetchFriendList()
        self.setUpSearch()
    }
    
    deinit {
        print("Call Add Participants VC deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    @IBAction func btnDismiss(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnAddParticipants(_ sender: UIButton) {
        if selectedIds.count == 0 || selectedIds.count > 8 {
            return
        }
        guard let callingVC = callingVC else { return }
        let participants = selectedIds.map({String($0)})
        callingVC.callingVM.addParticipantToCall(callId: callingVC.callId, participants: participants)
        
    }
}

extension CallAddParticipantsVC {
    
    private func fetchFriendList() {
        self.viewModel.getFriendList()
    }
    
    private func setUpSearch() {
        searchTF.addTarget(self, action: #selector(searchTextChanged(_:)), for: .editingChanged)
    }
    
    @objc private func searchTextChanged(_ textField: UITextField) {
        self.viewModel.searchFriends(query: textField.text ?? "")
    }
    
    private func updateCountLabel() {
        let total = existingParticipantIds.count + selectedIds.count
        maxCountLbl.text = "\(total)/\(maxParticipants)"
        maxCountLbl.textColor = total == maxParticipants ? .systemRed : .white
    }
    
    private func extractExistingParticipants() {
        
        existingParticipantIds.removeAll()
        
        guard let participants = callingVC?.remoteParticipants else { return }
        
        for participant in participants {
            if let identity = participant.identity?.stringValue,
               let intId = Int(identity) {
                existingParticipantIds.insert(intId)
            }
        }
    }
    
    private func observeParticipants() {
        guard let callingVC else { return }

//        callingVC?.$remoteParticipants
//            .receive(on: DispatchQueue.main)
//            .sink { [weak self] participants in
//                guard let self = self else { return }
//                self.handleParticipantUpdate(participants)
//            }
//            .store(in: &cancellables)
        
        
        existingParticipantIds = callingVC.participantIds
            tblVw.reloadData()
            updateCountLabel()
        
        callingVC.$participantIds
            .receive(on: DispatchQueue.main)
            .sink { [weak self] ids in

                guard let self else { return }

                self.existingParticipantIds = ids

                self.selectedIds = self.selectedIds.subtracting(ids)

                self.tblVw.reloadData()

                self.updateCountLabel()
            }.store(in: &cancellables)
        
        
        callingVC.callingVM.$inviteCallState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state, participant in
                guard let self = self else { return }
                self.handleInviteState(state, participant)
            }.store(in: &cancellables)
        
    }
    
    private func handleParticipantUpdate(_ participants: [RemoteParticipant]) {
       
        existingParticipantIds.removeAll()
        
        for participant in participants {
            if let identity = participant.identity?.stringValue,
               let intId = Int(identity) {
                existingParticipantIds.insert(intId)
            }
        }
        // Remove users from selected list if they joined via someone else
        selectedIds = selectedIds.subtracting(existingParticipantIds)
       
        tblVw.reloadData()
      //  collVw.performBatchUpdates(nil)
        collBgVw.isHidden = true
        updateCountLabel()
    }
    
    private func bindViewModel() {
        self.viewModel.$friendListState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleFriendListState(state)
            }.store(in: &cancellables)
        
        
        self.viewModel.$friendListBody
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.tblVw.reloadData()
            }.store(in: &cancellables)
        
       
    }
    
    private func handleFriendListState(_ state: AppState<FriendListModel>) {
        switch state {
            
        case .loading:
            self.tblVw.showAnimatedGradientSkeleton()
            
        case .success:
            self.tblVw.hideSkeleton()
            self.setNoData()
            
        case .failure(let error):
            self.tblVw.hideSkeleton()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
            
        default: break
            
        }
    }
    
    private func handleInviteState(_ state: AppState<NewCommonModel>, _ participants: [String]) {
        switch state {
            
        case .loading:
            self.showLoadingIndicator()
        case .success:
            self.hideLoadingIndicator()
            callingVC?.callingVM.resetInviteState()
            self.dismiss(animated: true) {
                self.callBack?(participants.map({Int($0) ?? 0}))
            }
        case .failure(let error):
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
            callingVC?.callingVM.resetInviteState()
        default: break
            
        }
    }
    
    private func setNoData() {
        if viewModel.friendListBody.isEmpty {
            self.tblVw.setNoDataMessage(NSLocalizedString("No list found",comment: ""), txtColor: .white)
        } else {
            self.tblVw.backgroundView = nil
        }
    }
    
}

extension CallAddParticipantsVC: SkeletonTableViewDataSource {
    
    func collectionSkeletonView(_ skeletonView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 6
    }
    
    func collectionSkeletonView(_ skeletonView: UITableView, cellIdentifierForRowAt indexPath: IndexPath) -> ReusableCellIdentifier {
        return String(describing: CallAddParticipantsTVC.self)
    }
    
}

extension CallAddParticipantsVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.friendListBody.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: String(describing: CallAddParticipantsTVC.self),
            for: indexPath
        ) as? CallAddParticipantsTVC else { return UITableViewCell() }
        
        cell.userImgVw.imageLoad3(imageUrl: viewModel.friendListBody[indexPath.row].userImage ?? "")
        cell.userNameLbl.text = viewModel.friendListBody[indexPath.row].userName ?? ""
        
        let user = viewModel.friendListBody[indexPath.row]
        let userId = user.userId ?? 0
        
        let isExisting = existingParticipantIds.contains(userId)
        let isSelected = selectedIds.contains(userId)
        
        cell.radioIcon.image = isSelected ? UIImage(named: "ic_circlefill") : UIImage(named: "circle_ic")

        cell.contentView.alpha = isExisting ? 0.4 : 1.0
        cell.isUserInteractionEnabled = !isExisting
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        let user = viewModel.friendListBody[indexPath.row]
        let userId = user.userId ?? 0
        
        // Already in call → do nothing
        if existingParticipantIds.contains(userId) { return }
        
        let total = existingParticipantIds.count + selectedIds.count
        
        if selectedIds.contains(userId) {
            selectedIds.remove(userId)
        } else {
            
            guard total < maxParticipants else {
              //  CommonUtilities.shared.showAlert(message: "Maximum \(maxParticipants) participants allowed.")
                return
            }
            
            selectedIds.insert(userId)
        }
        
        UIView.performWithoutAnimation {
            tableView.reloadRows(at: [indexPath], with: .none)
        }
        //collVw.reloadData()
        collBgVw.isHidden = true //selectedIds.isEmpty
        updateCountLabel()
    }
    
}

//extension CallAddParticipantsVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
//    
//    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
//        return self.selectedIds.count
//    }
//  
//    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
//        
//        guard let cell = collectionView.dequeueReusableCell(
//            withReuseIdentifier: String(describing: CallAddParticipantsCVC.self),
//            for: indexPath
//        ) as? CallAddParticipantsCVC else {
//            return UICollectionViewCell()
//        }
//        
//        let selectedArray = Array(selectedIds)
//        let userId = selectedArray[indexPath.row]
//        
//        if let user = viewModel.friendListBody.first(where: { $0.userId == userId }) {
//            cell.userImgVw.imageLoad3(imageUrl: user.userImage ?? "")
//            cell.userNameLbl.text = user.userName ?? "-"
//        }
//        
//        cell.cancelBtn.tag = indexPath.row
//        cell.cancelBtn.addTarget(self, action: #selector(removeUser(_:)), for: .touchUpInside)
//        return cell
//    }
//    
//    @objc private func removeUser(_ sender: UIButton) {
//        
//        let selectedArray = Array(selectedIds)
//        let userId = selectedArray[sender.tag]
//        
//        selectedIds.remove(userId)
//        
//        if let row = viewModel.friendListBody.firstIndex(where: { $0.userId == userId }) {
//            let indexPath = IndexPath(row: row, section: 0)
//            tblVw.reloadRows(at: [indexPath], with: .none)
//        }
//        
//       // collVw.reloadData()
//        collBgVw.isHidden = selectedIds.isEmpty
//        updateCountLabel()
//    }
//    
//    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
//        return CGSize(width: 68, height: 68)
//    }
//    
//    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
//        return 10
//    }
//}
