//
//  AnonymouslyQRCodeVC.swift
//  TapTap
//
//  Created by cqlm2 on 05/07/24.
//

import UIKit
import CoreImage
import Photos

class AnonymouslyQRCodeVC: UIViewController {
    
    @IBOutlet weak var qrCodeImgVw: UIImageView!
    @IBOutlet weak var btnEnter: UIButton!
    @IBOutlet weak var btnDwnldQR: UIButton!
    var isQRDownloaded = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let qrCode = generateQRCode(from: Store.userDetails?.uniqueId ?? "") {
            if let icon = UIImage(named: "Logo - Oficial") {
                if let finalImage = addIconToQRCode(qrCode: qrCode, icon: icon) {
                    qrCodeImgVw.image = finalImage
                }
            }
        }
    }
    
    @IBAction func btnBackAction(_ sender: UIButton){
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnEnterAction(_ sender: UIButton) {
       // if !isQRDownloaded {
        //
         //   guard let qrImage = qrCodeImgVw.image else { return }
        //    saveImageToAlbum(image: qrImage, albumName: appName)
            
       // } else {
            
            let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "AnonymouslySetupVC") as? AnonymouslySetupVC else { return }
            self.navigationController?.pushViewController(vc, animated: true)
     //   }
    }
    
    @IBAction func btnDwnldQRAction(_ sender: UIButton) {
        guard let qrImage = qrCodeImgVw.image else { return }
        saveImageToAlbum(image: qrImage, albumName: appName)
    }
    
    private func saveImageToAlbum(image: UIImage, albumName: String) {
        
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)

        guard status == .authorized || status == .limited else {
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { newStatus in
                DispatchQueue.main.async {
                    if newStatus == .authorized || newStatus == .limited {
                        self.saveImageToAlbum(image: image, albumName: albumName)
                    } else {
                        self.showPhotoPermissionAlert()
                    }
                }
            }
            return
        }
        
        var album: PHAssetCollection?
    
        // Fetch existing album
        let fetchOptions = PHFetchOptions()
        fetchOptions.predicate = NSPredicate(format: "title = %@", albumName)
        let collection = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .albumRegular, options: fetchOptions)
        album = collection.firstObject
        
        // Create album if not exists
        if album == nil {
            PHPhotoLibrary.shared().performChanges({
                PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: albumName)
            }) { _, _ in
                DispatchQueue.main.async {
                    self.saveImageToAlbum(image: image, albumName: albumName)
                }
            }
            return
        }
        
        // Save image
        PHPhotoLibrary.shared().performChanges({
            let assetRequest = PHAssetChangeRequest.creationRequestForAsset(from: image)
            if let albumChangeRequest = PHAssetCollectionChangeRequest(for: album!),
               let assetPlaceholder = assetRequest.placeholderForCreatedAsset {
                albumChangeRequest.addAssets([assetPlaceholder] as NSArray)
            }
        }) { success, error in
            guard success else {
                DispatchQueue.main.async {
                    let ac = UIAlertController(title: NSLocalizedString("Save error", comment: ""), message: error?.localizedDescription, preferredStyle: .alert)
                    ac.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(ac, animated: true)
                }
                return
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                self.isQRDownloaded = true
                let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
                guard let vc = storyBoard.instantiateViewController(withIdentifier: "AnonymouslySetupVC") as? AnonymouslySetupVC else { return }
                self.navigationController?.pushViewController(vc, animated: true)
                
                let ac = UIAlertController(title: NSLocalizedString("Saved!", comment: ""), message: NSLocalizedString("QR image has been saved to your photos.", comment: ""), preferredStyle: .alert)
                ac.addAction(UIAlertAction(title: "OK", style: .default))
                self.present(ac, animated: true)
                
            }
        }
    }
   
}


extension AnonymouslyQRCodeVC {
    
    func generateQRCode(from string: String) -> UIImage? {
        let data = string.data(using: String.Encoding.ascii)
        
        if let filter = CIFilter(name: "CIQRCodeGenerator") {
            filter.setValue(data, forKey: "inputMessage")
            let transform = CGAffineTransform(scaleX: 10, y: 10)
            if let output = filter.outputImage?.transformed(by: transform) {
                return UIImage(ciImage: output)
            }
        }
        
        return nil
    }
    
    func addIconToQRCode(qrCode: UIImage, icon: UIImage) -> UIImage? {
        let size = qrCode.size
        let scale = UIScreen.main.scale 
        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        qrCode.draw(in: CGRect(origin: .zero, size: size))
        let iconSize = CGSize(width: 52, height: 65)
        let iconOrigin = CGPoint(x: (size.width - iconSize.width) / 2, y: (size.height - iconSize.height) / 2)
        icon.draw(in: CGRect(origin: iconOrigin, size: iconSize))
        let finalImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return finalImage
    }

    
}
