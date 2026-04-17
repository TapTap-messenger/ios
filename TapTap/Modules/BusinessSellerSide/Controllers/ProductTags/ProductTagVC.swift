//
//  ProductTagVC.swift
//  TapTap
//
//  Created by cql136 on 29/07/22.
//

import UIKit
import SkeletonView
class ProductTagVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var productTagTableview: UITableView!
    @IBOutlet weak var tfSearchField: CustomTextField!
    @IBOutlet weak var backLogo : UIButton!
    
    //MARK: - VARIABLES
    private var getTagViewModel = AddProductOptionViewModel()
    private var isAnimation = true
    var tagsBody : [TagSearchBody]?
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        setDarkModelayout()
    }
    
    //MARK: - FUNCTION
    private func setup(){
        
        productTagTableview.delegate = self
        productTagTableview.dataSource = self
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
        getTagLisApiCall(tags: "")
    }
    
    //MARK: - ACTION
    @IBAction func btnSideMenu(_ sender: UIButton) {
//        NotificationCenter.default.post(name:NSNotification.Name("slideInView"), object: nil)
        showSellerMenu()
        
    }
    
    @IBAction func btnSearch(_ sender: UIButton){
        if tfSearchField.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.emptytags.rawValue, comment: ""))

        }else {
            getTagLisApiCall(tags: tfSearchField.text?.trimmingCharacters(in: .whitespaces) ?? "")
        }
        
    }
}

//MARK: - EXTENSION TABLEVIEW DELEGAET DATASOURCE
extension ProductTagVC: UITableViewDelegate,UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            return self.tagsBody?.count ?? 0
        }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = productTagTableview.dequeueReusableCell(withIdentifier: "ProductTagTVC") as! ProductTagTVC
        cell.listing = self.tagsBody?[indexPath.row]
        return cell
    }
}

//MARK: - API's
extension ProductTagVC {
    private func getTagLisApiCall(tags:String){
        getTagViewModel.productTagsListingApi(tag: tags) { data in
            self.tagsBody = data?.reversed()
            if data?.count == 0 {
                self.productTagTableview.setNoDataMessage(NSLocalizedString("No data found",comment: ""), txtColor: .white)
            }else {
                self.productTagTableview.backgroundView = nil
            }
            self.productTagTableview.reloadData()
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
