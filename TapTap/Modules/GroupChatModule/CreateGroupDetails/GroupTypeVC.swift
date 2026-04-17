//
//  GroupTypeVC.swift
//  Taptap2
//
//  Created by GauravDhiman on 18/07/25.
//

import UIKit

class GroupTypeVC: UIViewController {

    //MARK: - Outlets
    @IBOutlet weak var groupLinkLabel: UILabel!
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var tblVwHeight: NSLayoutConstraint!
    @IBOutlet weak var contentSwitch: UISwitch!
    
    private var typeArr = [NSLocalizedString("Private", comment: ""),NSLocalizedString("Public", comment: "")]
    //,NSLocalizedString("Limited (100 users)", comment: "")
    var selectedIndex = 0
    var groupSaveContent = 1
    var groupMemberCount = 0
    var callBack: ((Int,Int,String)->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        contentSwitch.isOn = groupSaveContent == 1 ? true : false
        tblVw.register(UINib(nibName: String(describing: MsgTimerTVC.self), bundle: nil), forCellReuseIdentifier: String(describing: MsgTimerTVC.self))
    }
    
//MARK: - Actions
    
    @IBAction func didTapDismiss(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    @IBAction func didTapSwitch(_ sender: UISwitch) {
        groupSaveContent = sender.isOn ? 1 : 0
        print("groupSaveContent----",groupSaveContent)
    }

    
    @IBAction func didTapSelect(_ sender: Any) {
        self.dismiss(animated: true) {
            self.callBack?(self.selectedIndex,self.groupSaveContent,self.typeArr[self.selectedIndex])
        }
    }
    
}

extension GroupTypeVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        typeArr.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: String(describing: MsgTimerTVC.self), for: indexPath) as? MsgTimerTVC else { return  UITableViewCell() }
        cell.titleLbl.text =  typeArr[indexPath.row]
        cell.selectImg.image = selectedIndex == indexPath.row ? UIImage(named: "yellowCircle") : UIImage(named: "unSelctedCircle")
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        if indexPath.row == 2 && groupMemberCount >= 100 {
//            CommonUtilities.shared.showAlert(message: NSLocalizedString("Currently group has more than 100 members", comment: ""))
//            return
//        }
        
        self.selectedIndex = indexPath.row
        self.tblVw.reloadData()
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        DispatchQueue.main.async {
            self.tblVwHeight.constant = self.tblVw.contentSize.height
        }
    }
    
}
