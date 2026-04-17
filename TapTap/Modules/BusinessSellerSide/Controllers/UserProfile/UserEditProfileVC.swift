//
//  UserEditProfileVC.swift
//  TapTap
//
//  Created by cql136 on 27/07/22.
//

import UIKit
import SkeletonView

class UserEditProfileVC: UIViewController,UITextFieldDelegate {
    
    //MARK: - OUTLETS
    
    @IBOutlet weak var userNameTF: UITextField!
    @IBOutlet weak var userEmailTF: UITextField!
    @IBOutlet weak var userPhoneNumberTF: UITextField!
    @IBOutlet weak var tfBio: UITextField!
    @IBOutlet weak var userNameVw: UIView!
    @IBOutlet weak var userEmailVw: UIView!
    @IBOutlet weak var userPhoneNumberVw: UIView!
    @IBOutlet weak var bioVw: UIView!
    @IBOutlet weak var userProfileImage: UIImageView!
    @IBOutlet weak var userNameAlertLabel: UILabel!
     
    //MARK: - VARIABLES
    private var editProfileViewmodel = AuthViewModel()
    private var getProfileData = ProfileModelBody()
    private var isUserNameAvailable = true
    private var updatePhoto = false
    private var currentUserName = ""
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        showSkelton()
        getProfileDetails()
        userPhoneNumberTF.delegate = self
        userNameTF.isUserInteractionEnabled = false
        //userNameTF.delegate = self
    }
    
    
    //MARK: - ACTION
    @IBAction func btnImagePicker(_ sender: Any) {
        ImagePicker().pickImage(self) { [weak self] (image) in
            self?.updatePhoto = true
            self?.userProfileImage.image = image
        }
    }
    
    @IBAction func btnPop(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSaveAction(_ sender: UIButton) {
        self.editprofileApiCall()
    }
    
    //MARK: - FUNCTION
    
    func textLimit(existingText: String?,
                   newText: String,
                   limit: Int) -> Bool {
        let text = existingText ?? ""
        let isAtLimit = text.count + newText.count <= limit
        return isAtLimit
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool { 
        switch textField {
        case userNameTF :
            if let text = textField.text,
               let textRange = Range(range, in: text) {
                let updatedText = text.replacingCharacters(in: textRange,with: string)
                let trimmedString = updatedText.trimmingCharacters(in: .whitespaces)
                if !trimmedString.isEmpty {
                    
                    if trimmedString.lowercased() == Store.userDetails?.name?.lowercased() {
                        self.userNameAlertLabel.isHidden = true
                        self.isUserNameAvailable = true
                    } else {
                        self.editProfileViewmodel.checkUserName(username: trimmedString) { [weak self ] isAvailable in
                            guard let self = self else { return }
                            if isAvailable == false {
                                self.userNameAlertLabel.isHidden = false
                                self.isUserNameAvailable = false
                            } else {
                                self.userNameAlertLabel.isHidden = true
                                self.isUserNameAvailable = true
                            }
                        }
                    }
                } else {
                    
                    self.userNameAlertLabel.isHidden = true
                    self.isUserNameAvailable = true
                }
            }
            
            return range.location < 25
            
        case userPhoneNumberTF :
            return self.textLimit(existingText: textField.text,
                                  newText: string,
                                  limit: 12)
        default:
            return true
        }
    }
    
}

//MARK: - EDIT PROFILE API
extension UserEditProfileVC {
    private func editprofileApiCall() {
        if self.isUserNameAvailable == false {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.notAvailbleName.rawValue, comment: "") )
            return
        }
        self.editProfileViewmodel.editProfileApi(name: userNameTF.text ?? "", updatePhoto: self.updatePhoto, image: self.userProfileImage.image ?? UIImage(), bio: tfBio.text ?? "", email: self.userEmailTF.text ?? "", phone: self.userPhoneNumberTF.text ?? "") { [weak self] resp in
            guard let self = self else { return }
            Store.userDetails?.name = self.userNameTF.text
            Store.userDetails?.username = self.userNameTF.text
            Store.userDetails?.image = (userImageURL + (resp?.image ?? ""))
            handleProfileUpdateSuccess()
            
            
//            if let uniqueId = resp?.uniqueId, !uniqueId.isEmpty,
//               self.currentUserName != resp?.username {
//                
//                let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
//                guard let vc = storyBoard.instantiateViewController(
//                    identifier: String(describing: AnonymouslyQRPopupVC.self)
//                ) as? AnonymouslyQRPopupVC else { return }
//                
//                vc.callBack = { [weak self] in
//                    self?.handleProfileUpdateSuccess()
//                }
//                
//                vc.modalPresentationStyle = .overFullScreen
//                vc.modalTransitionStyle = .crossDissolve
//                self.present(vc, animated: true)
//                
//            } else {
               // handleProfileUpdateSuccess()
            //}
        }
    }
    
    
    private func handleProfileUpdateSuccess() {
        CommonUtilities.shared.showAlert(
            message: NSLocalizedString("Profile updated successfully", comment: ""),
            isSuccess: .success
        )
        self.navigationController?.popViewController(animated: true)
    }
    
    private func getProfileDetails(){
        
        editProfileViewmodel.getProfile { [weak self] data in
            guard let self = self else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                self.hideSkelton()
                self.getProfileData = data ?? ProfileModelBody()
                self.userProfileImage.imageLoad3(imageUrl: self.getProfileData.image ?? "")
                self.userNameTF.text = self.getProfileData.username ?? ""
                self.currentUserName = self.getProfileData.username ?? ""
                self.userEmailTF.text = self.getProfileData.email ?? ""
                self.userPhoneNumberTF.text = self.getProfileData.phone ?? ""
                self.tfBio.text = self.getProfileData.bio ?? ""
                
                if data?.signuptype == 1 {
                    self.userPhoneNumberTF.isUserInteractionEnabled = false
                    self.userEmailTF.isUserInteractionEnabled = true
                } else if data?.signuptype == 2 {
                    self.userPhoneNumberTF.isUserInteractionEnabled = true
                    self.userEmailTF.isUserInteractionEnabled = false
                } else {
                    self.userPhoneNumberTF.isUserInteractionEnabled = false
                    self.userEmailTF.isUserInteractionEnabled = false
                }
                
            }
        }
    }
    
    //Animation
    private func showSkelton() {
       
        self.userNameVw.showAnimatedGradientSkeleton()
        self.bioVw.showAnimatedGradientSkeleton()
        self.userEmailVw.showAnimatedGradientSkeleton()
        self.userPhoneNumberVw.showAnimatedGradientSkeleton()
        self.userProfileImage.showAnimatedGradientSkeleton()
    }
    
    private func hideSkelton() {
       
        self.userNameVw.hideSkeleton()
        self.bioVw.hideSkeleton()
        self.userEmailVw.hideSkeleton()
        self.userPhoneNumberVw.hideSkeleton()
        self.userProfileImage.hideSkeleton()
    }
    
}
