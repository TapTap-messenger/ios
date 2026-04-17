//
//  ViewAllActegoriesVC.swift
//  TapTap
//
//  Created by cql213 on 11/04/24.
//

import UIKit

class ViewAllActegoriesVC: UIViewController {
    
    //MARK: OUTLETS
    @IBOutlet weak var categoriesCV: UICollectionView!
    
    var body : MarketPlaceBody?
    override func viewDidLoad() {
        super.viewDidLoad()
        let nib = UINib(nibName: "MarketPlaceCatCVC", bundle: nil)
        categoriesCV.register(nib, forCellWithReuseIdentifier: "MarketPlaceCatCVC")
    }
    
    //MARK: ACTIONS
    @IBAction func didTapBackButton(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

//MARK: EXTENSION COLLECTION VIEW
extension ViewAllActegoriesVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.body?.selectedCategories?.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = categoriesCV.dequeueReusableCell(withReuseIdentifier: "MarketPlaceCatCVC", for: indexPath ) as? MarketPlaceCatCVC else {
            return UICollectionViewCell()
        }
        cell.categoryListing = self.body?.selectedCategories?[indexPath.row]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
            return CGSize(width: (collectionView.frame.size.width / 2) - 10 , height: 170)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    } 
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
        if let vc = stry.instantiateViewController(identifier: "MarketPlaceDetailVC") as? MarketPlaceDetailVC {
            vc.catId = self.body?.selectedCategories?[indexPath.row].id ?? 0
            vc.catName = self.body?.selectedCategories?[indexPath.row].name ?? ""
            vc.catImage = self.body?.selectedCategories?[indexPath.row].image ?? ""
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
}



