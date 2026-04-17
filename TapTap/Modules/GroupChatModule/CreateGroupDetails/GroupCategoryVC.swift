//
//  GroupCategoryVC.swift
//  TapTap
//
//  Created by cqlm2 on 27/11/25.
//

import UIKit

class GroupCategoryVC: UIViewController {
    
    @IBOutlet weak var tblVw: UITableView!
    @IBOutlet weak var tblVwHeight: NSLayoutConstraint!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var clearBtn: UIButton!
    
    enum ScreenTypeEnum: String {
        case category
        case subCategory
    }
    
    private var selectedIndex = -1
    private var listArr: [String] = []
    var screenType: ScreenTypeEnum = .category
    var categoryName : String = ""
    var subCategoryName: String = ""
    var callBack: ((String) -> Void)?
    var callBackClear: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        titleLbl.text = screenType == .category ? NSLocalizedString("Category", comment: "") : NSLocalizedString("SubCategory", comment: "")
        tblVw.register(UINib(nibName: String(describing: MsgTimerTVC.self), bundle: nil), forCellReuseIdentifier: String(describing: MsgTimerTVC.self))
        self.setupListing()
        if screenType == .category && self.accessibilityHint == "chat" && categoryName != ""{
            clearBtn.isHidden = false
        } else {
            clearBtn.isHidden = true
        }
    }
    
    
    @IBAction func didTapBack(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    @IBAction func didTapSelect(_ sender: Any) {
        if self.selectedIndex == -1 {
            return
        } else {
            self.dismiss(animated: true) {
                self.callBack?(self.listArr[self.selectedIndex])
            }
        }
    }
    
    @IBAction func didTapClear(_ sender: Any) {
        self.dismiss(animated: true) {
            self.callBackClear?()
        }
    }
    
    private func setupListing() {
        
        let modelObj: [GroupCategoryModel] = [

            GroupCategoryModel(categoryName: "Social", subCategory: ["Family", "Friends", "Couples", "Events & Parties", "Travel"]),

            GroupCategoryModel(categoryName: "Work / Business", subCategory: ["Work", "Projects", "Networking", "Team", "Clients & Sales"]),

            GroupCategoryModel(categoryName: "Interests / Hobbies", subCategory: ["Fitness & Sports", "Gaming", "Music", "Movies & Series", "Crypto & Trading", "Tech & Programming", "Photography", "Lifestyle"]),

            GroupCategoryModel(categoryName: "Education", subCategory: ["Education", "School", "University", "Courses & Learning"]),

            GroupCategoryModel(categoryName: "Community", subCategory: ["Local Community", "Neighborhood", "Volunteering"]),

            GroupCategoryModel(categoryName: "Marketplace", subCategory: ["Marketplace", "Buy & Sell", "Offers", "Services"]),

            GroupCategoryModel(categoryName: "General", subCategory: ["Announcements", "General", "Private", "Custom"])
        ]

        if self.screenType == .category {
            self.listArr = modelObj.map({ $0.categoryName })
            self.selectedIndex = modelObj.firstIndex(where: { $0.categoryName == self.categoryName }) ?? -1
            
        } else if self.screenType == .subCategory {
            let subArr = modelObj.first(where: { $0.categoryName == self.categoryName })?.subCategory ?? []
            self.listArr = subArr
            self.selectedIndex = subArr.firstIndex(where: { $0 == self.subCategoryName }) ?? -1
        }
        
        self.tblVw.reloadData()
    }
    
}

extension GroupCategoryVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.listArr.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: String(describing: MsgTimerTVC.self), for: indexPath) as? MsgTimerTVC else { return  UITableViewCell() }
        cell.titleLbl.text = self.listArr[indexPath.row]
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


struct GroupCategoryModel {
    var categoryName: String
    var subCategory: [String]
}
