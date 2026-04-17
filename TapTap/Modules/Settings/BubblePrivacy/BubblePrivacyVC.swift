//
//  BubblePrivacyVC.swift
//  TapTap
//
//  Created by cqlm2 on 06/02/26.
//

import UIKit
import Combine

class BubblePrivacyVC: UIViewController {
    
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var titleLbl: UILabel!
    
    private var viewModel = SettingsViewModel()
    private var cancellables = Set<AnyCancellable>()
    private var bubblePrivacyModel: [BubblePrivacyModel] = [BubblePrivacyModel(title: NSLocalizedString("Nobody", comment: ""), imageName: "nobody"), BubblePrivacyModel(title: NSLocalizedString("My Contacts", comment: ""), imageName: "myFriends")]
    var titleName = String()
    var selectedIndex: Int = 1 {
        didSet {
            if oldValue != selectedIndex {
                tblVw.reloadData()
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        titleLbl.text = titleName
        selectedIndex = Store.appSettings?.groupStatus ?? 1
        bindViewModel()
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSaveAction(_ sender: UIButton) {
        self.viewModel.allowAddToGroup(status: self.selectedIndex)
    }
    
}

extension BubblePrivacyVC {
    
    private func bindViewModel() {
        self.viewModel.$allowAddGroupState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state, status in
                guard let self = self else { return }
                self.handleAllowAddState(state, status)
            }.store(in: &cancellables)
    }
    
    private func handleAllowAddState(_ state: AppState<NewCommonModel>, _ status: Int) {
        switch state {
       
        case .loading:
            self.showLoadingIndicator()
        case .success:
            self.hideLoadingIndicator()
            Store.appSettings?.groupStatus = status
            self.navigationController?.popViewController(animated: true)
            CommonUtilities.shared.showToast(message: NSLocalizedString("Bubble privacy changed successfully", comment: ""), color: AppColors.yellowNew.value, textColor: .black)
        case .failure(let error):
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default: break
        }
    }
    
}


extension BubblePrivacyVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return bubblePrivacyModel.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tblVw.dequeueReusableCell(withIdentifier: "BubblePrivacyTVC", for: indexPath) as? BubblePrivacyTVC else { return UITableViewCell() }
        cell.iconVw.image = UIImage(named: bubblePrivacyModel[indexPath.row].imageName)
        cell.titleLbl.text = bubblePrivacyModel[indexPath.row].title
        cell.radioBtn.image = selectedIndex == indexPath.row ? UIImage(named: "ic_circlefill") : UIImage(named: "circle_ic")
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedIndex = indexPath.row
    }
    
}

struct BubblePrivacyModel {
    var title: String
    var imageName: String
}
