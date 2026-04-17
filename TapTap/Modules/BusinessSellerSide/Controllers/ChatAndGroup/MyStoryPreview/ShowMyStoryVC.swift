//
//  ShowMyStoryVC.swift
//  TapTap
//
//  Created by cqlm2 on 27/11/24.
//

import UIKit
import OnlyPictures
import Kingfisher

class ShowMyStoryVC: UIViewController {
    
    @IBOutlet weak var collVw: UICollectionView!
    @IBOutlet weak var pgContCollVw: UICollectionView!
    @IBOutlet weak var picturesVw: OnlyHorizontalPictures!
    @IBOutlet weak var picturesVwBG: UIView!
    
    private var viewModel = ChatViewModel()
    var currentIndex = 0
    var storyId : Int?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        collVw.delegate = self
        collVw.dataSource = self
        collVw.isPagingEnabled = true
        picturesVw.delegate = self
        picturesVw.dataSource = self
        picturesVw.spacing = 1.0
        picturesVw.spacingColor = UIColor.clear
        picturesVw.gap = 22
        getStoryViewInfo()
    }
    
    
    private func getStoryViewInfo(){
        viewModel.getMyStoryInfo { [weak self] in
            guard let self = self else { return }
            
            if self.viewModel.myStoryInfoBody?.isEmpty == true {
                self.navigationController?.popViewController(animated: true)
                return
            }
            
            self.currentIndex = 0
            self.picturesVw.reloadData()
            self.collVw.reloadData()
            self.pgContCollVw.reloadData()
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
            self.collVw.addGestureRecognizer(tapGesture)
            
            if let storyId = self.storyId {
                if let index = self.viewModel.myStoryInfoBody?.firstIndex(where: {$0.id == storyId}) {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        let indexPath = IndexPath(item: index, section: 0)
                        self.collVw.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: false)
                    }
                }
            } else {
                let indexPath = IndexPath(item: 0, section: 0)
                self.collVw.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: false)
            }
        }
    }
    
    @objc func handleTap(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: view)
        guard let dataCount = viewModel.myStoryInfoBody , dataCount.count > 1 else { return }
        if location.x < view.bounds.size.width / 2 {
            if self.currentIndex != 0 {
                let indexPath = IndexPath(item: self.currentIndex - 1 , section: 0)
                self.collVw.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
            }
        } else {
            if self.currentIndex != (dataCount.count - 1) {
                let indexPath = IndexPath(item: self.currentIndex + 1 , section: 0)
                self.collVw.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: true)
            }
        }
    }
    
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnShareStory(_ sender: UIButton) {
        if let storyID = self.viewModel.myStoryInfoBody?[currentIndex].id {
            
            
            let items = [URL(string:sharePostUrl+("\(storyID)"))!]
            let ac = UIActivityViewController(activityItems: items, applicationActivities: nil)
            present(ac, animated: true)
            
//            let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
//            guard let vc = storyBoard.instantiateViewController(withIdentifier: "ShareMediaVC") as? ShareMediaVC else { return }
//            vc.modalPresentationStyle = .pageSheet
//            vc.shareType = .story
//            vc.mediaID = storyID.description
//            if let sheet = vc.sheetPresentationController {
//                sheet.detents = [.medium()]
//                sheet.prefersGrabberVisible = true
//            }
//            self.present(vc, animated: true, completion: nil)
        }
    }
    
    @IBAction func btnDeleteStory(_ sender: UIButton) {
        CommonUtilities.shared.showAlertCustomeBtn(message: NSLocalizedString("Are you sure want to delete this story?", comment: "")) { yessTap in
            if let storyId = self.viewModel.myStoryInfoBody?[self.currentIndex].id {
                self.viewModel.deleteStoryAPI(id: storyId)  { [weak self] in
                    guard let self = self else { return }
                    if self.viewModel.myStoryInfoBody?.count == 1 {
                        self.navigationController?.popViewController(animated: true)
                    } else {
                        self.getStoryViewInfo()
                    }
                   
                }
            }
            
        } CancelMove: { noTap in
            print("noTap")
        }
    }
   
}
 

extension ShowMyStoryVC : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.viewModel.myStoryInfoBody?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == collVw {
            
        
        guard let cell = collVw.dequeueReusableCell(withReuseIdentifier: "ShowMyStoryCVC", for: indexPath) as? ShowMyStoryCVC else { return UICollectionViewCell() }
        
        if self.viewModel.myStoryInfoBody?[indexPath.row].type == 1 {
            cell.imgVw.imageLoad2(imageUrl: (storyMediaURL)+(self.viewModel.myStoryInfoBody?[indexPath.row].media ?? ""))
            cell.playBtn.isHidden = true
        } else {
            let url = URL(string:(storyMediaURL)+(self.viewModel.myStoryInfoBody?[indexPath.row].media ?? ""))!
            cell.imgVw.kf.setImage(with: AVAssetImageDataProvider(assetURL: url, seconds: 2))
            cell.playBtn.isHidden = false
        }
        return cell
            
        } else {
            guard let cell = pgContCollVw.dequeueReusableCell(withReuseIdentifier: "StoryViewCountCVC", for: indexPath) as? StoryViewCountCVC else {
                return UICollectionViewCell()
            }
            cell.progressView.layer.cornerRadius = 2
            cell.progressView.backgroundColor = currentIndex == indexPath.row ? AppColors.yellowNew.value : UIColor.lightGray
            return cell
        }
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        if collectionView == collVw {
            return 0
        }
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        if collectionView == collVw {
            return 0
        }
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if collectionView == collVw {
            return CGSize(width: collectionView.frame.size.width, height: collectionView.frame.size.height)
        }
        return CGSize(width: (Int(collectionView.frame.size.width) / (self.viewModel.myStoryInfoBody?.count ?? 0)) - 10 , height: 4)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let width = scrollView.frame.width - (scrollView.contentInset.left*2)
        let index = scrollView.contentOffset.x / width
        currentIndex = Int(index)
        self.pgContCollVw.reloadData()
        self.picturesVw.isHidden = (self.viewModel.myStoryInfoBody?[Int(index)].reachPosts?.count ?? 0) == 0 ? true : false
        self.picturesVwBG.isHidden = (self.viewModel.myStoryInfoBody?[Int(index)].reachPosts?.count ?? 0) == 0 ? true : false
        
    }
}

extension ShowMyStoryVC: OnlyPicturesDelegate, OnlyPicturesDataSource {
    
   
    func pictureViews(_ imageView: UIImageView, index: Int) {
        print("pictureViews called",currentIndex)
        imageView.imageLoad2(imageUrl: (userImageURL)+(self.viewModel.myStoryInfoBody?[currentIndex].reachPosts?[index].userImage ?? ""))
        
    }
    
    func pictureView(_ imageView: UIImageView, didSelectAt index: Int) {
        let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "MyStoryInfoVC") as? MyStoryInfoVC else { return }
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.myStoryInfoBody = viewModel.myStoryInfoBody?[currentIndex]
        vc.callBack = { [weak self]  in
            guard let self = self else {return }
            self.getStoryViewInfo()
            
        }
        self.navigationController?.present(vc, animated: true)
    }
    
    func numberOfPictures() -> Int {
        return self.viewModel.myStoryInfoBody?[currentIndex].reachPosts?.count ?? 0
    }
    
    func visiblePictures() -> Int {
        3
    }
    
}

class ShowMyStoryCVC: UICollectionViewCell {
    
    @IBOutlet weak var imgVw: UIImageView!
    @IBOutlet weak var playBtn: UIButton!
    
}

class StoryViewCountCVC: UICollectionViewCell {
    @IBOutlet weak var progressView: UIView!
}
