//
//  AnonymouslyRegisterVC.swift
//  TapTap
//
//  Created by cqlm2 on 05/07/24.
//

import UIKit

class AnonymouslyRegisterVC: UIViewController {
    
    @IBOutlet weak var collVw: UICollectionView!
    @IBOutlet weak var collVwHeight: NSLayoutConstraint!
    @IBOutlet weak var btnRegister: UIButton!
    @IBOutlet weak var lblPrivateKey: UILabel!
    var callBack: ((String)->())?
    var arrCharacter = ["A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z","1","2","3","4","5","6","7","8","9","0"].shuffled()
    var selectedAlphabets: [String] = []
    var userId = String()
    var uniqueNo = String()
    var viewModel = AuthViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        collVw.addObserver(self, forKeyPath: "contentSize", options: .new, context: nil)
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.viewModel.getUniqueCodeAPI { [weak self] in
            guard let self = self else { return }
            self.selectedAlphabets = []
            self.userId = ""
            self.uniqueNo = self.viewModel.uniqueCodeBody?.uniqueId ?? ""
            self.lblPrivateKey.text = self.viewModel.uniqueCodeBody?.uniqueId ?? ""
            self.collVw.reloadData()
        }
    }
    
    deinit {
        collVw.removeObserver(self, forKeyPath: "contentSize")
    }
    

    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
            if (keyPath == "contentSize") {
                if let newvalue = change?[.newKey]{
                    let newsize  = newvalue as! CGSize
                    collVwHeight.constant = newsize.height
                }
            }
        }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true)
        }
    }
    
    func updateUserId(element: [String]) {
        self.userId = uniqueNo + element.flatMap({$0})
        lblPrivateKey.text = uniqueNo + element.flatMap({$0})
    }
        
    @IBAction func btnCopyAction(_ sender: UIButton) {
        UIPasteboard.general.string = lblPrivateKey.text
        CommonUtilities.shared.showToast(message: NSLocalizedString("Copied to clipboard", comment: ""),textColor: .black)
        
    }
    
    @IBAction func btnBackAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnRegisterAction(_ sender: UIButton) {
//        if selectedAlphabets.isEmpty {
//            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please select your private key", comment: ""))
//            return
//        }
        
        viewModel.anonymouslySignupApi(userId: self.viewModel.uniqueCodeBody?.id ?? 0, updatedUniqueId: lblPrivateKey.text ?? "", username: "", profileImage: UIImage(), email: "", countryCode: "",phone: "") { [weak self] in
            let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "AnonymouslyQRCodeVC") as? AnonymouslyQRCodeVC else { return }
            self?.navigationController?.pushViewController(vc, animated: true)
            
        }
    }
}

extension AnonymouslyRegisterVC : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return arrCharacter.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AnonymouslyRegisterCVC", for: indexPath) as? AnonymouslyRegisterCVC else { return UICollectionViewCell () }
        cell.titleLbl.text = arrCharacter[indexPath.row]
        cell.titleLbl.textColor = selectedAlphabets.contains(arrCharacter[indexPath.row]) == true ? .black : AppColors.textColor.value
        cell.contentView.clipsToBounds = true
        cell.contentView.layer.cornerRadius = cell.contentView.frame.width / 2
        cell.contentView.backgroundColor = selectedAlphabets.contains(arrCharacter[indexPath.row]) == true ? AppColors.yellowNew.value : .clear
      return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        if selectedAlphabets.contains(arrCharacter[indexPath.row]) {
            selectedAlphabets = selectedAlphabets.filter({$0 != (arrCharacter[indexPath.row])})
        } else {
            if selectedAlphabets.count < 5 {
                selectedAlphabets.append(arrCharacter[indexPath.row])
            } else {
                print("Maximum selection limit reached")
                return
            }
        }
        updateUserId(element: selectedAlphabets)
        collectionView.reloadData()
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (collectionView.frame.size.width / 7) - 12 , height: (36))
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    
}


class AnonymouslyRegisterCVC : UICollectionViewCell {
    @IBOutlet weak var titleLbl: UILabel!
}
