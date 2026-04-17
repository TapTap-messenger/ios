//
//  ImagePickerClass.swift
//  TapTap
//
//  Created by CQL on 22/08/23.
//

import Foundation
import UIKit
import MediaPlayer
import Photos
import MobileCoreServices
import AVFoundation
import QCropper

class imagePickerClass: NSObject {
    
    //MARK: - variables
    var isShowingVideoGallery: Bool = false
    var isAudio = false
    var imagePicker = UIImagePickerController()
    var pickedImage:((UIImage,String,URL,Int,Int) -> ())?
    var viewController: UIViewController?
    var mediaPicker = MPMediaPickerController(mediaTypes: .any)
    var mediaType : Int?
    var videoDuration = 60
    var alert = UIAlertController(title: NSLocalizedString("Select Source", comment: ""), message: nil, preferredStyle: .actionSheet)
    
    
    init(_ isShowingVideoGallery:Bool,_ isAudio:Bool, _ isShowGallery:Bool) {
        super.init()
        self.isShowingVideoGallery = isShowingVideoGallery
        self.isAudio = isAudio
        let openCamera = UIAlertAction(title: NSLocalizedString("Camera", comment: ""), style: UIAlertAction.Style.default) { (data) in
            self.openCamera()
        }
        
        let openGalary = UIAlertAction(title: NSLocalizedString("Gallery", comment: ""), style: .default) { (data) in
            self.openGallery()
        }
        
        let openVideoGalary = UIAlertAction(title: NSLocalizedString("Video Gallery", comment: ""), style: .default) { (data) in
            self.openVideoGallery()
        }
        
        let openAudio = UIAlertAction(title: NSLocalizedString("Pick Audio", comment: ""), style: .default) { (data) in
            self.openAudio()
        }
        
        let cancelBtn = UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel, handler: nil)
        
        
        [openCamera,openGalary,openVideoGalary,openAudio,cancelBtn].forEach({$0.setValue(UIColor.white, forKey: "titleTextColor")})
        alert.addAction(openCamera)
        if isShowGallery{
            alert.addAction(openGalary)
        }
        
        if isShowingVideoGallery{
            alert.addAction(openVideoGalary)
        }
        if isAudio {
            alert.addAction(openAudio)
        }
        alert.addAction(cancelBtn)
        
    }
    
    //MARK: - image Picker
    func showPicker(_ viewController: UIViewController,videoDuration: Int = 60,callback: @escaping ((UIImage,String,URL,Int,Int) -> ())) {
        
        self.viewController = viewController
        mediaPicker.delegate = self
        imagePicker.delegate = self
        self.videoDuration = videoDuration
        alert.view.tintColor = .black
        pickedImage = callback
        alert.popoverPresentationController?.sourceView = self.viewController!.view
        viewController.present(alert, animated: true, completion: nil)
        
    }
    
    //MARK: - Audio Pick
    func openAudio(){
        mediaPicker.allowsPickingMultipleItems = true
        mediaPicker.showsCloudItems = true
        mediaPicker.prompt = "Please pick a audio"
        mediaPicker.loadView()
        mediaPicker.modalPresentationStyle = .overCurrentContext
        self.viewController?.present(mediaPicker, animated: true, completion: nil)
    }
    
    
    //MARK: - Images Picker From Gallery
    func openGallery(){
        if UIImagePickerController.isSourceTypeAvailable(.savedPhotosAlbum){
            imagePicker.sourceType = .photoLibrary
            imagePicker.allowsEditing = false
            mediaType = 1
            imagePicker.modalPresentationStyle = .overCurrentContext
            self.viewController?.present(imagePicker, animated: true, completion: nil)
            
        } else {
            let alert = UIAlertController()
            alert.title = "You don't have gallary"
            let okAction = UIAlertAction(title: "Ok", style: .cancel, handler: nil)
            alert.addAction(okAction)
            alert.modalPresentationStyle = .overCurrentContext
            self.viewController?.present(alert, animated: true, completion: nil)
        }
        
    }
    
    
    //MARK: - Images Picker From Gallery
    func openVideoGallery() {
        if UIImagePickerController.isSourceTypeAvailable(.savedPhotosAlbum){
            imagePicker.sourceType = .savedPhotosAlbum
            imagePicker.mediaTypes = [UTType.movie.identifier, UTType.video.identifier] //["public.movie"]
            imagePicker.videoMaximumDuration = TimeInterval(floatLiteral: Double(self.videoDuration))
            imagePicker.allowsEditing = true
            imagePicker.videoQuality = .typeMedium
            imagePicker.modalPresentationStyle = .overCurrentContext
            self.viewController?.present(imagePicker, animated: true, completion: nil)
            mediaType = 2
        } else {
            let alert = UIAlertController()
            alert.title = "You don't have gallary"
            let okAction = UIAlertAction(title: "Ok", style: .cancel, handler: nil)
            alert.addAction(okAction)
            self.viewController?.present(alert, animated: true, completion: nil)
        }
        
    }
    //MARK: - Images Picker From Camera
    func openCamera() {
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            imagePicker.sourceType = .camera
            imagePicker.allowsEditing = false
            
            if isShowingVideoGallery {
                imagePicker.mediaTypes = ["public.image", "public.movie"]
                imagePicker.videoMaximumDuration = TimeInterval(floatLiteral: Double(self.videoDuration))
                imagePicker.videoQuality = .typeMedium
            } else {
                imagePicker.mediaTypes = ["public.image"]
            }
            
            // for video
            imagePicker.modalPresentationStyle = .overCurrentContext
            self.viewController?.present(imagePicker, animated: true, completion: nil)
        } else {
            let alert = UIAlertController()
            alert.title = "You don't have camera"
            let okAction = UIAlertAction(title: "Ok", style: .cancel, handler: nil)
            alert.addAction(okAction)
            alert.modalPresentationStyle = .overCurrentContext
            self.viewController?.present(alert, animated: true, completion: nil)
        }
    }
    
    
    //MARK: - Generate Thumanal From Url
    func thumbnailForVideo(url: URL) -> UIImage? {
        let asset = AVAsset(url: url)
        let assetImageGenerator = AVAssetImageGenerator(asset: asset)
        assetImageGenerator.appliesPreferredTrackTransform = true
        
        var time = asset.duration
        time.value = min(time.value, 1)
        
        do {
            let imageRef = try assetImageGenerator.copyCGImage(at: time, actualTime: nil)
            let thumbnail = UIImage(cgImage: imageRef)
            let fixedThumbnail = UIImage(data: thumbnail.toData()) ?? thumbnail
            return fixedThumbnail
        } catch {
            print("failed to create thumbnail")
            return nil
        }
    }
    
    func durationForVideo(url: URL) -> Double {
        let asset = AVURLAsset(url: url)
        let durationInSeconds = CMTimeGetSeconds(asset.duration)
        return durationInSeconds
    }
    
}


extension imagePickerClass: MPMediaPickerControllerDelegate,UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    //MARK: - UIImagePicker Delegate Method
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        picker.dismiss(animated: false) { [self] in
            if let img = info[.editedImage] as? UIImage {
                
                let cropper = CropperViewController(originalImage: img)
                cropper.delegate = self
                cropper.modalPresentationStyle = .overCurrentContext
                self.viewController?.present(cropper, animated: false, completion: nil)
                
            }
            else if let image = info[.originalImage] as? UIImage {
                let cropper = CropperViewController(originalImage: image)
                cropper.delegate = self
                cropper.modalPresentationStyle = .overCurrentContext
                self.viewController?.present(cropper, animated: false, completion: nil)
                
            } else if let url = info[.mediaURL] as? URL {
                
                if let image = self.thumbnailForVideo(url: url) {
                    DispatchQueue.global(qos: .userInitiated).async {
                        let duration = self.durationForVideo(url: url)
                        
                        if duration <= Double(self.videoDuration) {
                            self.pickedImage?(image, "video", url, self.mediaType ?? 0,Int(duration))
                        } else {
                            let alertMsg = self.videoDuration == 60 ? RegexMessage.invalidVideoDuration.rawValue : RegexMessage.invalidVideoDuration30.rawValue
                            CommonUtilities.shared.showAlert(message: NSLocalizedString(alertMsg, comment: ""))
                            
                        }
                    }
                }
            }
        }
    }
    
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
    
    
    //MARK: - MPMediaPicker Controller Delegate Method
    func mediaPicker(_ mediaPicker: MPMediaPickerController, didPickMediaItems mediaItemCollection: MPMediaItemCollection) {
        self.viewController?.dismiss(animated: true, completion: nil)
    }
}

extension imagePickerClass : CropperViewControllerDelegate {
    func cropperDidConfirm(_ cropper: CropperViewController, state: CropperState?) {
        cropper.dismiss(animated: true) { [weak self] in
            guard let self = self else { return }
            if let state = state,
               let image = cropper.originalImage.cropped(withCropperState: state) {
                let fixedCropped = UIImage(data: image.toData()) ?? image
                self.pickedImage?(fixedCropped, "image", URL(fileURLWithPath: ""), self.mediaType ?? 0,0)
            }
        }
        
    }
    
    func cropperDidCancel(_ cropper: CropperViewController) {
        cropper.dismiss(animated: true)
    }
    
}
