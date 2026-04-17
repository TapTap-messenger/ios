//
//  SettingsVC.swift
//  TapTap
//
//  Created by cqlm2 on 05/02/26.
//

import Foundation
import UIKit

class SettingsVC: UIViewController {
    
    @IBOutlet weak var tblVw: UITableView!
    
    var groupStatus: Int?
    let settingModel: [SettingModel] = [SettingModel(title: NSLocalizedString("General", comment: ""), imageName: "general", type: .general), SettingModel(title: NSLocalizedString("Privacy & Security", comment: ""), imageName: "privacySecurity", type: .privacySecurity), SettingModel(title: NSLocalizedString("Account", comment: ""), imageName: "accountSetting", type: .account), SettingModel(title: NSLocalizedString("Advance", comment: ""), imageName: "advance", type: .advanced)]
    
    
    @IBAction func btnBackAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

extension SettingsVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return settingModel.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tblVw.dequeueReusableCell(withIdentifier: "SettingsTVC", for: indexPath) as? SettingsTVC else {
            return UITableViewCell()
        }
        cell.iconVw.image = UIImage(named: settingModel[indexPath.row].imageName)
        cell.titleLbl.text = settingModel[indexPath.row].title
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        let storyBaord = UIStoryboard(name: "Settings", bundle: nil)
        guard let vc = storyBaord.instantiateViewController(withIdentifier: "SubSettingsVC") as? SubSettingsVC else {
            return
        }
        vc.settingObj = settingModel[indexPath.row]
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
}

struct SettingModel {
    var title: String
    var imageName: String
    var type: SettingType = .general
}

enum SettingType {
    case general
    case privacySecurity
    case account
    case advanced
}
