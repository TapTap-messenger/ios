//
//  TabPopOverVc.swift
//  TapTap
//
//  Created by cql136 on 05/08/22.
//

import UIKit

class TabPopOverVc: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var tableViewPopUp: UITableView!
    
    //MARK: - VARIABLES
    var arrayNames = ["Profile","Dashboad","Sign out"]
    var callBack: ((Int)->())?
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        tableViewPopUp.delegate = self
        tableViewPopUp.dataSource = self
    }
}

//MARK: - EXTENSION TABLEVIEW DATASOURCE DELEGATE
extension TabPopOverVc: UITableViewDataSource,UITableViewDelegate {
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TabPopOverTVC") as! TabPopOverTVC
        cell.lblText.text = arrayNames[indexPath.row]
        return cell
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return arrayNames.count
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.dismiss(animated: false) {
            self.callBack?(indexPath.row)
        }
    }
}
