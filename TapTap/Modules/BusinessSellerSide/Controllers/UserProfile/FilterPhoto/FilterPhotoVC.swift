//
//  FilterPhotoVC.swift
//  TapTap
//
//  Created by cqlm2 on 16/06/25.
//

import UIKit
import CoreImage

class FilterPhotoVC: UIViewController {
    
    @IBOutlet weak var mainImgVw: UIImageView!
    @IBOutlet weak var collVw: UICollectionView!
    
    var callBack: ((UIImage)->())?
    var baseImage: UIImage!
    var originalImage: UIImage!
    var filters = [
        YPFilter(name: "Nashville", applier: YPFilter.nashvilleFilter),
        YPFilter(name: "Toaster", applier: YPFilter.toasterFilter),
        YPFilter(name: "1977", applier: YPFilter.apply1977Filter),
        YPFilter(name: "Clarendon", applier: YPFilter.clarendonFilter),
        YPFilter(name: "Chrome", coreImageFilterName: "CIPhotoEffectChrome"),
        YPFilter(name: "Fade", coreImageFilterName: "CIPhotoEffectFade"),
        YPFilter(name: "Instant", coreImageFilterName: "CIPhotoEffectInstant"),
        YPFilter(name: "Mono", coreImageFilterName: "CIPhotoEffectMono"),
        YPFilter(name: "Noir", coreImageFilterName: "CIPhotoEffectNoir"),
        YPFilter(name: "Process", coreImageFilterName: "CIPhotoEffectProcess"),
        YPFilter(name: "Tonal", coreImageFilterName: "CIPhotoEffectTonal"),
        YPFilter(name: "Transfer", coreImageFilterName: "CIPhotoEffectTransfer"),
        YPFilter(name: "Tone", coreImageFilterName: "CILinearToSRGBToneCurve"),
        YPFilter(name: "Linear", coreImageFilterName: "CISRGBToneCurveToLinear"),
        YPFilter(name: "Sepia", coreImageFilterName: "CISepiaTone"),
        YPFilter(name: "XRay", coreImageFilterName: "CIXRay")
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.mainImgVw.image = self.baseImage
        let obj = YPFilter(name: "Original", applier: YPFilter.original)
        self.filters.insert(obj, at: 0)
        collVw.delegate = self
        collVw.dataSource = self
        collVw.reloadData()
    }
    
    @IBAction func btnCancelAction(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func btnDoneAction(_ sender: UIButton) {
        if let filteredImg = self.mainImgVw.image {
            self.dismiss(animated: true) {
                self.callBack?(filteredImg)
            }
        }
    }
    
}

extension FilterPhotoVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return filters.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "FilterPhotoCVC", for: indexPath) as? FilterPhotoCVC else { return UICollectionViewCell() }
        let filter = filters[indexPath.item]
        cell.nameLbl.text = filter.name
        DispatchQueue.global().async {
            var filteredImage: UIImage? = nil
            
            if let applier = filter.applier {
                filteredImage = applier(filter.name == "Original" ? self.originalImage : self.baseImage)
            }  else if let ciFilterName = filter.coreImageFilterName {
                filteredImage = applyCoreImageFilter(name: ciFilterName, to: self.baseImage)
            }
            
            DispatchQueue.main.async {
                cell.imgVw.image = filteredImage ?? self.baseImage
            }
        }
        
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let filter = filters[indexPath.item]
        
        
        if let applier = filter.applier {
            self.mainImgVw.image = applier(filter.name == "Original" ? originalImage : baseImage)
        } else if let ciFilterName = filter.coreImageFilterName {
            self.mainImgVw.image = applyCoreImageFilter(name: ciFilterName, to: baseImage)
        }
        
        // Apply the final image to main imageView or save it
        print("Filter selected: \(filter.name)")
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (collectionView.frame.width / 3), height: 130)
    }
    
}

struct YPFilter {
    let name: String
    let applier: ((UIImage) -> UIImage?)?
    let coreImageFilterName: String?
    
    init(name: String, applier: ((UIImage) -> UIImage?)? = nil, coreImageFilterName: String? = nil) {
        self.name = name
        self.applier = applier
        self.coreImageFilterName = coreImageFilterName
    }
}
extension YPFilter {
    
    static func original(image: UIImage) -> UIImage? {
        // Placeholder logic – you can replace it with your actual Nashville filter logic
        return image
    }
    
    static func nashvilleFilter(image: UIImage) -> UIImage? {
        // Placeholder logic – you can replace it with your actual Nashville filter logic
        return applyCoreImageFilter(name: "CIPhotoEffectTransfer", to: image)
    }
    
    static func toasterFilter(image: UIImage) -> UIImage? {
        return applyCoreImageFilter(name: "CIPhotoEffectProcess", to: image)
    }
    
    static func apply1977Filter(image: UIImage) -> UIImage? {
        return applyCoreImageFilter(name: "CIPhotoEffectChrome", to: image)
    }
    
    static func clarendonFilter(image: UIImage) -> UIImage? {
        return applyCoreImageFilter(name: "CIPhotoEffectFade", to: image)
    }
}
