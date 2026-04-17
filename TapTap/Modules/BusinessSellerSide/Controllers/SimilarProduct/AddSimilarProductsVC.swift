//
//  AddSimilarProductsVC.swift
//  TapTap
//
//  Created by cql136 on 26/07/22.
//

import UIKit

class AddSimilarProductsVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var productNameTF: CustomTextField!
    @IBOutlet weak var recommendationProductNameTF: CustomTextField!
    @IBOutlet weak var imgProduct: UIImageView!
    @IBOutlet weak var priceTF: CustomTextField!
    @IBOutlet weak var backLogo: UIButton!
    
    //MARK: - VARIABLES
    enum screenType {
        case add
        case edit
    }
    private var viewModel = SimilarProductViewModel()
    var isImage = false
     var id = Int()
    var isFrom : screenType = .add
    var editBody : SimilarProductModelBody?
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        if isFrom == .edit {
            setupEditData()
        }
        
    }
    
    //MARK: - FUNCTION
    private func setup(){
        setDarkModelayout()
        priceTF.keyboardType = .numberPad
    }
    
    private func setupEditData(){
        self.imgProduct.imageLoad2(imageUrl: editBody?.image ?? "")
        self.productNameTF.text = editBody?.name ?? ""
        self.recommendationProductNameTF.text = editBody?.recommandationName ?? ""
        self.priceTF.text = editBody?.price?.description ?? ""
        self.isImage = true
        
    }
    //MARK: - ACTION
    @IBAction func btnImagePicker(_ sender: UIButton) {
        ImagePicker().pickImage(self) { (image) in
            self.isImage = true
            self.imgProduct.image = image
        }
    }
    @IBAction func btnback(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func btnAdd(_ sender: UIButton) {
        if isFrom == .add{
            postData()
        } else {
            editPorduct()
        }
    }
    
}

//MARK: - API'S
extension AddSimilarProductsVC {
    private func postData(){
        viewModel.similarProductPost(name: productNameTF.text ?? "", recommandationName: recommendationProductNameTF.text ?? "", price: priceTF.text ?? "", isImage: isImage, image: imgProduct) {
            self.navigationController?.popViewController(animated: true)
        }
    }
    private func editPorduct(){
        viewModel.editSimilarPorduct(name: productNameTF.text ?? "", recommandationName: recommendationProductNameTF.text ?? "", price: priceTF.text ?? "", image: imgProduct, id: id) {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    //Set dark mode
    func setDarkModelayout(){
          if traitCollection.userInterfaceStyle == .dark {
              backLogo.tintColor = .white
          } else {
              backLogo.tintColor = .black
          }
      }

      override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
          super.traitCollectionDidChange(previousTraitCollection)
          if traitCollection.userInterfaceStyle == .dark {
              backLogo.tintColor = .white
          } else {
              backLogo.tintColor = .black
          }
      }
}
