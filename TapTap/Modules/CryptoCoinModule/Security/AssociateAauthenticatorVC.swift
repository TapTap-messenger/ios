//
//  AssociateAauthenticatorVC.swift
//  TapTap
//
//  Created by cqlm2 on 25/03/25.
//

import UIKit
import CryptoKit

class AssociateAauthenticatorVC: UIViewController {

    @IBOutlet weak var QrImgVw: UIImageView!
    @IBOutlet weak var codeLbl: UILabel!
    var otpURL = String()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        QrImgVw.image = generateQRCode(from: otpURL)
        codeLbl.text = extractSecretKey(from: otpURL)
        let result = parseOTPAuthURL(otpURL)
        print("Account: \(result.account ?? "N/A")")
        print("Key: \(result.key ?? "N/A")")
        
    }
    
    func extractSecretKey(from otpAuthURL: String) -> String? {
        guard let urlComponents = URLComponents(string: otpAuthURL) else {
            return nil
        }
        
        return urlComponents.queryItems?.first(where: { $0.name == "secret"})?.value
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
                    "inputColor1": CIColor(color: .clear)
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
    
    func parseOTPAuthURL(_ urlString: String) -> (account: String?, key: String?) {
        guard let url = URLComponents(string: urlString) else {
            return (nil, nil)
        }
        
        // Extract query items
        let secret = url.queryItems?.first(where: { $0.name == "secret" })?.value
        
        // Extract account from path
        if let path = url.path.split(separator: ":").last {
            let account = path.removingPercentEncoding
            return (account, secret)
        }
        
        return (nil, secret)
    }
    
    
    @IBAction func btnBackAction(_ sender: UIButton){
        self.navigationController?.popViewController(animated: true)
    }

    @IBAction func btnCopyAction(_ sender: UIButton){
        if let stringToCopy = codeLbl.text, stringToCopy != "" {
            UIPasteboard.general.string = stringToCopy
            CommonUtilities.shared.showToast(message: NSLocalizedString("Key copied", comment: ""),color: AppColors.yellowNew.value,textColor: .black)
        }
    }
  
}
