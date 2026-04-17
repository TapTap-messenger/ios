//
//  ReviewsTVC.swift
//  TapTap
//
//  Created by cqlm2 on 04/04/24.
//

import UIKit

class ReviewsTVC: UITableViewCell {
    
    @IBOutlet weak var collVw: UICollectionView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        collVw.delegate = self
        collVw.dataSource = self
        collVw.register(UINib(nibName: "ProductImageCVC", bundle: nil), forCellWithReuseIdentifier: "ProductImageCVC")
    }
    
}
extension ReviewsTVC :  UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 4
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collVw.dequeueReusableCell(withReuseIdentifier: "ProductImageCVC", for: indexPath ) as? ProductImageCVC else {
            return UICollectionViewCell()
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (60) - 8, height: 70)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 8
    }
}
