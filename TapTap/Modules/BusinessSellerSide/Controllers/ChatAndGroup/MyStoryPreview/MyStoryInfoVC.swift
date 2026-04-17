//
//  MyStoryInfoVC.swift
//  TapTap
//
//  Created by cqlm2 on 27/11/24.
//

import AVFoundation
import UIKit
import Kingfisher

class MyStoryInfoVC: UIViewController {
    
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var viewCountlbl: UILabel!
    
    private var viewModel = ChatViewModel()
    var myStoryInfoBody : MyStoryInfoBody?
    var callBack: (()->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        updateViewCount()
        tblVw.reloadData()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true)
        }
    }
    
    fileprivate func updateViewCount() {
        guard let stories = myStoryInfoBody else  {
            viewCountlbl.text = "0"
            return
        }
        viewCountlbl.text = stories.reachPosts?.count.description ?? "0"
    }
    
    
    
    @IBAction func btnDelete(_ sender: UIButton) {
        CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString("Are you sure want to delete this story?", comment: "")) { yessTap in
            self.viewModel.deleteStoryAPI(id: self.myStoryInfoBody?.id ?? 0) { [weak self] in
                guard let self = self else { return }
                self.dismiss(animated: true) {
                    self.callBack?()
                }
            }
        } CancelMove: { noTap in
            print("noTap")
        }
        
    }
    
}

// MARK: - Table View
extension MyStoryInfoVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return myStoryInfoBody?.reachPosts?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tblVw.dequeueReusableCell(withIdentifier: "MyStoryInfoTVC") as? MyStoryInfoTVC,
              let post = myStoryInfoBody?.reachPosts?[safe: indexPath.row] else {
            return UITableViewCell()
        }
        
        cell.userReactionVw.isHidden = (post.reaction ?? "").isEmpty
        cell.userImgVw.LoadImage(baseUrl: userImageURL, imageUrl: post.userImage ?? "")
        cell.userName.text = post.userName ?? ""
        cell.userReactionlbl.text = post.reaction ?? ""
        
        if let coins = post.coins, !coins.isEmpty, let doubleCoins = Double(coins) {
            cell.coinAmountLbl.text = "\(roundToMax2Decimals(doubleCoins)) IGSC"
            cell.coinInfoVw.isHidden = false
        } else {
            cell.coinInfoVw.isHidden = true
        }
        return cell
    }
}

// MARK: - Safe Array Access
extension Array {
    subscript(safe index: Int) -> Element? {
        return (0..<count).contains(index) ? self[index] : nil
    }
}

class MyStoryInfoTVC : UITableViewCell {
    
    @IBOutlet weak var userImgVw: UIImageView!
    @IBOutlet weak var userReactionlbl: UILabel!
    @IBOutlet weak var userReactionVw: UIView!
    @IBOutlet weak var userName: UILabel!
    @IBOutlet weak var coinInfoVw: UIView!
    @IBOutlet weak var coinAmountLbl: UILabel!
    
}
