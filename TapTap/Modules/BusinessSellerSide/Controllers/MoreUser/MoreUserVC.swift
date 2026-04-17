//
//  MoreUserVC.swift
//  TapTap
//
//  Created by cql136 on 11/08/22.
//

import UIKit

class MoreUserVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var listTableview: UITableView!
    @IBOutlet weak var btnSideMenu : UIButton!
    
    //MARK: - VARIABLES
    private var viewModel = GetSellerAddAcountViewModel()
    private var listData  : [GetSellerAccountModelBody] = []
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        setDarkModelayout()
    }
    
    //MARK: - FUCNTION
    private func setup(){
        NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
        listApiCall()
    }
    
    //MARK: - ACTION
    @IBAction func btnSideMenu(_ sender: Any) {
//        NotificationCenter.default.post(name:NSNotification.Name("slideInView"), object: nil)
        showSellerMenu()
    }
    @IBAction func btnAdd(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "AddSellerUserVC") as! AddSellerUserVC
        self.navigationController?.pushViewController(vc, animated: false)
    }
}

//MARK: - EXTENSION TABLEVIEW DELEGATE DATASOURCE
extension MoreUserVC : UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listData.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = listTableview.dequeueReusableCell(withIdentifier: "MoreUserTVC") as! MoreUserTVC
        
        //set Data -------------
        if let name = listData[indexPath.row].username {
            cell.lblName.text = name
        }
        if let email = listData[indexPath.row].email {
            cell.lblEmail.text = email
        }
        
        //------------------
        cell.btnDelete.tag = indexPath.row
        
        //btn delete action
        cell.btnDelete.addTarget(self, action: #selector(btndelete), for: .touchUpInside)
        return cell
    }
}

//MARK: - API'S
extension MoreUserVC {
    
    @objc func btndelete(sender:UIButton){
        let alert = UIAlertController(title: "Alert", message: "Are you sure you want to delete", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Delete", style: .default, handler: { [weak alert] (_) in
            let textField = alert?.textFields![0] // Force unwrapping because we know it exists.
            print("Text field: \(textField?.text ?? "")")
        }))
        alert.addAction(UIAlertAction(title: "Cancel", style: .default))
        self.present(alert, animated: true, completion: nil)
        listTableview.reloadData()
    }
    
    private func listApiCall(){
        listTableview.delegate = self
        listTableview.dataSource = self
        viewModel.getSellerAddAcountApi { data in
            self.listData = data ?? [GetSellerAccountModelBody]()
        }
        self.listTableview.reloadData()
    }
    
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
          }
      }
}

