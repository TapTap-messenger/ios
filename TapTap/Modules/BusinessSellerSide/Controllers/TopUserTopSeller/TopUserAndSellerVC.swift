
//  TopUserAndSellerVC.swift
//  TapTap
//
//  Created by cql136 on 02/08/22.
//
import UIKit
import SkeletonView
class TopUserAndSellerVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var lblBest: UILabel!
    @IBOutlet weak var topUserTableview: UITableView!
    @IBOutlet var mainBackView: UIView!
    
    //MARK: - VARIABLES
    var isfrom = Int()
    private var viewModel = TopUserTopSeller()
    private var topListUserData : [TopUserListingBody?]?
    private var topSellerListData : [TopSellerListingBody?]?
    private var isAnimation = true
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()}
    
    //MARK: - ACTION
    @IBAction func btnExit(_ sender: UIButton) {self.navigationController?.popViewController(animated: true)}
    
    //MARK: - FUNCTIONS
    func setup(){
        topUserTableview.delegate = self
        topUserTableview.dataSource = self
        if isfrom == 1{
            lblBest.text = NSLocalizedString("The best users", comment: "")
            self.mainBackView.backgroundColor = #colorLiteral(red: 0.9843137255, green: 0.7294117647, blue: 0, alpha: 1)
            self.topUserTableview.backgroundColor = .clear
            topUserListApiCall()
        }
        else {
            lblBest.text = NSLocalizedString("The best sellers", comment: "")
            self.mainBackView.backgroundColor = .black
            self.topUserTableview.backgroundColor = .clear
            topSellerListApiCall()
        }
    }
}

//MARK: - TABLEVIEW DELEGATE DATASOURCE
extension TopUserAndSellerVC : UITableViewDelegate , UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            if isfrom == 1 {
                return topListUserData?.count ?? 0
            }
            else {
                return topSellerListData?.count ?? 0
            }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = topUserTableview.dequeueReusableCell(withIdentifier: "TopUserTopSellerTVC") as! TopUserTopSellerTVC
            if isfrom == 1 {
                cell.backgroundColor = #colorLiteral(red: 0.9843137255, green: 0.7294117647, blue: 0, alpha: 1)
                if let name = topListUserData?[indexPath.row]?.userDetail?.name {
                    cell.lblName.text = name
                }
                if let points = topListUserData?[indexPath.row]?.vaporianaCount {
                    cell.lblPoints.text = "\(points) vapc"
                }
                if let image = topListUserData?[indexPath.row]?.userDetail?.image {
                    cell.lblImage.imageLoad2(imageUrl: image)
                }
            }
            else {
                cell.backgroundColor = .black
                if let sellerName = topSellerListData?[indexPath.row]?.username {
                    cell.lblName.text = sellerName
                }
                cell.lblPoints.text = "OK"
//                if let sellerPoints = topSellerListData[indexPath.row]?.vaporianaCount {
//                    cell.lblPoints.text = "\(sellerPoints)"
//                }
                if let image = topSellerListData?[indexPath.row]?.image {
                    cell.lblImage.imageLoad2(imageUrl: image)
                }
            }
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if  isfrom != 1 {
            let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            let vc = storyBoard.instantiateViewController(withIdentifier: "SalesPersonVC") as! SalesPersonVC
            publicVernderID = topSellerListData?[indexPath.row]?.id ?? 0
            vc.userImage = (topSellerListData?[indexPath.row]?.image ?? "")
            vc.useraName = (topSellerListData?[indexPath.row]?.username ?? "")
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

//MARK: - API LIS
extension TopUserAndSellerVC {
    private func topUserListApiCall(){
        viewModel.getTopUserList { data in
            self.isAnimation = false
            self.topListUserData = data ?? [TopUserListingBody?]()
            self.topUserTableview.reloadData()
        }
    }
    private func topSellerListApiCall(){
        viewModel.getTopSellerList { data in
            self.isAnimation = false
            self.topSellerListData = data ?? [TopSellerListingBody?]()
            self.topUserTableview.reloadData()
        }
    }
}
