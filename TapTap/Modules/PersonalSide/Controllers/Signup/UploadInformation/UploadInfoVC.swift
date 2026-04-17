//
//  UploadInfoVC.swift
//  TapTap
//
//  Created by cql199 on 08/08/22.
//

import UIKit
import IQKeyboardManagerSwift

class UploadInfoVC: UIViewController , UITextFieldDelegate {
    
    //MARK: - OUTLETS
    @IBOutlet weak var imgProfile: UIImageView!
    @IBOutlet weak var tfName: UITextField!
    @IBOutlet weak var tfDes: IQTextView!
    @IBOutlet weak var userNameAlertLabel: UILabel!
    @IBOutlet weak var userNameTFVw: UIView!
    
    //MARK: - VARIABLES
    private var viewModel = AuthViewModel()
    private var getData = ProfileModelBody()
    private var isUserNameAvailable = true
    private var updatePhoto = false
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        getProfile()
        setDarkModelayout()
    }
    
    //MARK: - ACTION
    @IBAction func btnDone(_ sender: Any) {
        editApiCall()
    }
    @IBAction func btnImagePicker(_ sender: UIButton) {
        ImagePicker().pickImage(self) { [weak self] (image) in
            self?.updatePhoto = true
            self?.imgProfile.image = image
        }
    }
    
    //MARK: - FUNCTION
    private func setup(){
        tfName.delegate = self
//        tfName.text = getData.name ?? ""
//        tfDes.text = getData.bio ?? ""
//        imgProfile.imageLoad4(imageUrl: getData.image ?? "")
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
          switch textField {
          case  tfName:
              
              if let text = textField.text,
                 let textRange = Range(range, in: text) {
                  let updatedText = text.replacingCharacters(in: textRange,with: string)
                  let trimmedString = updatedText.trimmingCharacters(in: .whitespaces)
                  if !trimmedString.isEmpty {
                      self.viewModel.checkUserName(username: trimmedString) { isAvailable in
                          if isAvailable == false {
                              self.userNameAlertLabel.isHidden = false
                              self.userNameTFVw.layer.borderColor = AppColors.chatDeleteColor.value.cgColor
                              self.userNameTFVw.layer.borderWidth = 1
                              self.isUserNameAvailable = false
                          } else {
                              self.userNameTFVw.layer.borderColor = UIColor.clear.cgColor
                              self.userNameTFVw.layer.borderWidth = 0
                              self.userNameAlertLabel.isHidden = true
                              self.isUserNameAvailable = true
                          }
                      }
                  } else {
                      self.userNameTFVw.layer.borderColor = UIColor.clear.cgColor
                      self.userNameTFVw.layer.borderWidth = 0
                      self.userNameAlertLabel.isHidden = true
                      self.isUserNameAvailable = true
                  }
              }
              
              return range.location < 25
          default:
              return true
          }
      }
}

//MARK: - API EDIT
extension UploadInfoVC {
    private func editApiCall(){
        
        if self.isUserNameAvailable == false {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.notAvailbleName.rawValue, comment: "") )
            return
        }
        
        if imgProfile.image?.isEqualToImage(image: UIImage(named: "placeHolder")!) == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidImage.rawValue, comment: "") )
            return
        }
        
        viewModel.editProfileApi(name: tfName.text ?? "",updatePhoto: self.updatePhoto, image: imgProfile.image ?? UIImage(), bio: tfDes.text ?? "", email: Store.userDetails?.email ?? "", phone: Store.userDetails?.phone ?? "") { resp in
            Store.userDetails?.name = self.tfName.text ?? ""
            Store.userDetails?.username = self.tfName.text ?? ""
            Store.userDetails?.bio = self.tfDes.text ?? ""
            Store.userDetails?.image = resp?.image ?? ""
            explorePopup = selectType == "seller" ? true : false
            Store.autoLogin = true
            let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
            let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
            redViewController.selectedIndex = 1
            let nav = UINavigationController.init(rootViewController: redViewController)
            nav.isNavigationBarHidden = true
            let transition = CATransition()
            transition.duration = 0.5
            transition.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)
            transition.type = CATransitionType.push
            transition.subtype = CATransitionSubtype.fromTop
            UIApplication.shared.windows.first?.layer.add(transition, forKey: kCATransition)
            UIApplication.shared.windows.first?.rootViewController = nav
        }
    }
    private func getProfile(){
        viewModel.getProfile { [weak self] data in
            guard let self = self, let data = data else { return }
            self.getData = data
            self.tfName.text = self.getData.name
            self.tfDes.text = self.getData.bio
            self.imgProfile.imageLoad4(imageUrl: self.getData.image ?? "")
        }
    }
    
    func setDarkModelayout() {
        if traitCollection.userInterfaceStyle == .dark {
            tfDes.textColor = .white
        } else {
            tfDes.textColor = .black
        }
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            tfDes.textColor = .white
        } else {
            tfDes.textColor = .black
        }
    }
}
