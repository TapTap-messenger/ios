//
//  AdvanceSearchVC.swift
//  TapTap
//
//  Created by cqlm2 on 14/12/23.
//

import UIKit
import AVFoundation
import AVKit
import Kingfisher
import SafariServices

class AdvanceSearchVC: UIViewController {
    
    
    enum screenType {
        case media
        case document
        case link
        case video
    }
    //MARK: Outlets
    @IBOutlet weak var collVw : UICollectionView!
    @IBOutlet weak var btnMedia : UIButton!
    @IBOutlet weak var btnDocument : UIButton!
    @IBOutlet weak var btnLinks : UIButton!
    @IBOutlet weak var linksVw : UIView!
    @IBOutlet weak var mediaVw : UIView!
    @IBOutlet weak var documentVw : UIView!
    @IBOutlet weak var videoVw : UIView!
    @IBOutlet weak var btnVideo : UIButton!
    @IBOutlet weak var backbtn : UIButton!
    
    var roomID = String()
    var screen : screenType = .media
    var messageEntity = [OneToOneChat]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        collVw.delegate = self
        collVw.dataSource = self
        setUpUI(view1: mediaVw, view2: documentVw, view3: linksVw,view4: videoVw, btn1: btnMedia, btn2: btnDocument, btn3: btnLinks,btn4: btnVideo)
        setUpData(type: [2,3])
    }
    
    //MARK: SetUp Data
    func setUpData(type: [Int]) {
        let messages = CoreDataHelper.shared.advanceSearchFetchMessages(for: self.roomID, messageTypes: type)
        
        if type == [1] {
            self.messageEntity = messages.filter { extractURL($0.message) != nil }
        } else {
            self.messageEntity = messages
        }
        
        self.setNoData()
        self.collVw.reloadData()
    }

    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnMediaAction(_ sender: UIButton) {
        screen = .media
        setUpUI(view1: mediaVw, view2: documentVw, view3: linksVw,view4: videoVw, btn1: btnMedia, btn2: btnDocument, btn3: btnLinks,btn4: btnVideo)
        setUpData(type: [2,3])
    }
    
    @IBAction func btnDocAction(_ sender: UIButton) {
        screen = .document
        setUpUI(view1: documentVw, view2: mediaVw, view3: linksVw,view4: videoVw, btn1: btnDocument, btn2: btnMedia, btn3: btnLinks,btn4: btnVideo)
        setUpData(type: [5])
    }
    
    @IBAction func btnLinkAction(_ sender: UIButton) {
        screen = .link
        setUpUI(view1: linksVw, view2: documentVw, view3: mediaVw,view4: videoVw, btn1: btnLinks, btn2: btnDocument, btn3: btnMedia,btn4: btnVideo)
        setUpData(type: [1])
    }
    
    @IBAction func btnVideoAction(_ sender: UIButton) {
        screen = .video
        setUpUI(view1: videoVw, view2: documentVw, view3: mediaVw,view4: linksVw, btn1: btnVideo, btn2: btnDocument, btn3: btnMedia,btn4: btnLinks)
    }
    

}

extension AdvanceSearchVC : UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.messageEntity.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let data = self.messageEntity[indexPath.row]
        if screen == .media {
            let cell =  collVw.dequeueReusableCell(withReuseIdentifier: "AdvanceSearchCVC1", for: indexPath) as! AdvanceSearchCVC
            if data.messageType == 2 {
                cell.imgVw.image = UIImage(data: data.chatImage ?? Data())
            } else {
                if let chatVideo = data.chatVideo, let videoURL = VideoHelper.url(for: chatVideo) {
                    cell.imgVw.kf.setImage(with: AVAssetImageDataProvider(assetURL: videoURL, seconds: 2))
                } else {
                    cell.imgVw.image = UIImage(named: "placeholder (1)")
                }
            }
           
            return cell
        } else if screen == .document {
            let cell =  collVw.dequeueReusableCell(withReuseIdentifier: "AdvanceSearchCVC", for: indexPath) as! AdvanceSearchCVC
            cell.txtLbl.attributedText = nil
            cell.txtLbl.text = data.message ?? ""
            cell.txtLbl.font = UIFont(name: "SpaceGrotesk-Bold", size: 18)
            cell.iconimgVw.isHidden = false
            return cell
        } else if screen == .link {
            let cell =  collVw.dequeueReusableCell(withReuseIdentifier: "AdvanceSearchCVC", for: indexPath) as! AdvanceSearchCVC
            let underlineAttribute = [NSAttributedString.Key.underlineStyle: NSUnderlineStyle.thick.rawValue]
            let displayText = (extractURL(data.message) ?? data.message) ?? ""
            let underlineAttributedString = NSAttributedString(string: displayText, attributes: underlineAttribute)
            cell.txtLbl.attributedText = underlineAttributedString
            cell.txtLbl.font = UIFont(name: "SpaceGrotesk-Regular", size: 14)
            cell.iconimgVw.isHidden = true
            return cell
        }
        return UICollectionViewCell()
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let data = self.messageEntity[indexPath.row]
        
        if data.messageType == 1 {
            self.openUrl(url: data.message ?? "")
        } else if data.messageType == 2 {
            self.previewImage(indexPath: indexPath)
        } else if data.messageType == 3 {
            self.playVideo(data)
        } else if data.messageType == 5 {
            self.openPDF(for: data)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if screen == .media || screen == .video {
            return CGSize(width: (collVw.frame.size.width / 2) - 6 , height: 250)
        } else if screen == .document || screen == .link {
            return CGSize(width: (collVw.frame.size.width / 1) - 10, height: 120)
        }
        return CGSize()
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
}

extension AdvanceSearchVC: UIDocumentInteractionControllerDelegate {
    
    func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
        return self
    }
    
    private func extractURL(_ text: String?) -> String? {
        guard let text = text else { return nil }
        
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        let range = NSRange(location: 0, length: text.utf16.count)
        
        var foundURL: String?
        detector?.enumerateMatches(in: text, options: [], range: range) { (result, _, stop) in
            if let url = result?.url {
                foundURL = url.absoluteString
                stop.pointee = true // stop after first URL
            }
        }
        
        return foundURL
    }

    
    private func setNoData() {
        if self.messageEntity.count == 0 {
            self.collVw.setNoDataMessage(NSLocalizedString("No data found", comment: ""), txtColor: .white)
        } else {
            self.collVw.backgroundView = nil
        }
    }
    
    private func openUrl(url: String) {
        if let url = URL(string: url), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
    
    private func previewImage(indexPath: IndexPath) {
        self.view.endEditing(true)
        if let cell = self.collVw.cellForItem(at: indexPath) as? AdvanceSearchCVC,
           let image = cell.imgVw.image {
            
            
            let sb = UIStoryboard(name: "Main", bundle: nil)
            guard let vc = sb.instantiateViewController(withIdentifier: "ImagePreviewerVC") as? ImagePreviewerVC else { return }
            vc.image = image
            vc.modalPresentationStyle = .overFullScreen
            vc.modalTransitionStyle = .crossDissolve
            self.present(vc, animated: true)           
        }
    }
    
    func playVideo(_ message: OneToOneChat) {
        guard let videoFileName = message.chatVideo,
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
    
    func openPDF(for message: OneToOneChat) {
        guard let fileName = message.chatDocument,
              let fileURL = DocumentHelper.url(for: fileName) else {
            CommonUtilities.shared.showAlert(message: "File not found.")
            return
        }

        let docController = UIDocumentInteractionController(url: fileURL)
        docController.delegate = self
        docController.presentPreview(animated: true)
    }
    
    private func setUpUI(view1: UIView,view2: UIView,view3: UIView,view4: UIView,btn1: UIButton,btn2: UIButton,btn3: UIButton,btn4: UIButton) {
        view1.backgroundColor = AppColors.yellowNew.value
        view2.backgroundColor = .white
        view3.backgroundColor = .white
        view4.backgroundColor = .white
        btn1.setTitleColor(AppColors.yellowNew.value, for: .normal)
        btn2.setTitleColor( .white , for: .normal)
        btn3.setTitleColor( .white , for: .normal)
        btn4.setTitleColor( .white , for: .normal)
        
    }
}
