//
//  MessageTimerVC.swift
//  Taptap2
//
//  Created by GauravDhiman on 18/07/25.
//

import UIKit

class MessageTimerVC: UIViewController {
    
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var tblVwHeight: NSLayoutConstraint!
    private var timerArr = [NSLocalizedString("24 hours", comment: ""),NSLocalizedString("7 days", comment: ""),NSLocalizedString("90 days", comment: ""),NSLocalizedString("Disable", comment: "")]
    var selectedIndex = 0
    var callBack: ((Int, String) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tblVw.register(UINib(nibName: String(describing: MsgTimerTVC.self), bundle: nil), forCellReuseIdentifier: String(describing: MsgTimerTVC.self))
    }
    
    //MARK: - Actions
   
    @IBAction func didTapBack(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    @IBAction func didTapSelect(_ sender: Any) {
        self.dismiss(animated: true) {
            self.callBack?(self.selectedIndex,self.timerArr[self.selectedIndex])
        }
    }
    
}
 

extension MessageTimerVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        timerArr.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: String(describing: MsgTimerTVC.self), for: indexPath) as? MsgTimerTVC else { return  UITableViewCell() }
        cell.titleLbl.text =  timerArr[indexPath.row]
        cell.selectImg.image = selectedIndex == indexPath.row ? UIImage(named: "yellowCircle") : UIImage(named: "unSelctedCircle")
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.selectedIndex = indexPath.row
        self.tblVw.reloadData()
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        DispatchQueue.main.async {
            self.tblVwHeight.constant = self.tblVw.contentSize.height
        }
    }
    
}


