//
//  MediaCustomProductVC.swift
//  TapTap
//
//  Created by cql136 on 02/08/22.
//

import UIKit
import PhotosUI
import MobileCoreServices
import SDWebImage
import MBProgressHUD

struct ProductMediaModel{
    var id: Int
    var image: UIImage
    var isFromApi: Bool
}

class MediaCustomProductVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var imageP: DesignableImage!
    @IBOutlet weak var collVw: UICollectionView!
    //MARK: - VARIABLES
    //var imgArr = [UIImage]()
    var imgModel = [ProductMediaModel]()
    var callBack : (()->())?
    var isUploaded = false
    var productBody : GetProductListingModelBody?
   lazy var viewModel = ProductDetailsOrListViewModel()
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        showPreFilledData()
    }
    
    //MARK: - ACTION
    @IBAction func btnImagePicker(_ sender: Any) {
        ImagePicker().pickImage(self) { (image) in
            self.isUploaded = true
            self.imageP.image = image
        }
    }
    
    @IBAction func nextBtn(_ sender: Any) {
        
        if validateMediaCustomProduct() {
            AddProductSingleTon.shared.mediaComplete = true
            AddProductSingleTon.shared.image = self.imageP.image
            AddProductSingleTon.shared.multiImages = self.imgModel
            self.callBack?()
        }
    }
    
    
    
    // MARK: - FUNCTION PHP PICKER
        func openPHPicker() {
            if #available(iOS 14.0, *) {
                var phPickerConfig = PHPickerConfiguration(photoLibrary: .shared())
                phPickerConfig.selectionLimit = 9
                phPickerConfig.filter = PHPickerFilter.any(of: [.images, .livePhotos])
                let phPickerVC = PHPickerViewController(configuration: phPickerConfig)
                phPickerVC.delegate = self
                present(phPickerVC, animated: true)
            } else {
                // Fallback on earlier versions
            }
        }
    
    // MARK: - FUNCTION
    
    func showPreFilledData() {
        if let productBody {
            loadImages()
        }else {
            self.imageP.image = AddProductSingleTon.shared.image
            self.imgModel = AddProductSingleTon.shared.multiImages ?? []
            self.collVw.reloadData()
            if AddProductSingleTon.shared.multiImages?.count != 0 {
                self.isUploaded = true
            }
        }
       
    }
    
    func loadImages() {
        MBProgressHUD.showAdded(to: self.view, animated: true)
        DispatchQueue.global(qos: .userInitiated).async {
            let group = DispatchGroup()
            var downloadedImages: [UIImage] = []
            for i in 0..<(self.productBody?.productImages?.count ?? 0) {
                group.enter()
                SDWebImageDownloader.shared.downloadImage(with: URL(string: (self.productBody?.productImages![i].image ?? "")), options: [.highPriority], progress: nil) { (img, data, error, result) in
                    if let img = img {
                        let obj = ProductMediaModel(id: (self.productBody?.productImages![i].id ?? 0), image: img, isFromApi: true)
                        self.imgModel.append(obj)
                        downloadedImages.append(img)
                    }
                    group.leave()
                }
            }
            group.wait()
            DispatchQueue.main.async {
                MBProgressHUD.hide(for: self.view, animated:true)
               // self.imgArr = downloadedImages
                self.isUploaded = true
                AddProductSingleTon.shared.mediaComplete = true
                self.collVw.reloadData()
            }
        }
    }
    
    
    func validateMediaCustomProduct() -> Bool {
        if self.imgModel.count == 0 {
            CommonUtilities.shared.showAlert(message: NSLocalizedString(RegexMessage.invalidImage.rawValue, comment: ""))
            return false
        }
        return true
    }
    
    @objc func btnRemoveImage(_ sender : UIButton) {
        if imgModel[sender.tag].isFromApi == true{
            self.viewModel.deleteProductImage(imageId: imgModel[sender.tag].id, productId: productBody?.id ?? 0) {
                self.imgModel.remove(at: sender.tag)
                self.collVw.reloadData()
            }
        }else {
            imgModel.remove(at: sender.tag)
            self.collVw.reloadData()
        }
       // self.imgArr.remove(at: sender.tag)
        
    }
}


extension MediaCustomProductVC : UICollectionViewDelegate , UICollectionViewDataSource , UICollectionViewDelegateFlowLayout {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 2
    }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if section == 0 {
            return 1
        }else {
            return imgModel.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collVw.dequeueReusableCell(withReuseIdentifier: "MultiProductImageCVC", for: indexPath) as? MultiProductImageCVC else {
            return UICollectionViewCell()
        }
        if indexPath.section == 0 {
            cell.btnDelete.isHidden = true
            cell.imgVw.image = UIImage(named: "9333865")
        }else {
            cell.btnDelete.isHidden = false
            cell.imgVw.image = imgModel[indexPath.row].image
            cell.btnDelete.tag = indexPath.row
            cell.btnDelete.addTarget(self, action: #selector(btnRemoveImage(_:)), for: .touchUpInside)
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.section == 0 {
            openPHPicker()
        }
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (120) - 6, height: 120)

    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 6
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 6
    }
}

extension MediaCustomProductVC: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: false, completion: nil)
      
        results.forEach { result in
            result.itemProvider.loadObject(ofClass: UIImage.self) { reading, error in
                if let error = error {
                    // Handle the error here, you can print it for debugging purposes
                    print("Error loading image: \(error.localizedDescription)")
                    return
                }
                guard let image = reading as? UIImage else { return }
                DispatchQueue.main.async {
                    let obj = ProductMediaModel(id: 0, image: image, isFromApi: false)
                    self.imgModel.append(obj)
                   // self.imgArr.append(image)
                    self.collVw.reloadData()
                    
                }
            }
            result.itemProvider.loadFileRepresentation(forTypeIdentifier: UTType.image.identifier) { [weak self] url, error in
                if let error = error {
                    print("Error getting image URL: \(error.localizedDescription)")
                    return
                }
                
            }
        }
    }
}


class MultiProductImageCVC :  UICollectionViewCell {
    @IBOutlet weak var imgVw: UIImageView!
    @IBOutlet weak var btnDelete: UIButton!
}
