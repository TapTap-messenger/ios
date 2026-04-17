//
//  SimilarProductVC.swift
//  TapTap
//
//  Created by cql136 on 27/07/22.
//

import UIKit
import SkeletonView
class SimilarProductVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tblView: UITableView!
    @IBOutlet weak var productSearchTF: CustomTextField!
    @IBOutlet weak var backLogo: UIButton!
    
    //MARK: - VARIABLES
    private var viewModel = SimilarProductViewModel()
    private var listData : [SimilarProductModelBody]?
    private var isAnimation = true
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setDarkModelayout()
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        getList()
    }
    //MARK: - ACTION
    @IBAction func btnAddMoney(_ sender: Any) {
    }
    @IBAction func btnAdd(_ sender: Any) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "AddSimilarProductsVC") as! AddSimilarProductsVC
        vc.isFrom = .add
        self.navigationController?.pushViewController(vc, animated: false)
    }
    @IBAction func btnSideMenu(_ sender: Any) {
//        NotificationCenter.default.post(name:NSNotification.Name("slideInView"), object: nil)
        showSellerMenu()
    }
    
    @objc func btnDelete(_ sender: UIButton){
        if let id = listData?[sender.tag].id {
            CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString("Are you sure want to delete this similar product", comment: "")) { yesss in
                self.viewModel.deleteSimilarProduct(id: id) {
                    self.listData?.remove(at: sender.tag)
                    self.tblView.reloadData()
                }
            } CancelMove: { nooo in
                print("Cancel")
            }

        }
    }
    @objc func btnEdit(_ sender: UIButton){
        let vc = storyboard?.instantiateViewController(withIdentifier: "AddSimilarProductsVC") as! AddSimilarProductsVC
        vc.isFrom = .edit
        vc.editBody = listData?[sender.tag]
        self.navigationController?.pushViewController(vc, animated: false)
    }
    
}

//MARK: - EXTENSION TABLEVIEW DELEGATE DATASOURCE
extension SimilarProductVC : UITableViewDelegate,UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isAnimation {
            return 2
        }
        else {
            return listData?.count ?? 0 
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SimilarProductsTVC") as! SimilarProductsTVC
        //set animation
        if isAnimation {
            cell.img.showAnimatedGradientSkeleton()
            cell.lblName.showAnimatedGradientSkeleton()
            cell.lblPrice.showAnimatedGradientSkeleton()
            cell.lblRecommended.showAnimatedGradientSkeleton()
        }
        else {
            cell.img.hideSkeleton()
            cell.lblName.hideSkeleton()
            cell.lblPrice.hideSkeleton()
            cell.lblRecommended.hideSkeleton()
            
            //set data
            if let image = listData?[indexPath.row].image {
                cell.img.imageLoad2(imageUrl: image)
            }
            if let recommended = listData?[indexPath.row].recommandationName {
                cell.lblRecommended.text = "\(NSLocalizedString("Recommended Product:", comment: "")) \(recommended)"
            }
            if let name = listData?[indexPath.row].name {
                cell.lblName.text = name
            }
            if let price = listData?[indexPath.row].price {
                cell.lblPrice.text = "\(NSLocalizedString("Price:", comment: "")) $\(price)"
            }
            
            cell.btnDelete.tag = indexPath.row
            cell.btnEdit.tag = indexPath.row
            cell.btnEdit.addTarget(self, action: #selector(btnEdit(_:)), for: .touchUpInside)
            cell.btnDelete.addTarget(self, action: #selector(btnDelete(_:)), for: .touchUpInside)
            
            
        }
        return cell
    }
}

//MARK: - API'S
extension SimilarProductVC {
    private func getList(){
        tblView.delegate = self
        tblView.dataSource = self
        viewModel.getSimilarPorduct { data  in
            self.isAnimation = false
            self.listData = data
            self.tblView.reloadData()
        }
    }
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
