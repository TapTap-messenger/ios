//
//  RequestNewCategoryPopUpVC.swift
//  TapTap
//
//  Created by cql136 on 27/07/22.
//

import UIKit
import DropDown
class RequestNewCategoryPopUpVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var btnLogo: UIButton!
    @IBOutlet weak var parentCategoryTF: CustomTextField!
    @IBOutlet weak var logoImg: UIImageView!
    @IBOutlet weak var categoryNameTF: CustomTextField!
    @IBOutlet weak var imgDrop: UIImageView!
    
    //MARK: - VARIABLES
    let dropDown = DropDown()
    private var viewModel = UserSelectCategoryModel()
    private var dataList = [SelectedCategory]()
    private var catList = [String]()
    private var postViewModel = AddAddressViewMidel()
    private var catId = Int()
    var isImage = false
    var callBack: (()->())?
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        
        listApiCall()
        setDarkModelayout()
        parentCategoryTF.delegate = self
        categoryNameTF.delegate = self
    }
    
    //MARK: - FUNCTION
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true, completion: nil)
        }
    }
    
    //MARK: - ACTION
    @IBAction func btnExt(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    @IBAction func btnSave(_ sender: Any) {
        postNewRequest()
    }
    @IBAction func btnLogoPickerAction(_ sender: Any) {
        ImagePicker().pickImage(self) { (image) in
            self.logoImg.image = image
            self.isImage = true
            self.btnLogo.setImage(nil, for: .normal)
        }
    }
}

//MARK: - ExtensionsUITextFieldDelegate
extension RequestNewCategoryPopUpVC:UITextFieldDelegate{
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == parentCategoryTF {
            dropDown.dataSource =  self.catList
            dropDown.anchorView = parentCategoryTF
            dropDown.width = parentCategoryTF.frame.width
            dropDown.bottomOffset = CGPoint(x: 0, y: (parentCategoryTF as AnyObject).frame.size.height)
            dropDown.show()
            dropDown.direction = .bottom
            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
                guard let _ = self else { return }
                self?.catId =   self?.dataList[index].id ?? 0
                self?.parentCategoryTF.text = "\(item) "
            }
            return false
        }
//        else  if textField == categoryNameTF {
//            dropDown.dataSource =  self.catList
//            dropDown.anchorView = categoryNameTF
//            dropDown.width = categoryNameTF.frame.width
//            dropDown.bottomOffset = CGPoint(x: 0, y: (categoryNameTF as AnyObject).frame.size.height)
//            dropDown.show()
//            dropDown.selectionAction = { [weak self] (index: Int, item: String) in
//                guard let _ = self else { return }
//                self?.categoryNameTF.text = "\(item) "
//            }
//            return false
//        }
        return true
    }
}
 
//MARK: - API'S
extension RequestNewCategoryPopUpVC {
    private func listApiCall(){
        viewModel.selectCategoryApi(categoryId: "") { data in
            self.dataList = data ?? []
            for i in self.dataList {
                if let names = i.name {
                    self.catList.append(names)
                }
            }
        }
    }
    
    private func postNewRequest(){
        postViewModel.categoryrequestaddApi(name: categoryNameTF.text ?? "", categoryId: self.catId, image: logoImg, isImage: self.isImage) {
            self.dismiss(animated: true){
                self.callBack?()
            }
        }
    }
    
    //MARK: - DARK MODE
    func setDarkModelayout(){
          if traitCollection.userInterfaceStyle == .dark {
            imgDrop.tintColor = .black
          } else {
              imgDrop.tintColor = .black
          }
      }

      override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
          super.traitCollectionDidChange(previousTraitCollection)
          if traitCollection.userInterfaceStyle == .dark {
              imgDrop.tintColor = .black
          } else {
              imgDrop.tintColor = .black
          }
      }
}
