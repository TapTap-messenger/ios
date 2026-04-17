//
//  UploadQRVC.swift
//  TapTap
//
//  Created by cqlm2 on 10/07/24.
//

import UIKit
import Foundation
import AVFoundation

class UploadQRVC: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate  {
    
    @IBOutlet weak var btnScan: UIButton!
    @IBOutlet weak var imgVw: UIImageView!
    @IBOutlet weak var qrTitleLbl: UILabel!
    @IBOutlet weak var scanView: UIView!
    @IBOutlet weak var uniqueNoVw: UIView!
    @IBOutlet weak var uniqueNoTF: UITextField!
    @IBOutlet weak var btnEnter: UIButton!
    
    let viewModel = AuthViewModel()
    let themeYellow = AppColors.yellowNew.value
    let themeText = AppColors.textColor.value
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // setupCamera()
        if accessibilityHint == "QR" {
            btnEnter.isHidden = true
            btnScan.isHidden = false
            scanView.isHidden = false
            uniqueNoVw.isHidden = true
            qrTitleLbl.setColoredText(fullText: NSLocalizedString("Upload the QR code to access the system.", comment: ""), coloredParts: [(NSLocalizedString("Upload", comment: ""),themeYellow),(NSLocalizedString("the QR code to access the system.", comment: ""),themeText)])
            
        } else {
            btnEnter.isHidden = false
            btnScan.isHidden = true
            scanView.isHidden = true
            uniqueNoVw.isHidden = false
            qrTitleLbl.setColoredText(fullText: NSLocalizedString("Enter your private key to access the system.", comment: ""), coloredParts: [(NSLocalizedString("Enter", comment: ""),themeYellow),(NSLocalizedString("your private key to access the system.", comment: ""),themeText)])
        }
        
    }
    
    @IBAction func btnBackAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnEnterAction(_ sender: UIButton) {
        if uniqueNoTF.text?.trimmingCharacters(in: .whitespaces).isEmpty == true {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter your private key", comment: ""))
        } else {
            self.viewModel.anonymouslyLoginApi(uniqueId: uniqueNoTF.text?.trimmingCharacters(in: .whitespaces) ?? "") {
                selectType = Store.userDetails?.role == 1 ? "personal" : "seller"
                if let email = Store.userDetails?.email ,email != "" {
                    Store.autoLogin = true
                    let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
                    let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
                    redViewController.selectedIndex = 1
                    explorePopup = Store.userDetails?.role == 1 ? false : true
                    let nav = UINavigationController.init(rootViewController: redViewController)
                    nav.isNavigationBarHidden = true
                    let transition = CATransition()
                    transition.duration = 0.5
                    transition.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)
                    transition.type = CATransitionType.push
                    transition.subtype = CATransitionSubtype.fromTop
                    UIApplication.shared.windows.first?.layer.add(transition, forKey: kCATransition)
                    UIApplication.shared.windows.first?.rootViewController = nav
                } else {
                    let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                    guard let vc = storyBoard.instantiateViewController(withIdentifier: "AnonymouslySetupVC") as? AnonymouslySetupVC else { return }
                    self.navigationController?.pushViewController(vc, animated: true)
                }
            }
        }
    }
    
    @IBAction func btnScanAction(_ sender: UIButton) {
        imagePickerClass(false, false, true).showPicker(self) { image, type, url, mediaType,duration in
            self.imgVw.image = image
            guard let qrcodeImg = self.imgVw.image, let detector: CIDetector = CIDetector(ofType: CIDetectorTypeQRCode, context: nil, options: [CIDetectorAccuracy:CIDetectorAccuracyHigh]), let ciImage: CIImage = CIImage(image:qrcodeImg), let features = detector.features(in: ciImage) as? [CIQRCodeFeature]
            else {
                self.imgVw.image = UIImage(named: "Group 492")
                CommonUtilities.shared.showAlert(message: NSLocalizedString("Something went wrong", comment: ""))
                print("Something went wrong")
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
                self.imgVw.image = UIImage(named: "Group 492")
            } else {
                print("message: \(qrCodeLink)")
                self.viewModel.anonymouslyLoginApi(uniqueId: qrCodeLink) {
                    selectType = Store.userDetails?.role == 1 ? "personal" : "seller"
                    if let email = Store.userDetails?.email ,email != "" {
                        Store.autoLogin = true
                        let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
                        let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
                        redViewController.selectedIndex = 1
                        explorePopup = Store.userDetails?.role == 1 ? false : true
                        let nav = UINavigationController.init(rootViewController: redViewController)
                        nav.isNavigationBarHidden = true
                        let transition = CATransition()
                        transition.duration = 0.5
                        transition.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)
                        transition.type = CATransitionType.push
                        transition.subtype = CATransitionSubtype.fromTop
                        UIApplication.shared.windows.first?.layer.add(transition, forKey: kCATransition)
                        UIApplication.shared.windows.first?.rootViewController = nav
                    } else {
                        let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                        guard let vc = storyBoard.instantiateViewController(withIdentifier: "AnonymouslySetupVC") as? AnonymouslySetupVC else { return }
                        self.navigationController?.pushViewController(vc, animated: true)
                    }
                }
            }
        }
    }
}

//extension UploadQRVC: AVCaptureMetadataOutputObjectsDelegate {
//    
//    func metadataOutput(_ output: AVCaptureMetadataOutput,
//                        didOutput metadataObjects: [AVMetadataObject],
//                        from connection: AVCaptureConnection) {
//        
//        guard let metadataObject = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
//              metadataObject.type == .qr,
//              let stringValue = metadataObject.stringValue else { return }
//        
//        print(stringValue)
//    }
//}


//extension UploadQRVC {
//    
//    func showAlert() {
//        let alert = UIAlertController(title: NSLocalizedString("Scanning is not supported", comment: ""),
//                                      message: NSLocalizedString("Your device does not support scanning a code from an item. Please use a device with a camera.", comment: ""),
//                                      preferredStyle: .alert)
//        alert.addAction(UIAlertAction(title: "OK",
//                                      style: .default))
//        present(alert, animated: true)
//    }
//    
//    
//    func setupCamera() {
//        guard let device = AVCaptureDevice.default(for: .video) else { return }
//        let session = AVCaptureSession()
//        do {
//            let input = try AVCaptureDeviceInput(device: device)
//            let output = AVCaptureMetadataOutput()
//            output.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
//            session.addInput(input)
//            session.addOutput(output)
//            output.metadataObjectTypes = [.qr]
//            let previewLayer = AVCaptureVideoPreviewLayer(session: session)
//            previewLayer.videoGravity = .resizeAspectFill
//            previewLayer.frame = qrScannerView.bounds
//            qrScannerView.layer.addSublayer(previewLayer)
//            session.startRunning()
//        } catch {
//            
//            showAlert()
//            print(error)
//        }
//    }
// 
//    
//}

