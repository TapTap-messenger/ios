//
//  PostViewController.swift
//  TapTap
//
//  Created by cqlios12 on 12/12/23.
//

import UIKit
import AVFoundation
import MBProgressHUD
import QCropper

class PostViewController: UIViewController {
    
    private var viewModel = AuthViewModel()
    var VideoStruct : ImageStructInfo?
    var mediatype = 0
    var videoURL:URL?
    var callBack: (()->())?
    var picker = UIImagePickerController()
    var orignalImage: UIImage?
    
    @IBOutlet weak var postImgVw: UIImageView!
    @IBOutlet weak var videoBtn: UIButton!
    @IBOutlet weak var stackView: UIStackView!
    @IBOutlet weak var imagePickBtn: UIButton!
    @IBOutlet weak var filteBtn: UIButton!
    
    //MARK: viewDidLoad
    override func viewDidLoad(){
        super.viewDidLoad()
        self.videoBtn.isHidden = true
        self.stackView.isHidden = true
        picker.videoMaximumDuration = 60
    }
    
    //MARK: closeBtnClick
    @IBAction func closeBtnClick(_ sender:Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    //MARK: saveBtnClick
    @IBAction func saveBtnClick(_ sender:Any){
        if mediatype == 1 {
            let imageView = UIImageView(image:postImgVw.image)
            guard let img = postImgVw.image else { return }
            self.viewModel.addPostImage(media:img, mediatype: 1) { [weak self] in
                guard let self = self else { return }
                self.callBack?()
                self.navigationController?.popViewController(animated: true)
            }
        } else if mediatype == 2 {
            guard let url = videoURL else {
                return
            }
            self.viewModel.addPostVideo(media:url, mediatype: 2) { [weak self] in
                guard let self = self else { return }
                self.callBack?()
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    
    //MARK: postBtnClick
    @IBAction func postBtnClick(_ sender:Any) {
        let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "PostMediaOptionPopupVC") as? PostMediaOptionPopupVC else { return }
        vc.modalTransitionStyle = .crossDissolve
        vc.accessibilityHint = "chooseOption"
        vc.modalPresentationStyle = .overCurrentContext
        vc.optionCallBack = { [weak self] option in
            guard let self  = self else { return }
            if option == "VIDEO" || option == "PHOTO" {
                self.mediatype = option == "PHOTO" ? 1 : 2
                guard let vc = storyBoard.instantiateViewController(withIdentifier: "PostMediaOptionPopupVC") as? PostMediaOptionPopupVC else { return }
                vc.modalTransitionStyle = .crossDissolve
                vc.accessibilityHint = "selectSource"
                vc.modalPresentationStyle = .overCurrentContext
                vc.optionCallBack = { [weak self] option in
                    guard let self  = self else { return }
                    if option == "CAMERA" {
                        if UIImagePickerController.isSourceTypeAvailable(.camera) {
                            picker.sourceType = .camera
                            picker.delegate = self
                            picker.allowsEditing = self.mediatype == 1 ? false : true
                            picker.mediaTypes = self.mediatype == 1 ? ["public.image"] : ["public.movie"]
                            picker.videoMaximumDuration = 60
                            picker.modalPresentationStyle = .pageSheet
                            self.present(picker, animated: true, completion: nil)
                        } else {
                            CommonUtilities.shared.showAlert(message: "Camera not available")
                        }
                    } else if option == "GALLERY" {
                        if UIImagePickerController.isSourceTypeAvailable(.savedPhotosAlbum) {
                            picker.sourceType = .savedPhotosAlbum
                            picker.delegate = self
                            picker.allowsEditing = self.mediatype == 1 ? false : true
                            picker.mediaTypes = self.mediatype == 1 ? ["public.image"] : ["public.movie"]
                            picker.videoMaximumDuration = 60
                            picker.modalPresentationStyle = .pageSheet
                            self.present(picker, animated: true, completion: nil)
                        } else {
                            CommonUtilities.shared.showAlert(message: "Saved Photos Album not available")
                        }
                    }
                }
                self.present(vc, animated: true)
            }
        }
        self.present(vc, animated: true)
    }

    
    @IBAction func filterClick(_ sender: Any) {
        let image = UIImage(named:"MicrosoftTeams-image__86 1")!
        if image == postImgVw.image ?? image{
            CommonUtilities.shared.showAlert(message:NSLocalizedString("Please choose Image", comment: ""), isSuccess:.error)
        } else {
            self.openPhotoFilter()
        }
    }
    
    
    private func getThumbnailImage(forUrl url: URL) -> UIImage? {
        let asset: AVAsset = AVAsset(url: url)
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        do {
            let thumbnailImage = try imageGenerator.copyCGImage(at: CMTimeMake(value: 1, timescale: 60), actualTime: nil)
            return UIImage(cgImage: thumbnailImage)
        } catch let error {
            print(error)
        }
        return nil
    }
    
    private func openPhotoFilter() {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "FilterPhotoVC") as? FilterPhotoVC else {
            return
        }
        vc.callBack = { [weak self] filteredImg in
            self?.postImgVw.image = filteredImg
        }
        vc.baseImage = self.postImgVw.image
        vc.originalImage = self.orignalImage
        vc.modalPresentationStyle = .overFullScreen
        self.navigationController?.present(vc, animated: false)
    }
    
    
}

extension PostViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate, CropperViewControllerDelegate {
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        self.picker.dismiss(animated: true, completion: nil)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        DispatchQueue.main.async {
            self.picker.delegate = nil
            self.picker.dismiss(animated: false) { [weak self] in
                guard let self = self else { return }
                if let image = info[.originalImage] as? UIImage {
                    let cropper = CropperViewController(originalImage: image)
                    cropper.delegate = self
                    self.present(cropper, animated: false, completion: nil)
                } else if let image = info[.originalImage] as? UIImage {
                    let cropper = CropperViewController(originalImage: image)
                    cropper.delegate = self
                    self.present(cropper, animated: false, completion: nil)
                } else {
                    if let media =  info[UIImagePickerController.InfoKey.mediaURL] as? URL {
                        self.videoURL = media
                        self.mediatype = 2
                        //self.postIVM.contentMode = .scaleToFill
                        self.filteBtn.isHidden = true
                        self.videoBtn.isHidden = true
                        self.stackView.isHidden = false
                        self.postImgVw.image = self.getThumbnailImage(forUrl:media)
                    }
                }
            }
        }
    }
    
    func cropperDidConfirm(_ cropper: CropperViewController, state: CropperState?) {
        cropper.dismiss(animated: false) { [weak self] in
            guard let self = self else { return }
            if let state = state,
               let cropped = cropper.originalImage.cropped(withCropperState: state) {
                let image = UIImage(data: cropped.toData()) ?? cropped
                self.stackView.isHidden = false
                self.videoBtn.isHidden = true
                //self.postImgVw.contentMode = .scaleAspectFit
                self.postImgVw.image = image
                self.mediatype = 1
                self.orignalImage = image
                self.filteBtn.isHidden = false
                self.openPhotoFilter()
            }
        }
    }
    
    func cropperDidCancel(_ cropper: CropperViewController) {
        cropper.dismiss(animated: true)
    }
    
}
