//
//  ReceiveCoinVC.swift
//  TapTap
//
//  Created by cqlm2 on 11/03/25.
//

import UIKit
import SkeletonView

class ReceiveCoinVC: UIViewController {
    
    @IBOutlet weak var QRImgVw: UIImageView!
    @IBOutlet weak var coinImgVw: UIImageView!
    @IBOutlet weak var addressLbl: UILabel!
    @IBOutlet weak var addressTitleLbl: UILabel!
    @IBOutlet weak var receiveTitleLbl: UILabel!
    @IBOutlet weak var msgView: UIView!
    @IBOutlet weak var shareStack: UIStackView!
    @IBOutlet weak var addressLblView: UIView!
    
    var tokenBody : TokenListModel?
    var coinType : coinTypeEnum = .USDT
    private var viewModel = WalletViewModel()
        
    override func viewDidLoad() {
        super.viewDidLoad()
        msgView.isHidden = coinType == .XRP ? false : true
        coinImgVw.showAnimatedGradientSkeleton()
        QRImgVw.showAnimatedGradientSkeleton()
        addressLblView.showAnimatedGradientSkeleton()
        msgView.showAnimatedGradientSkeleton()
        setWalletInfo()
    }

    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
  
    @IBAction func btnCopyAction(_ sender: UIButton) {
        guard let textToCopy = addressLbl.text, textToCopy != "" else { return }
        UIPasteboard.general.string = textToCopy
        CommonUtilities.shared.showToast(message: NSLocalizedString("Address copied", comment: ""),color: AppColors.yellowNew.value,textColor: .white)
    }
    
    @IBAction func btnShareAction(_ sender: UIButton) {
        guard let shareText = addressLbl.text, shareText != "" , let qrImage = self.QRImgVw.image else {
            return
        }
        let items = [shareText,qrImage] as [Any]
        let ac = UIActivityViewController(activityItems: items, applicationActivities: nil)
        present(ac, animated: true)
    }

}

extension ReceiveCoinVC {
    
    func setWalletInfo() {
        
        viewModel.getWalletAddress(userID: String(Store.userDetails?.id ?? 0)) { [weak self] response in
            guard let self = self else { return }
            switch response {
            case .success(let addressBody):
                DispatchQueue.main.async {
                    let walletAddress = self.coinType == .USDT ? addressBody.usdtWallet : self.coinType == .IGSC ? addressBody.igscoinWallet : self.coinType == .BNB ? addressBody.bnbWallet : self.coinType == .XRP ? addressBody.xrpWallet : self.coinType == .SOLANA ? addressBody.solWallet : addressBody.ethWallet
                    self.coinImgVw.image = UIImage(named: self.tokenBody?.coinImg ?? "")
                    self.addressTitleLbl.text = "\(NSLocalizedString("Your", comment: "")) \(self.tokenBody?.coinName ?? "") \(NSLocalizedString("address", comment: ""))"
                    self.receiveTitleLbl.text = "\(NSLocalizedString("Receive", comment: "")) \(self.tokenBody?.coinName ?? "") \(NSLocalizedString("only on the", comment: "")) \(self.tokenBody?.coinName ?? "") \(NSLocalizedString("network", comment: ""))"
                    
                    if let walletAddress {
                        self.QRImgVw.image = self.generateQRCode(from: walletAddress)
                        self.addressLbl.text = walletAddress
                    } else {
                        self.navigationController?.popViewController(animated: true)
                    }
                    self.shareStack.isHidden = false
                    self.coinImgVw.hideSkeleton()
                    self.QRImgVw.hideSkeleton()
                    self.addressLblView.hideSkeleton()
                    self.msgView.hideSkeleton()
                }
                
            case .failure(let error):
                DispatchQueue.main.async {
                    self.navigationController?.popViewController(animated: true)
                }
                print(error.localizedDescription)
            }
        }
    }
    
    
    func generateQRCode(from string: String) -> UIImage? {
        let data = string.data(using: String.Encoding.ascii)
        
        if let filter = CIFilter(name: "CIQRCodeGenerator") {
            filter.setValue(data, forKey: "inputMessage")
            filter.setValue("H", forKey: "inputCorrectionLevel")
            
            let transform = CGAffineTransform(scaleX: 10, y: 10)
            if let output = filter.outputImage?.transformed(by: transform) {
                let colorFilter = CIFilter(name: "CIFalseColor", parameters: [
                    "inputImage": output,
                    "inputColor0": CIColor(color: .white),
                    "inputColor1": CIColor(color: .black)
                ])
                if let coloredOutput = colorFilter?.outputImage {
                    let context = CIContext()
                    if let cgImage = context.createCGImage(coloredOutput, from: coloredOutput.extent) {
                        return UIImage(cgImage: cgImage)
                    }
                }
            }
        }
        return nil
    }
    
}
