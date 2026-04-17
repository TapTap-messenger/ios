//
//  UpdateCredentialsVC.swift
//  TapTap
//
//  Created by cql136 on 27/07/22.
//

import UIKit

class UpdateCredentialsVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var BtnNavigationBar: UIButton!
    @IBOutlet weak var tfOldEmail: CustomTextField!
    @IBOutlet weak var tfConfirmEmail: CustomTextField!
    @IBOutlet weak var tfUpdateEmailOldPassword: CustomTextField!
    @IBOutlet weak var tfUpdatePassEmail: CustomTextField!
    @IBOutlet weak var tfUpdateOldPassword: CustomTextField!
    @IBOutlet weak var tfUpdateNewPassword: CustomTextField!
    @IBOutlet weak var btnSideMenu: UIButton!
    
    //MARK: - VARIABLES
    private var viewModel = AuthViewModel()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        setDarkModelayout()
        
        
        
    }
    
    //MARK: - ACTION
    @IBAction func btnEmailUpdateAction(_ sender: UIButton) {
        changeEmailApiCall()
    }
    @IBAction func btnUpdatePasswordAction(_ sender: UIButton) {
        changePasswordApiCall()
    }
    @IBAction func btnSideMenu(_ sender: UIButton) {showSellerMenu()}
    
    //MARK: - FUNCTION
    func setup(){
        if selectType == "seller" {
            self.BtnNavigationBar.setTitle(NSLocalizedString("Seller", comment: ""), for: .normal)
        }else{
            self.BtnNavigationBar.setTitle(NSLocalizedString("Buyer", comment: ""), for: .normal)
        }
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)}}

//MARK: - API'S
extension UpdateCredentialsVC {
    
    private func changeEmailApiCall(){
        viewModel.updateEmailApi(old_email: tfOldEmail.text ?? "", email: tfConfirmEmail.text ?? "", password: tfUpdateEmailOldPassword.text ?? "") {
        }}
    private func changePasswordApiCall(){
        viewModel.updatePasswordApi(email: tfUpdatePassEmail.text ?? "", old_password: tfUpdateOldPassword.text ?? "", password: tfUpdateNewPassword.text ?? "") {
            
        }}
    
    //MARK: - DARK MODE
    func setDarkModelayout(){
        if traitCollection.userInterfaceStyle == .dark {
            btnSideMenu.tintColor = .white
        } else {
            btnSideMenu.tintColor = .black
        }
    }
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            btnSideMenu.tintColor = .white
        } else {
            btnSideMenu.tintColor = .black
        }}
}
