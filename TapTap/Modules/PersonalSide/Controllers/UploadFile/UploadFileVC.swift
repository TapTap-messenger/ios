//
//  UploadFileVC.swift
//  TapTap
//
//  Created by cqlm2 on 18/07/25.
//

import UIKit
import Instructions

class UploadFileVC: UIViewController {
    
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var subTitleLbl: UILabel!
    @IBOutlet weak var dashBorderVw: DashedBorderView!
    @IBOutlet weak var switchBtn: UISwitch!
    @IBOutlet weak var groupInfoVw: UIView!
    @IBOutlet weak var groupNameLbl: UILabel!
    @IBOutlet weak var groupImgVw: UIImageView!
    @IBOutlet weak var bgVw: UIView!
    
    var callBack: (() -> Void)?
    let viewModel = AuthViewModel()
    var pickedMediaType: Int?
    var pickedImg : UIImage?
    var pickedUrl : URL?
    var groupId: Int?
    var coachMarksController = CoachMarksController()
    private var didStartCoachMarks = false

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        guard !didStartCoachMarks else { return }
        didStartCoachMarks = true
        setAndStartInstrcution()
    }

    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.stopInstruction()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true)
        }
    }
    
    @IBAction func btnGroupBubble(_ sender: UISwitch) {
        self.view.endEditing(true)
        
        guard sender.isOn else {
            groupInfoVw.isHidden = true
            groupId = nil
            return
        }
        
        let storyBoard = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "GroupListForPostVC") as? GroupListForPostVC else {
            sender.setOn(false, animated: true)
            return
        }
        
        let navVC = UINavigationController(rootViewController: vc)
        navVC.navigationBar.isHidden = true
        navVC.hidesBottomBarWhenPushed = true
        navVC.modalPresentationStyle = .pageSheet
        
        vc.callBack = { [weak self] groupInfo in
            guard let self = self, let groupInfo else {
                sender.setOn(false, animated: true)
                self?.groupId = nil
                return
            }
            self.groupId = groupInfo.groupID
            self.groupInfoVw.isHidden = false
            self.groupNameLbl.text = groupInfo.groupName ?? ""
            self.groupImgVw.imageLoad3(imageUrl: groupInfo.groupImage ?? "")
        }
        
        navVC.presentationController?.delegate = self
        
        if let sheet = navVC.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }
        
        self.present(navVC, animated: true)
        
    }
    
    @IBAction func btnMediaOption(_ sender: UIButton) {
        imagePickerClass(true, false, true).showPicker(self) { [weak self] image, type, url, mediaType, duration in
            guard let self = self else { return }
            DispatchQueue.main.async {
                let suffix = type == "image" ? ".Img" : ".mp4"
                self.pickedMediaType = type == "image" ? 1 : 2
                self.pickedImg = image
                self.pickedUrl = url  
                let timestamp = Int(Date().timeIntervalSince1970)
                let mediaName = "\(timestamp)\(suffix)"
                self.titleLbl.text = mediaName
                if let size = self.getMediaSize(url: url, image: image) {
                    self.subTitleLbl.text = size
                    print("\(type) size --", size)
                }
            }
        }
    }
    
    @IBAction func btnContinue(_ sender: UIButton) {
        if let pickedMediaType {
            
            switch pickedMediaType {
            case 1 :
                guard let pickedImg else { return }
                viewModel.addPostImage(media: pickedImg, mediatype: 1, groupId: self.groupId) { [weak self] in
                    guard let self = self else { return }
                    CommonUtilities.shared.showToast(message: NSLocalizedString("Post Added", comment: ""),textColor: .black)
                    self.dismiss(animated: true){
                        self.callBack?()
                    }
                }
                
            case 2:
                guard let pickedUrl else { return }
                viewModel.addPostVideo(media: pickedUrl, mediatype: 2, groupId: self.groupId) { [weak self] in
                    guard let self = self else { return }
                    CommonUtilities.shared.showToast(message: NSLocalizedString("Post Added", comment: ""),textColor: .black)
                    self.dismiss(animated: true) {
                        self.callBack?()
                    }
                }
            default:
                break
            }
            
            
        }
        
    }
    
}


extension UploadFileVC {
  
    func getMediaSize(url: URL?,image: UIImage?) -> String? {
        if let fileURL = url {
            // We have a URL -> get file size using FileManager
            do {
                let attributes = try FileManager.default.attributesOfItem(atPath: fileURL.path)
                if let fileSize = attributes[.size] as? UInt64 {
                    let fileSizeString = ByteCountFormatter.string(fromByteCount: Int64(fileSize), countStyle: .file)
                    return fileSizeString
                }
            } catch {
                print("Error getting file size from URL: \(error)")
                return nil
            }
        } else if let pickedImage = image {
            // No URL - convert UIImage to Data to get size
            if let imageData = pickedImage.jpegData(compressionQuality: 1.0) {
                let fileSizeString = ByteCountFormatter.string(fromByteCount: Int64(imageData.count), countStyle: .file)
                return fileSizeString
            }
            return nil
        }
        return nil
    }
    
    private func setAndStartInstrcution() {
        let isShown = UserDefaults.standard.object(forKey: "isShowUploadInstruction") as? Bool ?? false
        if !isShown {
            self.setUpInstruction { [weak self] in
                self?.startInstruction()
            }
        }
    }
    
}

extension UploadFileVC: UIAdaptivePresentationControllerDelegate {
    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
       
        if groupInfoVw.isHidden {
            self.groupId = nil
            switchBtn.setOn(false, animated: true)
        }
    }
}
