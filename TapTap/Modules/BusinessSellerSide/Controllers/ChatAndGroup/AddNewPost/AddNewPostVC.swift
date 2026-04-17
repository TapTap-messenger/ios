//
//  AddNewPostVC.swift
//  TapTap
//
//  Created by cql136 on 10/08/22.
//

import UIKit

class AddNewPostVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var profileImg: UIImageView!
    @IBOutlet weak var addPhotosCollectionView: UICollectionView!
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        addPhotosCollectionView.delegate = self
        addPhotosCollectionView.dataSource = self
    }
    
    //MARK: - ACTION
    @IBAction func btnSelectCamaraOfGallery(_ sender: Any) {
        ImagePicker().pickImage(self) { (image) in
            self.profileImg.image = image
        }
    }
    @IBAction func btnOpenCamara(_ sender: Any) {
        ImagePicker().pickImage(self) { (image) in
            self.profileImg.image = image
        }
    }
    @IBAction func pop(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
}

//MARK: - EXTESNION COLLECTIONVIEW DELEGATE ,DATASOURCE , FLOWLAYOUT
extension AddNewPostVC:  UICollectionViewDelegate,UICollectionViewDelegateFlowLayout,UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 8
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = addPhotosCollectionView.dequeueReusableCell(withReuseIdentifier: "AddNewPostCVC", for: indexPath) as! AddNewPostCVC
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let coll = addPhotosCollectionView.bounds.width
        return CGSize(width: coll/3-5, height: coll/3)
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 5    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
}
