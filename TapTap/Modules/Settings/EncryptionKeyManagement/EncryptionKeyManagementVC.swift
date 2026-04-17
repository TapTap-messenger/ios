//
//  EncryptionKeyManagementVC.swift
//  TapTap
//
//  Created by cqlm2 on 11/02/26.
//

import UIKit
import CryptoKit

class EncryptionKeyManagementVC: UIViewController {
    
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var keyLbl: UILabel!
    
    var titleName = String()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        titleLbl.text = titleName
        generateKey()
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }

    @IBAction func btnCopyKey(_ sender: UIButton) {
        if let text = keyLbl.text, text != "" {
            UIPasteboard.general.string = text
            CommonUtilities.shared.showToast(message: NSLocalizedString("Copied to clipboard", comment: ""), color: AppColors.yellowNew.value, textColor: .black)
        }
    }
    
    @IBAction func btnShowQR(_ sender: UIButton) {
        if let text = keyLbl.text, text != "" {
            self.showQrPopup(text: text)
        }
    }
    
    
    private func generateKey() {
        let deviceId = UIDevice.current.identifierForVendor?.uuidString ?? "unknown"
        let fingerprint = generateFingerprint(userId: "\(Store.userDetails?.id ?? 0)",deviceId: deviceId)
        keyLbl.text = fingerprint
    }
    
    
    private func generateFingerprint(userId: String, deviceId: String) -> String {
        let input = "\(userId)-\(deviceId)"
        let data = Data(input.utf8)

        let hash = SHA256.hash(data: data)

        let first8Bytes = hash.prefix(8)

        return first8Bytes
            .map { String(format: "%02X", $0) }
            .joined(separator: " • ")
    }
    
    private func generateQR(from text: String) -> UIImage? {
        let data = text.data(using: .utf8)

        let filter = CIFilter(name: "CIQRCodeGenerator")
        filter?.setValue(data, forKey: "inputMessage")
        filter?.setValue("Q", forKey: "inputCorrectionLevel")

        guard let ciImage = filter?.outputImage else { return nil }

        let transform = CGAffineTransform(scaleX: 10, y: 10)
        let scaledImage = ciImage.transformed(by: transform)

        return UIImage(ciImage: scaledImage)
    }
    
    private func showQrPopup(text: String) {
        let imageView = UIImageView(image: generateQR(from: text))
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .white
        imageView.isUserInteractionEnabled = true

        let vc = UIViewController()
        vc.view.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        vc.modalPresentationStyle = .overFullScreen

        imageView.frame = CGRect(x: 40, y: 0, width: 300, height: 300)
        imageView.center = vc.view.center
        imageView.layer.cornerRadius = 12
        imageView.clipsToBounds = true

        vc.view.addSubview(imageView)

        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissPopup))
        vc.view.addGestureRecognizer(tap)

        present(vc, animated: true)
    }

    @objc func dismissPopup() {
        dismiss(animated: true)
    }

    
}
