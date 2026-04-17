//
//  AnonymouslyQRPopupVC.swift
//  TapTap
//
//  Created by cqlm2 on 20/03/26.
//

import UIKit
import CoreImage
import Photos

class AnonymouslyQRPopupVC: UIViewController {
    
    @IBOutlet weak var qrCodeImgVw: UIImageView!
    var callBack: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let uniqueId = Store.userDetails?.uniqueId,
           let username = Store.userDetails?.username,
           let qrCode = generateQRCode(from: uniqueId) {
            
            if let icon = UIImage(named: "Logo - Oficial"),
               let qrWithIcon = addIconToQRCode(qrCode: qrCode, icon: icon),
               let finalImage = addUsernameBelowQRCode(qrImage: qrWithIcon, username: username) {
                
                qrCodeImgVw.image = finalImage
            }
        }
        
    }
    
    @IBAction func btnDwnldAction(_ sender: UIButton) {
        guard let qrImage = qrCodeImgVw.image else { return }
        saveImageToAlbum(image: qrImage, albumName: appName)
    }
}


extension AnonymouslyQRPopupVC {
    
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
                
                let ac = UIAlertController(title: NSLocalizedString("Saved!", comment: ""), message: NSLocalizedString("QR image has been saved to your photos.", comment: ""), preferredStyle: .alert)
                ac.addAction(UIAlertAction(title: "OK", style: .default,handler: { okTapped in
                    self.dismiss(animated: true) {
                        self.callBack?()
                    }
                }))
                self.present(ac, animated: true)
                
            }
        }
    }
    
    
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
    
    
    func addUsernameBelowQRCode(qrImage: UIImage, username: String) -> UIImage? {
        
        let qrSize = qrImage.size
        let textHeight: CGFloat = 40
        let padding: CGFloat = 10
        
        let finalSize = CGSize(width: qrSize.width, height: qrSize.height + textHeight + padding)
        
        UIGraphicsBeginImageContextWithOptions(finalSize, false, UIScreen.main.scale)
        
        UIColor.white.setFill()
        UIRectFill(CGRect(origin: .zero, size: finalSize))
        
        // Draw QR
        qrImage.draw(in: CGRect(x: 0, y: 0, width: qrSize.width, height: qrSize.height))
        
        // Prepare text style
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center
        
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 18),
            .foregroundColor: UIColor.black,
            .paragraphStyle: paragraphStyle
        ]
        
        
        let maxLength = 20
        let trimmedName = username.count > maxLength
            ? String(username.prefix(maxLength)) + "..."
            : username
        
        let displayName = username.isEmpty ? "N/A" : trimmedName
        
        // Draw username text
        let textRect = CGRect(
            x: 0,
            y: qrSize.height + padding,
            width: qrSize.width,
            height: textHeight
        )
        
        displayName.draw(in: textRect, withAttributes: attributes)
        
        let finalImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return finalImage
    }
    
}
