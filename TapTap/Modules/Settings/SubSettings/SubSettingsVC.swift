//
//  SubSettingsVC.swift
//  TapTap
//
//  Created by cqlm2 on 05/02/26.
//

import UIKit
import Foundation
import Combine

class SubSettingsVC: UIViewController {
    
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var titleLbl: UILabel!
    
    var settingObj: SettingModel?
    private var subSettingsModel: [SubSettingsModel] = []
    private var viewModel = AuthViewModel()
    private var settingVM = SettingsViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        guard let settingObj = settingObj else { return }
        self.titleLbl.text = settingObj.title
        self.loadSubSetting(settingType: settingObj.type)
        self.bindViewModel()
    }
    
    @IBAction func btnBackAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc func btnSwitchAction(_ sender: UISwitch) {
        let status = sender.isOn ? 1 : 0
        self.settingVM.notificationStatus(status: status)
    }
    
}


extension SubSettingsVC {
    
    
    private func bindViewModel() {
        self.settingVM.$notiState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state, status in
                guard let self = self else { return }
                self.handleNotiState(state, status)
            }.store(in: &cancellables)
    }
    
    private func handleNotiState(_ state: AppState<NewCommonModel>, _ status: Int) {
        switch state {
            
        case .loading:
            self.showLoadingIndicator()
        case .success:
            self.hideLoadingIndicator()
            Store.appSettings?.notificationStatus = status
            CommonUtilities.shared.showToast(message: NSLocalizedString("Notification status changed successfully", comment: ""), color: AppColors.yellowNew.value, textColor: .black)
        case .failure(let error):
            self.hideLoadingIndicator()
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default: break
        }
    }
    
    
    private func loadSubSetting(settingType: SettingType) {
        
        switch settingType {
            
        case .general:
            self.subSettingsModel = [SubSettingsModel(title: NSLocalizedString("Notification", comment: ""), imageName: "notification", showSwitch: true, action: .notification), SubSettingsModel(title: NSLocalizedString("Language & Region", comment: ""), imageName: "Language&Region", showSwitch: false, action: .language)]
            
        case .privacySecurity:
            self.subSettingsModel = [SubSettingsModel(title: NSLocalizedString("Bubble Privacy", comment: ""), imageName: "BubblePrivacy", action: .bubblePrivacy), SubSettingsModel(title: NSLocalizedString("Blocked Users", comment: ""), imageName: "BlockedUsers", action: .blockedUsers), SubSettingsModel(title: NSLocalizedString("Sessions/Devices", comment: ""), imageName: "SessionsDevices", action: .sessions), SubSettingsModel(title: NSLocalizedString("About Us", comment: ""), imageName: "AboutIcon", action: .aboutUs), SubSettingsModel(title: NSLocalizedString("Privacy Policy", comment: ""), imageName: "privacySecurity", action: .privacyPolicy), SubSettingsModel(title: NSLocalizedString("Terms & Conditions", comment: ""), imageName: "termCondition", action: .terms)]
            
        case .account:
            self.subSettingsModel = [SubSettingsModel(title: NSLocalizedString("Edit Profile", comment: ""), imageName: "editProfile", action: .editProfile),SubSettingsModel(title: NSLocalizedString("All Friends", comment: ""), imageName: "myFriends", action: .allFriends), SubSettingsModel(title: NSLocalizedString("Sign Out", comment: ""), imageName: "logOutSetting", action: .signOut), SubSettingsModel(title: NSLocalizedString("Delete Account", comment: ""), imageName: "accountDelete", action: .deleteAccount)]
            
        case .advanced:
            self.subSettingsModel = [SubSettingsModel(title: NSLocalizedString("Encryption Keys management", comment: ""), imageName: "encryptionKey", action: .encryptionKey), SubSettingsModel(title: NSLocalizedString("2FA management", comment: ""), imageName: "2FA", action: .TFA), SubSettingsModel(title: NSLocalizedString("Wipe All Data", comment: ""), imageName: "wipeData", action: .wipeData)]
        }
        
        self.tblVw.reloadData()
    }
}

extension SubSettingsVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return subSettingsModel.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tblVw.dequeueReusableCell(withIdentifier: String(describing: SubSettingsTVC.self), for: indexPath) as? SubSettingsTVC else {
            return UITableViewCell()
        }
        cell.switchBtn.addTarget(self, action: #selector(btnSwitchAction(_:)), for: .valueChanged)
        cell.switchBtn.isOn = Store.appSettings?.notificationStatus == 1
        cell.switchBtn.isHidden = !subSettingsModel[indexPath.row].showSwitch
        cell.leftArrow.isHidden = subSettingsModel[indexPath.row].showSwitch
        cell.iconVw.image = UIImage(named: subSettingsModel[indexPath.row].imageName)
        cell.titleLbl.text = subSettingsModel[indexPath.row].title
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let item = subSettingsModel[indexPath.row]
        switch item.action {
            
        case .language:
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            let vc = storyBoard.instantiateViewController(withIdentifier: "SelectLanguageVC") as! SelectLanguageVC
            vc.isFrom = .settings
            self.navigationController?.pushViewController(vc, animated: true)
            
        case .bubblePrivacy:
            let storyBoard = UIStoryboard(name: "Settings", bundle: nil)
            let vc = storyBoard.instantiateViewController(withIdentifier: "BubblePrivacyVC") as! BubblePrivacyVC
            vc.titleName = item.title
            self.navigationController?.pushViewController(vc, animated: true)
            
        case .blockedUsers:
            let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
            let vc = stry.instantiateViewController(withIdentifier: "BlockUserListVC") as! BlockUserListVC
            self.navigationController?.pushViewController(vc, animated: true)
            
        case .sessions:
            let storyBoard = UIStoryboard(name: "Settings", bundle: nil)
            let vc = storyBoard.instantiateViewController(withIdentifier: "SessionDevicesVC") as! SessionDevicesVC
            vc.titleName = item.title
            self.navigationController?.pushViewController(vc, animated: true)
            
        case .aboutUs:
            let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            let vc = storyBoard.instantiateViewController(withIdentifier: "TermsAndPoliciesVC") as! TermsAndPoliciesVC
            vc.varCount = 1
            self.navigationController?.pushViewController(vc, animated: true)
            
        case .privacyPolicy:
            let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            let vc = storyBoard.instantiateViewController(withIdentifier: "TermsAndPoliciesVC") as! TermsAndPoliciesVC
            vc.varCount = 2
            self.navigationController?.pushViewController(vc, animated: true)
            
        case .terms:
            let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            let vc = storyBoard.instantiateViewController(withIdentifier: "TermsAndPoliciesVC") as! TermsAndPoliciesVC
            vc.varCount = 3
            self.navigationController?.pushViewController(vc, animated: true)
            
        case .editProfile:
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "UserEditProfileVC") as! UserEditProfileVC
            self.navigationController?.pushViewController(vc, animated: true)
            
        case .allFriends:
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            guard let userId = Store.userDetails?.id, let vc = storyboard.instantiateViewController(withIdentifier: "SelectContactVC") as? SelectContactVC else { return }
            vc.isnotFriendList = false
            vc.userID = userId
            self.navigationController?.pushViewController(vc, animated: true)
            
        case .signOut :
            self.showLogoutAlert(type: 1)
            
        case .deleteAccount:
            self.showLogoutAlert(type: 2)
            
        case .encryptionKey:
            let storyBoard = UIStoryboard(name: "Settings", bundle: nil)
            let vc = storyBoard.instantiateViewController(withIdentifier: "EncryptionKeyManagementVC") as! EncryptionKeyManagementVC
            vc.titleName = item.title
            self.navigationController?.pushViewController(vc, animated: true)
            
        case .TFA:
            let stry = UIStoryboard(name: "Payments", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "ActivateAuthenticatorVC") as? ActivateAuthenticatorVC else { return }
            self.navigationController?.pushViewController(vc, animated: true)
            
        case .wipeData:
            let storyBoard = UIStoryboard(name: "Settings", bundle: nil)
            let vc = storyBoard.instantiateViewController(withIdentifier: "WipeAllDataVC") as! WipeAllDataVC
            vc.titleName = item.title
            self.navigationController?.pushViewController(vc, animated: true)
            
        default : break
        }
    }
    
}


extension SubSettingsVC {
    
    private func showLogoutAlert(type: Int) { // 1 logout - 2 delete account
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "LogoutAlertPopupVC") as? LogoutAlertPopupVC else { return }
        vc.accessibilityHint = type == 1 ? "logout" : "delete account"
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        vc.callBack = { [weak self] in
            guard let self = self else { return }
            if type == 1 {
                self.logOutAPI()
            } else {
                self.deleteAccountAPI()
            }
            
        }
        self.present(vc, animated: true, completion: nil)
    }
    
    
    private func deleteAccountAPI() {
        self.viewModel.deleteAccountAPI { [weak self] in
            guard let _ = self else { return }
            Store.autoLogin = false
            Store.userDetails = nil
            Store.authKey = nil
            Store.cryptoAuthKey = nil
            Store.cryptoData = nil
            RTMServices.shared.logoutRTM()
            SocketIOManager.sharedInstance.socket.disconnect()
            UserDefaults.standard.set(false, forKey: "isWalletRegister")
            UserDefaults.standard.set(false, forKey: "isShowInstruction")
            UserDefaults.standard.set(false, forKey: "isShowHomeInstruction")
            UserDefaults.standard.set(false, forKey: "isShowUploadInstruction")
            UserDefaults.standard.set(false, forKey: "isShowJoinGroupInstruction")
            UserDefaults.standard.set(false, forKey: "didShowInstructionWithStory")
            UserDefaults.standard.set(false, forKey: "didShowInstructionWithGroup")
            UserDefaults.standard.set(false, forKey: "didShowInstructionWithoutGroup")
            let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
            let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "SelectLanguageVC") as! SelectLanguageVC
            let nav = UINavigationController.init(rootViewController: redViewController)
            nav.isNavigationBarHidden = true
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                window.rootViewController = nav
                window.makeKeyAndVisible()
            }
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Your account has been successfully deleted. If you change your mind, you're always welcome to create a new account in the future.", comment: ""))
        }
    }
    
    
    private func logOutAPI() {
        viewModel.logOutApi { [weak self] in
            guard let _ = self else { return }
            Store.autoLogin = false
            Store.userDetails = nil
            Store.cryptoData = nil
            Store.authKey = nil
            Store.cryptoAuthKey = nil
            RTMServices.shared.logoutRTM()
            SocketIOManager.sharedInstance.socket.disconnect()
            UserDefaults.standard.set(false, forKey: "isWalletRegister")
            UserDefaults.standard.set(false, forKey: "isShowInstruction")
            UserDefaults.standard.set(false, forKey: "isShowHomeInstruction")
            UserDefaults.standard.set(false, forKey: "isShowUploadInstruction")
            UserDefaults.standard.set(false, forKey: "isShowJoinGroupInstruction")
            UserDefaults.standard.set(false, forKey: "didShowInstructionWithStory")
            UserDefaults.standard.set(false, forKey: "didShowInstructionWithGroup")
            UserDefaults.standard.set(false, forKey: "didShowInstructionWithoutGroup")
            let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
            let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "SelectLanguageVC") as! SelectLanguageVC
            let nav = UINavigationController(rootViewController: redViewController)
            nav.isNavigationBarHidden = true
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                window.rootViewController = nav
                window.makeKeyAndVisible()
            }
        }
    }
    
    
}


struct SubSettingsModel {
    var title: String
    var imageName: String
    var showSwitch: Bool = false
    var action: SubSettingAction
}


enum SubSettingAction {
    case notification
    case language
    case bubblePrivacy
    case blockedUsers
    case sessions
    case aboutUs
    case privacyPolicy
    case terms
    case editProfile
    case allFriends
    case signOut
    case deleteAccount
    case encryptionKey
    case TFA
    case wipeData
}
