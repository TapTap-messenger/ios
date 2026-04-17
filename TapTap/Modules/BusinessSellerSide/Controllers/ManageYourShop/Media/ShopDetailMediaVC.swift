//
//  ShopDetailMediaVC.swift
//  TapTap
//
//  Created by cql136 on 29/07/22.
//

import UIKit

class ShopDetailMediaVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var uploadBannerImage: DesignableImage!
    @IBOutlet weak var logoImage: DesignableImage!
    
    //MARK: - VARIABLES
    private var viewModel = AddShopDetailsViewModel()
    private var getDatasModel = GetallShopDetailsAndProductViewModel()
    private var listData = ShopDetailModelBody()
    var shopId: Int?
    var callBack: (()->())?
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        getImageApiCall()
    }
    
    //MARK: - ACTION
    @IBAction func btnSave(_ sender: Any) {
        uploadImagesApiCall()
    }
    @IBAction func btnUploadBanner(_ sender: Any) {
        ImagePicker().pickImage(self) { (image) in
            self.uploadBannerImage.image = image
        }}
    @IBAction func btnUploadLogo(_ sender: Any) {
        ImagePicker().pickImage(self) { (image) in
            self.logoImage.image = image}
    }
}

//MARK: - API'S
extension ShopDetailMediaVC {
    private func uploadImagesApiCall(){
        viewModel.upload_media(id: shopId ?? 0, bannerImage: uploadBannerImage, logo: logoImage) {
            self.callBack?()
//            let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
//            let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
//            redViewController.selectedIndex = 0
//            explorePopup = true
//            let nav = UINavigationController.init(rootViewController: redViewController)
//            nav.isNavigationBarHidden = true
//            UIApplication.shared.windows.first?.rootViewController = nav
        }
    }
    private func getImageApiCall(){
        getDatasModel.getShopDelail(vendorId: Store.userDetails?.id ?? 0) { data in
            self.listData = data ?? ShopDetailModelBody()
            self.logoImage.imageLoad2(imageUrl: data?.shopDetail?.logo ?? "")
            self.uploadBannerImage.imageLoad2(imageUrl: data?.shopDetail?.bannerImage ?? "")
        }}
}
