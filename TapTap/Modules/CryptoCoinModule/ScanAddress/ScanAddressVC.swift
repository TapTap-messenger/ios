//
//  ScanAddressVC.swift
//  TapTap
//
//  Created by cqlm2 on 14/04/25.
//

import UIKit
import MercariQRScanner
import AVFoundation

enum AddressScanType {
    case camera
    case gallery
}

class ScanAddressVC: UIViewController {
    
    @IBOutlet weak var scanVw: QRScannerView!
    @IBOutlet weak var resultVw: UIView!
    @IBOutlet weak var resultLbl: UILabel!
    @IBOutlet weak var scanImgVw: UIImageView!
    
    var callBack: ((String)->())?
    var scanType : AddressScanType = .camera
    var imagePicker = UIImagePickerController()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if scanType == .camera {
            scanImgVw.isHidden = true
            setupQRScanner()
        } else {
            scanVw.layer.borderWidth = 0
            scanImgVw.isHidden = false
            imagePicker.delegate = self
            showGalleryOption()
        }
        
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnReScan(_ sender: UIButton) {
        self.resultVw.isHidden = true
        self.resultLbl.text = ""
        if scanType == .camera {
            scanVw.rescan()
        } else {
            showGalleryOption()
        }
        
    }
    
    @IBAction func btnContinue(_ sender: UIButton) {
        guard let result = self.resultLbl.text , result != "" else { return }
        self.callBack?(result)
        self.navigationController?.popViewController(animated: true)
    }
    
}

extension ScanAddressVC {
    
    //MARK: Show gallery
    private func showGalleryOption(){
        
        if UIImagePickerController.isSourceTypeAvailable(.savedPhotosAlbum){
            imagePicker.sourceType = .photoLibrary
            imagePicker.allowsEditing = true
            self.present(imagePicker, animated: true, completion: nil)
        } else {
            let alert = UIAlertController()
            alert.title = "You don't have gallary"
            let okAction = UIAlertAction(title: "Ok", style: .cancel, handler: nil)
            alert.addAction(okAction)
            self.present(alert, animated: true, completion: nil)
        }

    }
    
    //MARK: Manage QR pick from gallery
    private func manageQRFromGallery(image: UIImage){
        self.scanImgVw.image = image
        guard let qrcodeImg = self.scanImgVw.image, let detector: CIDetector = CIDetector(ofType: CIDetectorTypeQRCode, context: nil, options: [CIDetectorAccuracy:CIDetectorAccuracyHigh]), let ciImage: CIImage = CIImage(image:qrcodeImg), let features = detector.features(in: ciImage) as? [CIQRCodeFeature]
        else {
            self.scanImgVw.image = UIImage(named: "Group 492")
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Something went wrong", comment: ""))
            print("Something went wrong")
            self.resultVw.isHidden = true
            self.resultLbl.text = ""
            return
        }
        var qrCodeLink = ""
        features.forEach { feature in
            if let messageString = feature.messageString {
                qrCodeLink += messageString
            }
        }
        
        if qrCodeLink.isEmpty {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Invalid QR code", comment: ""))
            print("qrCodeLink is empty!")
            self.scanImgVw.image = UIImage(named: "Group 492")
            self.resultVw.isHidden = true
            self.resultLbl.text = ""
        } else {
            print("message: \(qrCodeLink)")
            self.resultVw.isHidden = false
            self.resultLbl.text = qrCodeLink
        }
        
    }
    
    //MARK: Show Alert for Camera Permission
    private func showAlert() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            let alert = UIAlertController(title: "Error", message: "Camera is required to use in this feature", preferredStyle: .alert)
            alert.addAction(.init(title: "OK", style: .default))
            self?.present(alert, animated: true)
        }
    }
    
    //MARK: Check Camera Permission
    private func setupQRScanner() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            setupQRScannerView()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted {
                    DispatchQueue.main.async { [weak self] in
                        self?.setupQRScannerView()
                    }
                }
            }
        default:
            showAlert()
        }
    }
    
    //MARK: Setup Mercury Scanner
    private func setupQRScannerView() {
        scanVw.configure(delegate: self, input: .init(isBlurEffectEnabled: true))
        scanVw.startRunning()
    }
}

//MARK: ScanQR from Camera
extension ScanAddressVC: QRScannerViewDelegate {
    func qrScannerView(_ qrScannerView: QRScannerView, didFailure error: QRScannerError) {
        print(error)
        self.resultVw.isHidden = false
    }

    func qrScannerView(_ qrScannerView: QRScannerView, didSuccess code: String) {
        print("QRScannerView didSuccess",code)
        self.resultVw.isHidden = false
        self.resultLbl.text = code
    }
}

//MARK: ScanQR from Gallery
extension ScanAddressVC : UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        picker.dismiss(animated: true) { [weak self ] in
            guard let self = self else { return }
            if let editedImage = info[.editedImage] as? UIImage {
               
                self.manageQRFromGallery(image: editedImage)
            }
            else if let originalImage = info[.originalImage] as? UIImage {
                self.manageQRFromGallery(image: originalImage)
            }
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }

}
