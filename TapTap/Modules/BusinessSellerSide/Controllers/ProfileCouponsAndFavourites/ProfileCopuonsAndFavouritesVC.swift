//
//  ProfileCopuonsAndFavouritesVC.swift
//  TapTap
//
//  Created by cql136 on 08/08/22.
//

import UIKit

class ProfileCopuonsAndFavouritesVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var viewCopons: UIView!
    @IBOutlet weak var viewFav: UIView!
    @IBOutlet weak var btnCoupons: UIButton!
    @IBOutlet weak var btnFav: UIButton!
    @IBOutlet weak var coponsTableView: UITableView!
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        coponsTableView.delegate = self
        coponsTableView.dataSource = self
        btnFav.titleLabel?.textColor = .lightGray
        viewFav.backgroundColor = .lightGray
        btnCoupons.titleLabel?.textColor = AppColors.appColor.value
        viewCopons.backgroundColor = AppColors.appColor.value
    }
    
    //MARK: - ACTION
    @IBAction func btnCop(_ sender: Any) {
        btnFav.titleLabel?.textColor = .lightGray
        viewFav.backgroundColor = .lightGray
        btnCoupons.titleLabel?.textColor = AppColors.appColor.value
        viewCopons.backgroundColor = AppColors.appColor.value
    }
    @IBAction func btnFav(_ sender: Any) {
        btnFav.titleLabel?.textColor = AppColors.appColor.value
        viewFav.backgroundColor = AppColors.appColor.value
        btnCoupons.titleLabel?.textColor = .lightGray
        viewCopons.backgroundColor = .lightGray
    }
    @IBAction func btnUserEditProfile(_ sender: UIButton) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "UserEditProfileVC") as! UserEditProfileVC
        self.navigationController?.pushViewController(vc, animated: false)
    }
}

//MARK: - EXTENSION TABLE VIEW DELEGAET DATASOURCE
extension ProfileCopuonsAndFavouritesVC: UITableViewDelegate,UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 5
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = coponsTableView.dequeueReusableCell(withIdentifier: "ProfileCopuonsAndFavouritesTVC") as! ProfileCopuonsAndFavouritesTVC
        return cell
    }
}
