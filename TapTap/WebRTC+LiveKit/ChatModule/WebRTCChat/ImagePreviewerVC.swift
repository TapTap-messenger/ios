//
//  ImagePreviewerVC.swift
//  TapTap
//
//  Created by cqlm2 on 11/02/26.
//

import UIKit
import Kingfisher
import Photos

class ImagePreviewerVC: UIViewController {
    
    @IBOutlet weak var scroolVw: UIScrollView!
    @IBOutlet weak var imgVw: UIImageView!
    
    var image: UIImage?
    var imageUrl: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupScrollView()
        loadImage()
        addPanGesture()
    }
    
    @IBAction func btnDismissAction(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnShareAction(_ sender: UIButton) {
        guard let image = imgVw.image else { return }
        let vc = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        present(vc, animated: true)
    }
    
    @IBAction func btnDwnldAction(_ sender: UIButton) {
        guard let image = imgVw.image else { return }
        self.saveImageToAlbum(image: image, albumName: appName)
    }
    
}

extension ImagePreviewerVC {
    
    private func setupScrollView() {
        scroolVw.delegate = self
        scroolVw.minimumZoomScale = 1.0
        scroolVw.maximumZoomScale = 4.0
        scroolVw.zoomScale = 1.0
    }
    
    private func loadImage() {
        if let img = image {
            imgVw.image = img
        } else if let urlStr = imageUrl?.replacingOccurrences(of: " ", with: "%20"), let url = URL(string: urlStr) {
            
            imgVw.kf.indicatorType = .activity
            imgVw.kf.setImage(with: url, placeholder: UIImage(named: "placeholder (1)"), options: [.transition(.fade(1)),.cacheOriginalImage])
        }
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
        let collection = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .any, options: fetchOptions)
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
                print(error?.localizedDescription ?? "")
                return
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                CommonUtilities.shared.showAlert(message: "Saved to \(albumName)")
                
            }
        }
    }
    
  
    private func addPanGesture() {
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        panGesture.delegate = self
        view.addGestureRecognizer(panGesture)
    }
    
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: view)
        let velocity = gesture.velocity(in: view)
        
        switch gesture.state {
        case .changed:
            // Move view with finger
            view.transform = CGAffineTransform(
                translationX: translation.x,
                y: translation.y
            )
            
            // Fade background while dragging
            let progress = min(1, abs(translation.y) / 200)
            view.backgroundColor = UIColor.black.withAlphaComponent(1 - progress)
            
        case .ended, .cancelled:
            let shouldDismiss =
            abs(translation.x) > 120 ||
            abs(translation.y) > 120 ||
            abs(velocity.x) > 800 ||
            abs(velocity.y) > 800
            
            if shouldDismiss {
                dismiss(animated: true)
            } else {
                // Snap back
                UIView.animate(withDuration: 0.25) {
                    self.view.transform = .identity
                    self.view.backgroundColor = .black
                }
            }
            
        default:
            break
        }
    }
    
}

extension ImagePreviewerVC: UIScrollViewDelegate, UIGestureRecognizerDelegate {
    
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return imgVw
    }
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
    
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return scroolVw.zoomScale == 1.0
    }
    
    
}
