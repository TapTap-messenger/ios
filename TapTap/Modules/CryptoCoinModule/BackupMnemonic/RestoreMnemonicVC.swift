//
//  RestoreMnemonicVC.swift
//  TapTap
//
//  Created by cqlm2 on 27/06/25.
//

import UIKit
import IQKeyboardManagerSwift

class RestoreMnemonicVC: UIViewController {
    
    @IBOutlet weak var TF1: UITextField!
    @IBOutlet weak var TF2: UITextField!
    @IBOutlet weak var TF3: UITextField!
    @IBOutlet weak var TF4: UITextField!
    @IBOutlet weak var TF5: UITextField!
    @IBOutlet weak var TF6: UITextField!
    @IBOutlet weak var TF7: UITextField!
    @IBOutlet weak var TF8: UITextField!
    @IBOutlet weak var TF9: UITextField!
    @IBOutlet weak var TF10: UITextField!
    @IBOutlet weak var TF11: UITextField!
    @IBOutlet weak var TF12: UITextField!
    
    
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnDoneAction(_ sender: UIButton) {
        
        let textFields: [UITextField] = [
            TF1, TF2, TF3, TF4, TF5, TF6,
            TF7, TF8, TF9, TF10, TF11, TF12
        ]
        
        let words = textFields.compactMap { $0.text?.trimmingCharacters(in: .whitespacesAndNewlines) }
        
        if words.contains(where: { $0.isEmpty }) {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Please enter all 12 words", comment: ""))
            return
        }
        
        guard words.count == 12 else {
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Input should be 12 words", comment: ""))
            return
        }
        
        let mnemonic = words.joined(separator: " ")
        print(words.count)
        
        do {
            let addresses = try restoreWalletFromUserInput(mnemonicInput: mnemonic)
            print("ETH: \(addresses.eth)")
            print("XRP: \(addresses.xrp)")
            print("SOL: \(addresses.sol)")
            self.navigationController?.popViewController(animated: true)
            CommonUtilities.shared.showAlert(message: "Restore Successfull")
        } catch {
            print("Restore failed: \(error.localizedDescription)")
            CommonUtilities.shared.showAlert(message: "Restore failed invalid input")
        }
        
        
    }
    
}
