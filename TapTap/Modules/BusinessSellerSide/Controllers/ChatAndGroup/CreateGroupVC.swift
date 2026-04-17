//
//  CreateGroupVC.swift
//  TapTap
//
//  Created by cql136 on 26/07/22.
//

import UIKit

class CreateGroupVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var makeNewGroupCollectionView: UICollectionView!
    @IBOutlet weak var groupSubjectHereTF: UITextField!
    
    //MARK: - VARIABLES
    var arrayNames = ["Eleven","One","Six"]
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        makeNewGroupCollectionView.delegate = self
        makeNewGroupCollectionView.dataSource = self
    }
    
    //MARK: - ACTION
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
    @IBAction func btnImagePicker(_ sender: Any) {
        ImagePicker().pickImage(self) { (image) in
                    //self.profileImage.image = image
        }
    }
}

//MARK: - EXTENSION COLLECTIONVIEW DELEGATE DATASOURCE , FLOWLAYOUT
extension CreateGroupVC : UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 10
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = makeNewGroupCollectionView.dequeueReusableCell(withReuseIdentifier: "CreateGroupCVC", for: indexPath) as! CreateGroupCVC
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let coll = makeNewGroupCollectionView.bounds.width
        return CGSize(width: 120-10, height: coll/3)
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
}
