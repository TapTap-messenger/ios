//
//  BackupMnemonicVC.swift
//  TapTap
//
//  Created by cqlm2 on 27/06/25.
//

import UIKit

class BackupMnemonicVC: UIViewController {
    
    @IBOutlet weak var collVw: UICollectionView!
    @IBOutlet weak var instructionVw: UIView!
    @IBOutlet weak var mnenomicVw: UIView!
    
    var mnemonicArray : [String] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        instructionVw.isHidden = false
        mnenomicVw.isHidden = true
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        if let secureWrapper = collVw.makeSecure() {
            // Replace collectionView with its secure wrapper
            mnenomicVw.addSubview(secureWrapper)

            // Pin wrapper to mnemonicVw
            secureWrapper.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                secureWrapper.leadingAnchor.constraint(equalTo: mnenomicVw.leadingAnchor),
                secureWrapper.trailingAnchor.constraint(equalTo: mnenomicVw.trailingAnchor),
                secureWrapper.topAnchor.constraint(equalTo: mnenomicVw.topAnchor,constant: 48.0),
                secureWrapper.bottomAnchor.constraint(equalTo: mnenomicVw.bottomAnchor)
            ])
        }
    }

    
    @IBAction func btnDismissAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnGotItAction(_ sender: UIButton) {
        instructionVw.isHidden = true
        mnenomicVw.isHidden = false
        setupMnemonicData()
    }
    
    private func setupMnemonicData(){
        do {
            let encryptedMnemonic = try loadEncryptedMnemonic()
            print("encryptedMnemonic is----",encryptedMnemonic)
            let encryptedMnemonicChunk = encryptedMnemonic.components(separatedBy: " ")
            for i in 0..<(encryptedMnemonicChunk.count) {
                self.mnemonicArray.append(encryptedMnemonicChunk[i])
            }
            self.collVw.reloadData()
        } catch {
            self.navigationController?.popViewController(animated: true)
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please restore your 12 word mnemonic", comment: ""))
            print(error.localizedDescription)
        }
    }
    

}


extension BackupMnemonicVC : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return mnemonicArray.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collVw.dequeueReusableCell(withReuseIdentifier: "BackupMnemonicCVC", for: indexPath) as? BackupMnemonicCVC else { return UICollectionViewCell() }
        cell.titleLbl.text = "\(indexPath.row + 1). \(mnemonicArray[indexPath.row])"
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (collectionView.frame.size.width / 2) - 10 , height: 60)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
}


extension UIView {
    func makeSecure() -> UIView? {
        let secureField = SecureField()
        guard let secureContainer = secureField.secureContainer else { return nil }

        // Keep original frame before removing
        let originalFrame = self.frame

        // Remove from old superview
        self.removeFromSuperview()

        // Add to secure container
        secureContainer.addSubview(self)

        // Give the container the same frame as original
        secureContainer.frame = originalFrame

        // Pin self to secure container
        self.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            self.leadingAnchor.constraint(equalTo: secureContainer.leadingAnchor),
            self.trailingAnchor.constraint(equalTo: secureContainer.trailingAnchor),
            self.topAnchor.constraint(equalTo: secureContainer.topAnchor),
            self.bottomAnchor.constraint(equalTo: secureContainer.bottomAnchor)
        ])

        return secureContainer
    }
}



class SecureField : UITextField {

    override init(frame: CGRect) {
        super.init(frame: .zero)
        self.isSecureTextEntry = true
        self.translatesAutoresizingMaskIntoConstraints = false
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    weak var secureContainer: UIView? {
        let secureView = self.subviews.filter({ subview in
            type(of: subview).description().contains("CanvasView")
        }).first
        secureView?.translatesAutoresizingMaskIntoConstraints = false
        secureView?.isUserInteractionEnabled = true //To enable child view's userInteraction in iOS 13
        return secureView
    }
    
    override var canBecomeFirstResponder: Bool {false}
    override func becomeFirstResponder() -> Bool {false}
}
