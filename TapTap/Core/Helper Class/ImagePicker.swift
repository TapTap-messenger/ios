//
//  ImagePicker.swift
//  Nexever
//
//  Created by apple on 29/05/21.
//

import Foundation
import UIKit
import QCropper

class ImagePicker: NSObject, UIImagePickerControllerDelegate,UINavigationControllerDelegate {
    
    var picker = UIImagePickerController()
    var alert = UIAlertController(title: "Choose Image", message: nil, preferredStyle:  .actionSheet )
    var viewController: UIViewController?
    var pickImageCallback : ((UIImage) -> ())?
    
    override init() {
        super.init()
    }
    
    func pickImage(_ viewController: UIViewController, _ callback: @escaping ((UIImage) -> ())) {
        pickImageCallback = callback;
        self.viewController = viewController;
        
        let cameraAction = UIAlertAction(title: NSLocalizedString("Camera", comment: ""), style: .default){
            UIAlertAction in
            self.openCamera()
        }
        let galleryAction = UIAlertAction(title: NSLocalizedString("Gallery", comment: ""), style: .default){
            UIAlertAction in
            self.openGallery()
        }
        let cancelAction = UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel){
            UIAlertAction in
        }
        cameraAction.setValue(UIColor.white, forKey: "titleTextColor")
        galleryAction.setValue(UIColor.white, forKey: "titleTextColor")
        cancelAction.setValue(UIColor.white, forKey: "titleTextColor")
        
        // Add the actions
        //  picker.delegate = self
        alert.addAction(cameraAction)
        alert.addAction(galleryAction)
        alert.addAction(cancelAction)
        
        
        alert.popoverPresentationController?.sourceView = self.viewController!.view
        viewController.present(alert, animated: true, completion: nil)
    }
    
    func openCamera() {
        if picker.presentingViewController == nil { // Check if not already presented
            alert.dismiss(animated: true, completion: nil)
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                picker.sourceType = .camera
                picker.delegate = self
                self.viewController!.present(picker, animated: true, completion: nil)
            } else {
                // Handle the case where the camera is not available
            }
        }
    }
    
    func openGallery() {
        if picker.presentingViewController == nil { 
            alert.dismiss(animated: true, completion: nil)
            picker.sourceType = .photoLibrary
            picker.delegate = self
            self.viewController!.present(picker, animated: true, completion: nil)
        }
    }
    
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
    
        DispatchQueue.main.async {
            picker.delegate = nil
            picker.dismiss(animated: false) { [weak self] in
                guard let self = self else { return }
                if let img = info[.editedImage] as? UIImage {
                    let cropper = CropperViewController(originalImage: img)
                    cropper.delegate = self
                    self.viewController?.present(cropper, animated: false, completion: nil)
                } else if let image = info[.originalImage] as? UIImage {
                    let cropper = CropperViewController(originalImage: image)
                    cropper.delegate = self
                    self.viewController?.present(cropper, animated: false, completion: nil)
                }
            }
        }
    }
}

extension ImagePicker : CropperViewControllerDelegate {
    func cropperDidConfirm(_ cropper: CropperViewController, state: CropperState?) {
        
        cropper.dismiss(animated: true) { [weak self] in
            guard let self = self else { return }
            if let state = state,
               let image = cropper.originalImage.cropped(withCropperState: state) {
                let fixedCropped = UIImage(data: image.toData()) ?? image
                self.pickImageCallback?(fixedCropped)
            }
        }
        
    }
    
    func cropperDidCancel(_ cropper: CropperViewController) {
        cropper.dismiss(animated: true)
    }
    
}


