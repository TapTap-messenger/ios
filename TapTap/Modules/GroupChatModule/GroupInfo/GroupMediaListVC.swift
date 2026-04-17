//
//  GroupMediaListVC.swift
//  TapTap
//
//  Created by cqlm2 on 30/07/25.
//

import UIKit
import Combine
import Kingfisher
import AVFoundation
import AVKit


class GroupMediaListVC: UIViewController {
    
    @IBOutlet weak var collVw: UICollectionView!
    @IBOutlet weak var editBtn: UIButton!
    
    private var cancellables = Set<AnyCancellable>()
    var groupID: String?
    @Published var messageEntity = [GroupMessageEntity]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.editBtn.isHidden = true
        self.bindGroupMediaList()
        self.getGroupMedia()
    }
    
    deinit {
        print("GroupMediaListVC deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnEdit(_ sender: UIButton) {
        
    }
 
}

extension GroupMediaListVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return messageEntity.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "GroupMediaListCVC", for: indexPath) as? GroupMediaListCVC else { return  UICollectionViewCell() }
        let data = self.messageEntity[indexPath.row]
        if data.messageType == 2 {
            cell.mediatype.image = UIImage(named: "ic_photo_insta")
            cell.mediaImage.image = UIImage(data: data.groupImage ?? Data())
        } else {
            cell.mediatype.image = UIImage(named: "ic_reel")
            if let chatVideo = data.groupVideo, let videoURL = VideoHelper.url(for: chatVideo) {
                cell.mediaImage.kf.setImage(with: AVAssetImageDataProvider(assetURL: videoURL, seconds: 2))
            } else {
                cell.mediaImage.image = UIImage(named: "placeholder (1)")
            }
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let data = self.messageEntity[indexPath.row]
        if data.messageType == 2 {
            self.previewImage(indexPath: indexPath)
        } else if data.messageType == 3 {
            self.playVideo(data)
        }
        
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (collectionView.frame.size.width / 3) - 10, height: 158)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
}


extension GroupMediaListVC {
    
    fileprivate func getGroupMedia() {
        if let groupID = self.groupID {
            let groupMediaData = CoreDataHelper.shared.fetchGroupMedia(for: groupID, messageTypes: [2,3])
            self.messageEntity = groupMediaData
        } else {
            self.navigationController?.popViewController(animated: true)
        }
        
    }
    
    fileprivate func bindGroupMediaList() {
        self.$messageEntity
            .receive(on: DispatchQueue.main)
            .sink { [weak self] message in
                guard let self = self else { return }
                self.collVw.reloadData()
                self.setNoDataMsg(count: message.count)
            }.store(in: &cancellables)
    }
    
    private func setNoDataMsg(count: Int) {
        if count == 0 {
            collVw.setNoDataMessage(NSLocalizedString("No media found", comment: ""), txtColor: .white)
        } else {
            collVw.backgroundView = nil
        }
    }
    
    
    private func previewImage(indexPath: IndexPath) {
        self.view.endEditing(true)
        if let cell = self.collVw.cellForItem(at: indexPath) as? GroupMediaListCVC,
           let image = cell.mediaImage.image {
            
            let sb = UIStoryboard(name: "Main", bundle: nil)
            guard let vc = sb.instantiateViewController(withIdentifier: "ImagePreviewerVC") as? ImagePreviewerVC else { return }
            vc.image = image
            vc.modalPresentationStyle = .overFullScreen
            vc.modalTransitionStyle = .crossDissolve
            self.present(vc, animated: true)           
        }
    }
    
    func playVideo(_ message: GroupMessageEntity) {
        guard let videoFileName = message.groupVideo,
              let videoURL = VideoHelper.url(for: videoFileName) else {
            print("Video file not found")
            return
        }
        
        let player = AVPlayer(url: videoURL)
        let playerVC = AVPlayerViewController()
        playerVC.allowsPictureInPicturePlayback = false
        playerVC.player = player
        present(playerVC, animated: true) {
            player.play()
        }
    }
    
}


class GroupMediaListCVC : UICollectionViewCell {
    
    @IBOutlet weak var mediaImage: UIImageView!
    @IBOutlet weak var mediatype: UIImageView!
    
}
