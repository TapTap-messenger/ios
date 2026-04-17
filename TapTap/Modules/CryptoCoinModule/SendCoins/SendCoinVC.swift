//
//  SendCoinVC.swift
//  TapTap
//
//  Created by cqlm2 on 11/03/25.
//

import UIKit

class SendCoinVC: UIViewController {
    
    @IBOutlet weak var addressLbl: UILabel!
    @IBOutlet weak var continueBtn: UIButton!
    @IBOutlet weak var coinNameLbl: UILabel!
    @IBOutlet weak var destTaglbl: UILabel!
    @IBOutlet weak var destTagVw: UIView!
    @IBOutlet weak var activateAuthVw: UIView!
    @IBOutlet weak var authVw: UIView!
    
    var tokenBody : TokenListModel?
    var coinType : coinTypeEnum = .USDT
    var isAuthenticate = true
    var totalBalance : String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }
    

    
    @IBAction func btnPasteAddress(_ sender: UIButton) {
        self.showAddressOption()
    }
    
    @IBAction func btnDestinationTag(_ sender: UIButton){
        if let text = UIPasteboard.general.string {
            self.destTaglbl.text = text
        }
    }
    
    @IBAction func btnActivateAuth(_ sender: UIButton){
        let stry = UIStoryboard(name: "Payments", bundle: nil)
        guard let vc = stry.instantiateViewController(withIdentifier: "ActivateAuthenticatorVC") as? ActivateAuthenticatorVC else { return }
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btnContinueAction(_ sender: UIButton) {
        
        if self.addressLbl.text == NSLocalizedString("Tap to paste address", comment: "") {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please paste wallet address", comment: ""))
            return
        } else if self.isAuthenticate == false {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please activate your google authentication", comment: ""))
            return
        } else if let coinData = self.tokenBody, let walletAddress = self.addressLbl.text, walletAddress != "" {
            let stry = UIStoryboard(name: "Payments", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "SendCoinStep2VC") as? SendCoinStep2VC else { return }
            vc.hidesBottomBarWhenPushed = true
            vc.coinType = self.coinType
            vc.tokenBody = coinData
            vc.walletAddress = walletAddress
            vc.totalBalance = self.totalBalance
            vc.destTag = self.destTaglbl.text ?? ""
            self.navigationController?.pushViewController(vc, animated: true)
        }
        
    }
    
    @IBAction func btnBack(_ sender: UIButton){
        self.navigationController?.popViewController(animated: true)
    }
    
}


extension SendCoinVC {
    
    
    fileprivate func setupView() {
        destTagVw.isHidden = coinType == .XRP ? false : true
        continueBtn.isEnabled = false
        continueBtn.isUserInteractionEnabled = false
        coinNameLbl.text = "\(NSLocalizedString("Send",comment: "")) \(tokenBody?.coinName ?? "")"
        
        if let totp = Store.userTOTP , totp != "" {
            authVw.isHidden = false
            activateAuthVw.isHidden = true
        } else {
            activateAuthVw.isHidden = false
            authVw.isHidden = true
        }
        
    }
    
    fileprivate func showAddressOption(){
        self.view.endEditing(true)
        let alert = UIAlertController(title: appName, message: nil, preferredStyle: .actionSheet)
        let pasteAction = UIAlertAction(title: NSLocalizedString("Paste Address", comment: ""), style: .default){
            UIAlertAction in
            self.pasteAddress()
        }
        
        let scanAction = UIAlertAction(title: NSLocalizedString("Scan Address", comment: ""), style: .default){
            UIAlertAction in
            self.showScanTypeOption()
        }
        
        let cancelAction = UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel)
        alert.addAction(pasteAction)
        alert.addAction(scanAction)
        alert.addAction(cancelAction)
        self.present(alert, animated: true, completion: nil)
    }
    
    //MARK: Show Scan Type Option
    fileprivate func showScanTypeOption(){
        self.view.endEditing(true)
        let alert = UIAlertController(title: NSLocalizedString("Select scan option", comment: ""), message: nil, preferredStyle: .actionSheet)
        let cameraScanAction = UIAlertAction(title: NSLocalizedString("Scan from camera", comment: ""), style: .default){
            UIAlertAction in
            self.showScanner(scanType: .camera)
        }
        
        let galleryScanAction = UIAlertAction(title: NSLocalizedString("Scan from gallery", comment: ""), style: .default){
            UIAlertAction in
            self.showScanner(scanType: .gallery)
        }
        
        let cancelAction = UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel)
        alert.addAction(cameraScanAction)
        alert.addAction(galleryScanAction)
        alert.addAction(cancelAction)
        self.present(alert, animated: true, completion: nil)
    }
    
    //MARK: Show Scanner for Wallet Address
    fileprivate func showScanner(scanType: AddressScanType) {
        let stry = UIStoryboard(name: "Payments", bundle: nil)
        guard let vc = stry.instantiateViewController(withIdentifier: "ScanAddressVC") as? ScanAddressVC else { return }
        vc.hidesBottomBarWhenPushed = true
        vc.scanType = scanType
        vc.callBack = { [weak self] scanResult in
            guard let self = self else { return }
            self.addressLbl.text = scanResult
            self.continueBtn.isEnabled = true
            self.continueBtn.isUserInteractionEnabled = true
        }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    //MARK: Paste Wallet Address
    fileprivate func pasteAddress() {
        if let textTopaste = UIPasteboard.general.string {
            self.addressLbl.text = textTopaste
            self.continueBtn.isEnabled = true
            self.continueBtn.isUserInteractionEnabled = true
        } else {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("No content found", comment: ""))
        }
    }

}

//    deinit{
//        NotificationCenter.default.removeObserver(self)
//    }
    
//    @objc func activateAuth(_ sender: Notification){
//        if let info = sender.userInfo as? [String: Any] {
//            if let activateStatus = info["isActivate"] as? Bool {
//                self.isAuthenticate = activateStatus
//                self.authVw.isHidden = false
//                self.activateAuthVw.isHidden = true
//            }
//        }
//    }
//NotificationCenter.default.addObserver(self, selector: #selector(activateAuth), name: Notification.Name("activateAuth"), object: nil)
