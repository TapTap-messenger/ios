//
//  BlockUserListVC.swift
//  TapTap
//
//  Created by cqlm2 on 19/07/24.
//

import UIKit

class BlockUserListVC: UIViewController {
    
    @IBOutlet weak var tblVw: UITableView!
    
    var viewModel = AuthViewModel()
    override func viewDidLoad() {
        super.viewDidLoad()
    
        viewModel.blockUserListing { [weak self] in
            
            if self?.viewModel.blockListBody?.count ?? 0 == 0 {
                self?.tblVw.setNoDataMessage("No blocked user found", txtColor: .white)
            } else {
                self?.tblVw.backgroundView = nil
            }
            self?.tblVw.reloadData()
        }
    }
    
    @IBAction func btnSideMenu(_ sender: UIButton){
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc func unblockAction(_ sender: UIButton) {
        if let user2Data = viewModel.blockListBody?[sender.tag], let user2Id = user2Data.user2ID {
            CommonUtilities.shared.showAlertCustomeBtn(message: "\(NSLocalizedString("Are your sure you want to unblock", comment: "")) \(user2Data.blockToName ?? "")") { yesTapped in
                SocketIOManager.sharedInstance.blockUnblockUser(type: 0, user2Id: user2Id)
                self.viewModel.blockListBody?.remove(at: sender.tag)
                self.tblVw.reloadData()
            } CancelMove: { noTapped in
                print(noTapped)
            }
        }
    }
}

extension BlockUserListVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.blockListBody?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tblVw.dequeueReusableCell(withIdentifier: "BlockUserListTVC", for: indexPath) as? BlockUserListTVC else { return UITableViewCell()
        }
        cell.blockList = viewModel.blockListBody?[indexPath.row]
        cell.btnUnblock.tag = indexPath.row
        cell.btnUnblock.addTarget(self, action: #selector(unblockAction(_:)), for: .touchUpInside)
        return cell
    }
    
    
}

class BlockUserListTVC: UITableViewCell {
    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var userNameLbl: UILabel!
    @IBOutlet weak var btnUnblock: UIButton!

    var blockList : BlockedListBody? {
        didSet {
            userNameLbl.text = blockList?.blockToName ?? ""
            userImgVw.LoadImage(baseUrl: userImageURL, imageUrl: blockList?.userImage ?? "")
        }
    }
    
}
