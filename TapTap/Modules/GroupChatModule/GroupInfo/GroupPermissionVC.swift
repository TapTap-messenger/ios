//
//  GroupPermissionVC.swift
//  TapTap
//
//  Created by cqlm2 on 30/07/25.
//

import UIKit
import SnapKit

protocol UpdateGroupPermissionProtocol {
    func updatePermission(sendMsg: Int,sendMedia: Int,addMember: Int,pinMsg: Int)
    func updateMsgInterval(interval: Int)
}

class GroupPermissionVC: UIViewController {
    
    @IBOutlet weak var collVw: UICollectionView!
    @IBOutlet weak var sendMsgSwitch: UISwitch!
    @IBOutlet weak var sendMediaSwitch: UISwitch!
    @IBOutlet weak var addMemberSwitch: UISwitch!
    @IBOutlet weak var pinMsgSwitch: UISwitch!
    
    var duationArray = ["Not","10s","30s","1m","5m","15m","1h"]
    var selectedIndex = 0
    var groupDetailBody: GroupInfoBody?
    var delegate: UpdateGroupPermissionProtocol?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.collVw.reloadData()
        self.setupInfo()
    }
    
    private func setupInfo() {
        if let info = groupDetailBody {
            sendMsgSwitch.isOn = info.sendMessage == 1 ? true : false
            sendMediaSwitch.isOn = info.sendMedia == 1 ? true : false
            addMemberSwitch.isOn = info.addMember == 1 ? true : false
            pinMsgSwitch.isOn = info.pinMessages == 1 ? true : false
            selectedIndex = info.messageInterval ?? 0
            self.collVw.reloadData()
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    private func hitDelegate() {
        self.delegate?.updatePermission(sendMsg: groupDetailBody?.sendMessage ?? 0, sendMedia: groupDetailBody?.sendMedia ?? 0, addMember: groupDetailBody?.addMember ?? 0, pinMsg: groupDetailBody?.pinMessages ?? 0)
    }
    
    @IBAction func tapSendMsgSwitch(_ sender: UISwitch) {
        print("sendMsgSwitch is",sender.isOn)
        groupDetailBody?.sendMessage = sender.isOn ? 1 : 0
        self.hitDelegate()
    }
    
    @IBAction func tapSendMediaSwitch(_ sender: UISwitch) {
        print("SendMediaSwitch is",sender.isOn)
        groupDetailBody?.sendMedia = sender.isOn ? 1 : 0
        self.hitDelegate()
    }
    
    @IBAction func tapAddMemberSwitch(_ sender: UISwitch) {
        print("AddMemberSwitch is",sender.isOn)
        groupDetailBody?.addMember = sender.isOn ? 1 : 0
        self.hitDelegate()
    }
    
    @IBAction func tapPinMsgSwitch(_ sender: UISwitch) {
        print("PinMsgSwitch is",sender.isOn)
        groupDetailBody?.pinMessages = sender.isOn ? 1 : 0
        self.hitDelegate()
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }

}

extension GroupPermissionVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        duationArray.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "GroupPermissionCVC", for: indexPath) as? GroupPermissionCVC else { return UICollectionViewCell() }
        cell.configure(duration: duationArray[indexPath.row], isSelected: selectedIndex == indexPath.row)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedIndex = indexPath.row
        self.delegate?.updateMsgInterval(interval: selectedIndex)
        collectionView.reloadData()
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.frame.size.width / CGFloat(duationArray.count))
        return CGSize(width: width, height: collectionView.frame.size.height)
    }
    
    
}

class GroupPermissionCVC: UICollectionViewCell {
    
    @IBOutlet weak var circleVw: UIView!
    @IBOutlet weak var timeLbl: UILabel!
    
    func configure(duration: String, isSelected: Bool) {
        timeLbl.text = duration
        timeLbl.font = UIFont(name: "SpaceGrotesk-Regular", size: CGFloat(isSelected ? 14 : 11))
        circleVw.backgroundColor = isSelected ? AppColors.yellowNew.value : .darkGray

        let size = isSelected ? CGSize(width: 18, height: 18) : CGSize(width: 12, height: 12)
        circleVw.snp.remakeConstraints { make in
            make.size.equalTo(size)
        }

        self.setNeedsLayout()
        self.layoutIfNeeded()

        circleVw.layer.cornerRadius = size.height / 2
        circleVw.clipsToBounds = true
    }


}

