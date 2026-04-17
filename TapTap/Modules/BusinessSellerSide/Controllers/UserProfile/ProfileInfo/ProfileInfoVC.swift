//
//  ProfileInfoVC.swift
//  TapTap
//
//  Created by cql136 on 27/07/22.
//

import UIKit
import SkeletonView
import AVFoundation
import AVKit

class ProfileInfoVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var imagesCollectionView: UICollectionView!
    @IBOutlet weak var imgProfile: UIImageView!
    @IBOutlet weak var addFriendBtn: UIButton!
    @IBOutlet weak var newPostBtn: UIButton!
    @IBOutlet weak var sendIGSCBtn: UIButton!
    @IBOutlet weak var lblUserName: UILabel!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var settingsButton: UIButton!
    @IBOutlet weak var mentionName: UILabel!
    @IBOutlet weak var igscVw: UIView!
    @IBOutlet weak var igscLbl: UILabel!
    @IBOutlet weak var messageBtn: UIButton!
    
    //MARK: - VARIABLES
    private var viewModel = AuthViewModel()
    private var walletViewModel = WalletViewModel()
    private var otherProfileData : GetOtherProfileViewModelBody?
    var profileID = Int()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        profileID = (profileID == 0 ? Store.userDetails?.id : profileID) ?? 0
        showSkelton()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        setTapGesture()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        manageUI()
        getProfileInfoAPI()
    }

    //MARK: - ACTION
    
    @IBAction func btnSendIGSC(_ sender: UIButton) {
        self.sendIGSC(userID: self.profileID)
    }
    
    @IBAction func btnSettingsAction(_ sender: UIButton) {
        
        
        let storyBaord = UIStoryboard(name: "Settings", bundle: nil)
        guard let vc = storyBaord.instantiateViewController(withIdentifier: "SettingsVC") as? SettingsVC else { return }
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)

    }
    
    @IBAction func btnAddNewFriend(_ sender: UIButton) {
        guard var userInfo = otherProfileData else {
            return
        }
        
        if userInfo.alreadyFrind == 2 {
            viewModel.unfollowUserAPI(userId: profileID) { [weak self] in
                guard let self = self else { return }
                userInfo.alreadyFrind = 0
                self.addFriendBtn.isUserInteractionEnabled = true
                self.messageBtn.isHidden = true
                self.addFriendBtn.setTitle(NSLocalizedString("Add Friend",comment: ""), for: .normal)
            }
        } else {
            viewModel.addFriendAPI(userId: profileID, status: 1) { [weak self] in
                guard let self = self else { return }
                self.addFriendBtn.isHidden = false
                self.addFriendBtn.isUserInteractionEnabled = false
                self.addFriendBtn.setTitle(NSLocalizedString("Requested",comment: ""), for: .normal)
            }
        }
        
    }
    
    @IBAction func btnFriendListAction(_ sender:UIButton) {
        
        guard let vc = self.storyboard?.instantiateViewController(withIdentifier: "SelectContactVC") as? SelectContactVC else { return }
        vc.isnotFriendList = false
        vc.userID = self.profileID
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    @IBAction func postBtnClick(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "UploadFileVC") as? UploadFileVC else { return }
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        vc.callBack = { [weak self] in
            self?.getProfileInfoAPI()
        }
        self.present(vc, animated: true, completion: nil)
    }
    
    @IBAction func pop(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func btnEditProfile(_ sender: UIButton) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "UserEditProfileVC") as! UserEditProfileVC
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }

    @IBAction func btnSendMessage(_ sender: UIButton) {
        if let viewControllers = navigationController?.viewControllers,
              viewControllers.contains(where: { $0 is WebRTCChatVC }) {
               navigationController?.popViewController(animated: true)
        } else {
            guard let vc = self.storyboard?.instantiateViewController(withIdentifier: "WebRTCChatVC") as? WebRTCChatVC, profileID != 0  else { return }
            vc.otherUserID = String(profileID)
            vc.isTranslationOn = false
            vc.userName = self.otherProfileData?.userDetail?.username ?? ""
            vc.userImage = self.otherProfileData?.userDetail?.image ?? ""
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    
    //MARK: deletePostAPI
    @objc func deletePostAPI(sender: UIButton) {
        let index = sender.tag
        
        guard let userinfo = otherProfileData, let id = userinfo.posts?.rows?[index].id else {
            return
        }
        
        CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString(RegexMessage.deletePost.rawValue, comment: "")) { yess in
            self.viewModel.deleteAPI(id: id) { [weak self] data in
                guard let self = self else { return }
                
                DispatchQueue.main.async {
                    
                    self.imagesCollectionView.performBatchUpdates({
                        self.otherProfileData?.posts?.rows?.remove(at: index)
                        self.imagesCollectionView.deleteItems(at: [IndexPath(item: index, section: 0)])
                    })

                    if self.otherProfileData?.posts?.rows?.count ?? 0 == 0 {
                        self.imagesCollectionView.setNoDataMessage(NSLocalizedString("No Post has been uploaded yet", comment: ""), txtColor: .white)
                    } else {
                        self.imagesCollectionView.backgroundView = nil
                    }
                }
            }
        } CancelMove: { nooo in
            print("No tapped")
        }
    }
}


//MARK: - EXTENSION COLLECTIONVIEW DELEGATE ,DATASOURCE,FLOWLATYOUT

extension ProfileInfoVC : SkeletonCollectionViewDataSource {
    
    func collectionSkeletonView(_ skeletonView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 9
    }
    
    func collectionSkeletonView(_ skeletonView: UICollectionView, cellIdentifierForItemAt indexPath: IndexPath) -> ReusableCellIdentifier {
        return "ProfileInfoCVC"
    }
    
}

extension ProfileInfoVC : UICollectionViewDelegate ,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
          return otherProfileData?.posts?.rows?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = imagesCollectionView.dequeueReusableCell(withReuseIdentifier: "ProfileInfoCVC", for: indexPath) as? ProfileInfoCVC else {
            return UICollectionViewCell()
        }
        cell.listing = otherProfileData?.posts?.rows?[indexPath.item]
        cell.deletBtn.tag = indexPath.row
        cell.deletBtn.addTarget(self, action: #selector(deletePostAPI(sender:)), for: .touchUpInside)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 6
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let coll = imagesCollectionView.bounds.width
        return CGSize (width: (coll/3) - 6, height: 160)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if let mediaType = otherProfileData?.posts?.rows?[indexPath.row].mediatype, let media = otherProfileData?.posts?.rows?[indexPath.row].media {
            if mediaType == 1 {
                
                let sb = UIStoryboard(name: "Main", bundle: nil)
                guard let vc = sb.instantiateViewController(withIdentifier: "ImagePreviewerVC") as? ImagePreviewerVC else { return }
                vc.imageUrl = media
                vc.modalPresentationStyle = .overFullScreen
                vc.modalTransitionStyle = .crossDissolve
                self.present(vc, animated: true)
                
            } else {
                
                guard let videoURL = URL(string: media) else { return }
                let player = AVPlayer(url: videoURL)
                let playerViewController = AVPlayerViewController()
                playerViewController.allowsPictureInPicturePlayback = false
                playerViewController.player = player
                present(playerViewController, animated: true) {
                    player.play()
                }
            }
        }
    }
}

//MARK: - API's
extension ProfileInfoVC {
    
    private func manageUI() {
        newPostBtn.layer.borderColor = UIColor.darkGray.cgColor
        newPostBtn.layer.borderWidth = 1
        addFriendBtn.isHidden = profileID == Store.userDetails?.id ? true : false
        newPostBtn.isHidden = profileID == Store.userDetails?.id ? false : true
        settingsButton.isHidden = profileID == Store.userDetails?.id ? false : true
        igscVw.isHidden = profileID == Store.userDetails?.id ? false : true
        sendIGSCBtn.isHidden = profileID == Store.userDetails?.id ? true : false
        backButton.isHidden = profileID == Store.userDetails?.id ? true : false
    }
    
    
    @objc func profileImgTapped(_ gesture : UITapGestureRecognizer) {
        self.view.endEditing(true)
        
        guard let imageUrl = self.otherProfileData?.userDetail?.image, imageUrl != "" else {
            print("image Url error")
            return
        }
        
        let sb = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = sb.instantiateViewController(withIdentifier: "ImagePreviewerVC") as? ImagePreviewerVC else { return }
        vc.imageUrl = imageUrl
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        self.present(vc, animated: true)
 
    }
    
    private func getIGSCBalance() {
        walletViewModel.getCoinBalance(coinType: .IGSC) { [weak self] result, code in
            guard let self = self else { return }
            switch result {
                
            case .success(let response):
                DispatchQueue.main.async {
                    let igscBal = response.igscoinBalance ?? 0
                    self.igscLbl.text = "\(roundToMax2Decimals(igscBal).description) igsc"
                        
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self.igscLbl.text = "0 igsc"
                    print("error in getting IGSC balance",error)
                }
                
            }
        }
    }
    
    private func sendIGSC(userID: Int) {
        if userID == Store.userDetails?.id {
            return
        }
        
        guard let userInfo = otherProfileData else {
            return
        }
        
        self.walletViewModel.getWalletAddressOther(userID: String(userID), showLoader: true) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let response):
                DispatchQueue.main.async {
                   
                    let obj = HomeListModelBody(userID: userID, username: userInfo.userDetail?.username ?? "", userImage: (userInfo.userDetail?.image ?? ""))
                        let stry = UIStoryboard(name: "Payments", bundle: nil)
                        guard let vc = stry.instantiateViewController(withIdentifier: "SendCoinToPostVC") as? SendCoinToPostVC else { return }
                        vc.hidesBottomBarWhenPushed = true
                        vc.userDataObj = obj
                        vc.otherUserWalletAddress = response.igscoinWallet
                        self.navigationController?.pushViewController(vc, animated: true)
                }
                
            case .failure(let error):
                    DispatchQueue.main.async {
                        CommonUtilities.shared.showAlert(message: NSLocalizedString("No wallet found", comment: ""))
                        print(error.localizedDescription)
                    }
            }
        }
        
        
        
    }
    
    
    private func setReqBtn(frindStatus: Int) {
        if frindStatus == 0 {
            self.addFriendBtn.isHidden = false
            self.addFriendBtn.isUserInteractionEnabled = true
            self.addFriendBtn.setTitle(NSLocalizedString("Add Friend",comment: ""), for: .normal)
            self.messageBtn.isHidden = true
        } else if frindStatus == 1 {
            self.addFriendBtn.isHidden = false
            self.addFriendBtn.isUserInteractionEnabled = false
            self.addFriendBtn.setTitle(NSLocalizedString("Requested",comment: ""), for: .normal)
            self.messageBtn.isHidden = true
        } else {
            self.addFriendBtn.isHidden = false
            self.addFriendBtn.isUserInteractionEnabled = true
            self.addFriendBtn.setTitle(NSLocalizedString("Remove",comment: ""), for: .normal)
            self.messageBtn.isHidden = false
        }
    }
    
    private func getProfileInfoAPI() {
        imagesCollectionView.showAnimatedGradientSkeleton()
        imagesCollectionView.backgroundView = nil
        viewModel.getOtherProfile(id: profileID,showLoader: false) { [weak self] userInfo in
            guard let self = self else { return }
            DispatchQueue.main.async {
                guard let data = userInfo else {
                    return
                }
                
                if self.profileID != Store.userDetails?.id {
                    self.setReqBtn(frindStatus: data.alreadyFrind ?? 0)
                } else {
                    self.getIGSCBalance()
                    self.messageBtn.isHidden = true
                }
                
                self.otherProfileData = data
                self.otherProfileData?.posts?.rows?.reverse()
                self.lblUserName.text = data.userDetail?.username ?? ""
                self.mentionName.text = "@\(data.userDetail?.username?.lowercased().removeWhiteSpace ?? "")"
                self.profileID = data.userDetail?.id ?? 0
                self.imgProfile.imageLoad3(imageUrl: data.userDetail?.image ?? "")
                
                
                let settingObj = AppSettingModel(notificationStatus: data.userDetail?.notificationStatus ?? 0, groupStatus: data.userDetail?.groupStatus ?? 0)
                Store.appSettings = settingObj
                
                if data.posts?.rows?.count ?? 0 == 0 {
                    self.imagesCollectionView.setNoDataMessage(NSLocalizedString("No Post has been uploaded yet", comment: ""), txtColor: .white)
                } else {
                    self.imagesCollectionView.backgroundView = nil
                }
                
                self.hideSkelton()
                self.imagesCollectionView.reloadData()
                
                
            }
        }
    }
    
    private func showSkelton() {
        self.imagesCollectionView.showAnimatedGradientSkeleton()
        self.imgProfile.showAnimatedGradientSkeleton()
    }
    
    private func hideSkelton() {
        self.imgProfile.hideSkeleton()
        self.imagesCollectionView.hideSkeleton()
    }
    
    private func setTapGesture() {
        let gestureProfilePic = UITapGestureRecognizer(target: self, action: #selector(self.profileImgTapped(_:)))
        self.imgProfile.addGestureRecognizer(gestureProfilePic)
        self.imgProfile.isUserInteractionEnabled = true
    }
    
}
