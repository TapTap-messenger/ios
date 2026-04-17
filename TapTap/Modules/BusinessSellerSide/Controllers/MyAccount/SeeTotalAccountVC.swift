//
//  SeeTotalAccountVC.swift
//  TapTap
//
//  Created by cqlm2 on 17/04/26.
//

import UIKit

class SeeTotalAccountVC: UIViewController {

    //MARK: - OUTLETS
    @IBOutlet weak var listTableView: UITableView!
    @IBOutlet weak var btnBack : UIButton!
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        listTableView.delegate = self
        listTableView.dataSource = self
        setDarkModelayout()
    }

    //MARK: - ACTION
    @IBAction func btnPop(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
}

//MARK: - EXTENSION TABLEVIEW DELEGATE DATASOURCE
extension SeeTotalAccountVC: UITableViewDelegate,UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 3
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = listTableView.dequeueReusableCell(withIdentifier: "SeeTotalAccountTVC") as! SeeTotalAccountTVC
        return cell
    }
    func setDarkModelayout(){
          if traitCollection.userInterfaceStyle == .dark {
            btnBack.tintColor = .white
          } else {
              btnBack.tintColor = .black
          }
      }

      override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
          super.traitCollectionDidChange(previousTraitCollection)
          if traitCollection.userInterfaceStyle == .dark {
              btnBack.tintColor = .white
          } else {
              btnBack.tintColor = .black
          }
      }
}
