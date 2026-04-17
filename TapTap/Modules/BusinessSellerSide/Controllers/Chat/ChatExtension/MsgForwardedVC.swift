//
//  MsgForwardedVC.swift
//  TapTap
//
//  Created by cqlm2 on 19/12/23.
//

import UIKit
import MBProgressHUD

class MsgForwardedVC: UIViewController {
    
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var btnback: UIButton!
    private var listChatData = [MessageListModelElement]()
    var otherUserID : [String] = []
    var msgData : GetMessageModelElement?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setDarkModelayout()
        MBProgressHUD.showAdded(to: self.view, animated: true)
        if SocketIOManager.sharedInstance.isConnected(){
            self.setSocketData()
        } else  {
            SocketIOManager.sharedInstance.connectMySocket()
            DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                self.setSocketData()
            }
        }
        
    }
    
    @IBAction func backSend (_ sender : UIButton){
        if otherUserID.count == 0 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidUserCount.rawValue, comment: ""), isSuccess: .error)
        } else {
            SocketIOManager.sharedInstance.send_message_emitter(user2Id: otherUserID, messageType: msgData?.msgType ?? 0, message: msgData?.message ?? "", isForword: 0, quoteMsgId: 0,thumbnail: msgData?.thumbnail ?? "")
            self.navigationController?.popToRootViewController(animated: true)
        }
    }
    
    @IBAction func backBtn (_ sender : UIButton){
        self.navigationController?.popViewController(animated: true)
    }
}
extension MsgForwardedVC : UITableViewDelegate,UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listChatData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tblVw.dequeueReusableCell(withIdentifier: "MessageProfileTVC") as! MessageProfileTVC
        let data = listChatData[indexPath.row]
        
        cell.timeLbl.text = ""
        if let names = data.username {
            cell.profileNameLbl.text  = names
        }
        
        if let message = data.lastMessage {
            if data.msgType == 1 {
                cell.messageTextLbl.text = "📷 Photo"
            }  else if data.msgType == 2 {
                cell.messageTextLbl.text = "📄 PDF"
            } else if data.msgType == 3 {
                cell.messageTextLbl.text = "\u{266A} Audio"
            } else if data.msgType == 7 {
                cell.messageTextLbl.text = "\u{25B6} Video"
            } else if data.msgType == 8 || data.msgType == 11 {
                cell.messageTextLbl.text = "⏩ Media"
            } else {
                cell.messageTextLbl.text = message
            }
        } else {
            cell.messageTextLbl.text = ""
        }

        if let userImage = data.userimage {
            cell.profileImg.imageLoad2(imageUrl: (userImageURL)+(userImage))
        }
        
        let user2Id = (listChatData[indexPath.row].userID == Store.userDetails?.id ? listChatData[indexPath.row].user2ID : listChatData[indexPath.row].userID) ?? 0
        cell.ImgTick.isHidden = otherUserID.contains(user2Id.description) == true ? false : true
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let user2Id = (listChatData[indexPath.row].userID == Store.userDetails?.id ? listChatData[indexPath.row].user2ID : listChatData[indexPath.row].userID) ?? 0
        
        if otherUserID.contains(user2Id.description) {
            otherUserID = otherUserID.filter({$0 != user2Id.description})
        } else {
            otherUserID.append(user2Id.description)
            }
        print(otherUserID)
        self.tblVw.reloadData()
    }
}


extension MsgForwardedVC {
    func setSocketData() {
        SocketIOManager.sharedInstance.chatListEmitter()
        SocketIOManager.sharedInstance.chatListLisner { data in
            self.listChatData = data
            MBProgressHUD.hide(for: self.view, animated: true)
            if self.listChatData.count == 0 {
                self.tblVw.setNoDataMessage("No chat available yet", txtColor: .white)
                self.tblVw.isHidden = true
            } else {
                self.tblVw.backgroundView = nil
                self.tblVw.isHidden = false
            }
            self.tblVw.reloadData()
        }
    }
    func setDarkModelayout() {
        if traitCollection.userInterfaceStyle == .dark {
            btnback.tintColor = .white
        } else {
            btnback.tintColor = .black
        }
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection:UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            btnback.tintColor = .white
        } else {
            btnback.tintColor = .black
        }
    }
    
    
    
}
