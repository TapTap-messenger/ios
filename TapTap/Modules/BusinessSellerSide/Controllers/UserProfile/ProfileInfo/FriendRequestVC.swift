//
//  FriendRequestVC.swift
//  TapTap
//
//  Created by cqlm2 on 21/06/24.
//

import UIKit
import MBProgressHUD

class FriendRequestVC: UIViewController {
    
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var backBtn: UIButton!
    @IBOutlet weak var titlelbl: UILabel!
    var viewModel = AuthViewModel()
    var msgReqBody: [GetMessageModelElement]?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        titlelbl.text = accessibilityHint == "MsgReq" ? NSLocalizedString("Message Requests", comment: "") : NSLocalizedString("Connection Requests", comment: "")
        let img = self.accessibilityHint == "MsgReq" ? UIImage(named: "backIcon") : self.accessibilityHint == "tabFriendReq" ? UIImage(named: "backIcon") : UIImage(named: "Group 364")
        
        backBtn.setImage(img, for: .normal)
        tblVw.dataSource = self
        tblVw.delegate = self
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if accessibilityHint == "MsgReq" {
            getMsgReqList()
        } else {
            getReqList()
        }
    }
    
    private func getMsgReqList() {
        DispatchQueue.main.async {
            MBProgressHUD.showAdded(to: self.view, animated: true)
        }
        if SocketIOManager.sharedInstance.isConnected() {
            SocketIOManager.sharedInstance.getMsgRequestEmitter()
            SocketIOManager.sharedInstance.getMsgRequestListener { resp in
                DispatchQueue.main.async {
                    MBProgressHUD.hide(for: self.view, animated: true)
                }
                self.msgReqBody = resp
                self.setNoDataMsg(count: self.msgReqBody?.count ?? 0)
                self.tblVw.reloadData()
            }
        } else {
            SocketIOManager.sharedInstance.connectMySocket()
        }
        
        SocketIOManager.sharedInstance.connect_user_listen {
            self.getMsgReqList()
        }
        
    }
    
    private func getReqList() {
        viewModel.getFriendReqListAPI { [weak self] in
            guard let self = self else { return }
            self.setNoDataMsg(count: self.viewModel.friendReqBody?.count ?? 0)
            self.tblVw.reloadData()
        }
    }
    
    private func setNoDataMsg(count: Int){
        if count == 0 {
            self.tblVw.setNoDataMessage(NSLocalizedString("No request found",comment: ""), txtColor: .white)
        }else {
            self.tblVw.backgroundView = nil
        }
    }
    
    @IBAction func backBtnAction(_ sender: UIButton){
        if accessibilityHint == "MsgReq" || accessibilityHint == "tabFriendReq" {
            self.navigationController?.popViewController(animated: true)
        }else {
            showSellerMenu()
        }
        
    }
    
    @objc func btnAcceptReq(_ sender: UIButton) {
        if accessibilityHint == "MsgReq" {
            if let user2ID = msgReqBody?[sender.tag].userid {
                SocketIOManager.sharedInstance.acceptRejectMsgReqEmitter(user2Id: user2ID, status: 1)
                let stry = UIStoryboard(name: "Main", bundle: nil)
                guard let vc = stry.instantiateViewController(withIdentifier: "WebRTCChatVC") as? WebRTCChatVC else { return }
                vc.otherUserID = String(user2ID)
                vc.isTranslationOn = false
                vc.userName = msgReqBody?[sender.tag].senderName ?? ""
                vc.userImage = (msgReqBody?[sender.tag].SenderImage ?? "")
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
            }
            
        } else {
            if let userID = viewModel.friendReqBody?[sender.tag].userID {
                viewModel.acceptRejectFriendReqAPI(userID: userID, status: 2) {
//                    self.viewModel.friendReqBody?.remove(at: sender.tag)
//                    self.tblVw.reloadData()
//                    self.setNoDataMsg(count: self.viewModel.friendReqBody?.count ?? 0)
                    
                    
                    let stry = UIStoryboard(name: "Main", bundle: nil)
                    guard let vc = stry.instantiateViewController(withIdentifier: "WebRTCChatVC") as? WebRTCChatVC else { return }
                    vc.otherUserID = (userID)
                    vc.isTranslationOn = false
                    vc.userName = self.viewModel.friendReqBody?[sender.tag].senderName ?? ""
                    vc.userImage = (self.viewModel.friendReqBody?[sender.tag].senderImage ?? "")
                    vc.hidesBottomBarWhenPushed = true
                    self.navigationController?.pushViewController(vc, animated: true)
                }
            }
        }
        
    }
    @objc func btnRejectReq(_ sender: UIButton) {
        if accessibilityHint == "MsgReq" {
            if let user2ID = msgReqBody?[sender.tag].userid {
                SocketIOManager.sharedInstance.acceptRejectMsgReqEmitter(user2Id: user2ID, status: 2)
                self.msgReqBody?.remove(at: sender.tag)
                self.setNoDataMsg(count: self.msgReqBody?.count ?? 0)
                self.tblVw.reloadData()
            }
        }else {
            if let userID = viewModel.friendReqBody?[sender.tag].userID {
                viewModel.acceptRejectFriendReqAPI(userID: userID, status: 3) {
                    self.viewModel.friendReqBody?.remove(at: sender.tag)
                    self.tblVw.reloadData()
                    self.setNoDataMsg(count: self.viewModel.friendReqBody?.count ?? 0)
                }
            }
        }
    }
}
extension FriendRequestVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if accessibilityHint == "MsgReq" {
            return msgReqBody?.count ?? 0
        }else {
            return viewModel.friendReqBody?.count ?? 0
        }
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "FriendRequestTVC", for: indexPath) as? FriendRequestTVC
            else { return UITableViewCell() }
        if accessibilityHint == "MsgReq" {
            cell.msgReqListing = msgReqBody?[indexPath.row]
        }else {
            cell.requestListing = viewModel.friendReqBody?[indexPath.row]
        }
        
        cell.btnAccept.tag = indexPath.row
        cell.btnReject.tag = indexPath.row
        cell.btnAccept.addTarget(self, action: #selector(btnAcceptReq(_:)), for: .touchUpInside)
        cell.btnReject.addTarget(self, action: #selector(btnRejectReq(_:)), for: .touchUpInside)
        cell.userImgVw.isUserInteractionEnabled = true
        let gesture = UITapGestureRecognizer(target: self, action: #selector(profileTap))
        cell.userImgVw.addGestureRecognizer(gesture)
        return cell
    }
    
    @objc func profileTap(_ gesture: UITapGestureRecognizer) {
        self.view.endEditing(true)
        
        let location = gesture.location(in: tblVw)
        
        guard let indexPath = tblVw.indexPathForRow(at: location) else { return }
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        
        if accessibilityHint == "MsgReq" {
           
            
            guard let userId = msgReqBody?[indexPath.row].userid, userId != Store.userDetails?.id else { return }
            
            guard let vc = storyboard.instantiateViewController(identifier: "ProfileInfoVC") as? ProfileInfoVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.profileID = userId
            navigationController?.pushViewController(vc, animated: true)
        } else {
           
            guard let userId = viewModel.friendReqBody?[indexPath.row].userID, let intId = Int(userId), intId != Store.userDetails?.id else { return }
            
            guard let vc = storyboard.instantiateViewController(identifier: "ProfileInfoVC") as? ProfileInfoVC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.profileID = intId
            navigationController?.pushViewController(vc, animated: true)
        }
        
    }
    
}


class FriendRequestTVC: UITableViewCell {
    
    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var userNameLbl: UILabel!
    @IBOutlet weak var btnAccept: UIButton!
    @IBOutlet weak var btnReject: UIButton!
    
    var requestListing: FriendReqBody? {
        didSet {
            userImgVw.LoadImage(baseUrl: "", imageUrl: requestListing?.senderImage ?? "")
            userNameLbl.text = requestListing?.senderName ?? ""
        }
    }
    
    
    var msgReqListing : GetMessageModelElement? {
        didSet {
            userNameLbl.numberOfLines = 2
            userImgVw.LoadImage(baseUrl: userImageURL, imageUrl: msgReqListing?.SenderImage ?? "")
            userNameLbl.text = "\(msgReqListing?.senderName ?? "") \n\(msgReqListing?.message ?? "")"
        }
    }
    
}
