//
//  SalesShopContact.swift
//  TapTap
//
//  Created by cql199 on 24/08/22.
//

import UIKit
import MessageUI

class SalesShopContact: UIViewController,MFMailComposeViewControllerDelegate {
    
    //MARK: - VARIABLES
    private var viewModel = GetallShopDetailsAndProductViewModel()
    private var listData =  ShopDetailModelBody()
    private var email : String?
    
    //MARK: - VIEW LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        apiCall()
    }
    
    //MARK: - ACTION
    @IBAction func btnOpenPoppup(_ sender: UIButton) {
        
        if let email = self.email{
            guard MFMailComposeViewController.canSendMail() else {
                       // Device cannot send email
                       // Handle this case, e.g., show an alert
                       print("notSendMail")
                       return
                   }
                   
                   let mailComposeViewController = MFMailComposeViewController()
                   mailComposeViewController.mailComposeDelegate = self
                   mailComposeViewController.setToRecipients([email])
                  // mailComposeViewController.setSubject("Feedback") // Set email subject
                   mailComposeViewController.setMessageBody("Hello", isHTML: false) // Set email body
                   present(mailComposeViewController, animated: true, completion: nil)
        }
        
        
        
        
//        let vc = self.storyboard?.instantiateViewController(withIdentifier: "PopUpSales") as! PopUpSales
//        vc.email = self.email
//        vc.modalPresentationStyle = .overFullScreen
//        self.navigationController?.present(vc, animated: false, completion: nil)
    }
    
    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
            controller.dismiss(animated: true, completion: nil)
            // Handle the result of the email sending process if needed
        }
    
}
//MARK: - API'S
extension SalesShopContact {
    private func apiCall(){
        viewModel.getShopDelail(vendorId: publicVernderID) { data in
            self.email = data?.shopDetail?.email ?? ""
        }
    }
}

