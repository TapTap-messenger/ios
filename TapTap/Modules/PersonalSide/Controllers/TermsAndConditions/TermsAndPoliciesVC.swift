//
//  TermsAndPoliciesVC.swift
//  TapTap
//
//  Created by cql199 on 10/08/22.
//

import UIKit
import SkeletonView

class TermsAndPoliciesVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var lblHeaderText: UILabel!
    @IBOutlet weak var textView: UITextView!
    
    //MARK: - VAIABLES
    var varCount = Int()
    private var viewModel = AuthViewModel()
    private var modelData = AboutUsModelBody()
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    
    //MARK: - ACTION
    @IBAction func btnBackAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    //MARK: - FUNCTION
    func setup() {
        if varCount == 1 {
            self.aboutUsapiCall()
        }
        else if varCount == 2 {
            self.privacyPolicyApiCall()
        }
        else if varCount == 3 {
            self.termsAndConditionsApiCall()
        }
        else if varCount == 4 {
            tranlateText(titleText: "", contentText: "All purchases you make with tap tap messenger our Escrow system", lable:self.lblHeaderText, txtVw: self.textView)
        }else if varCount == 5 {
            self.escrowPolicy()
        }
     //   NotificationCenter.default.addObserver(self, selector: #selector(self.slideInView), name: NSNotification.Name("slideInView"), object: nil)
    }
}

//MARK: - TERMS API
extension TermsAndPoliciesVC {
    private func aboutUsapiCall(){
        viewModel.aboutUs { data in
            self.tranlateText(titleText: data?.title ?? "", contentText: data?.content?.htmlToString ?? "", lable: self.lblHeaderText, txtVw: self.textView)
        }
    }
    
    private func termsAndConditionsApiCall(){
        viewModel.termsAndConditionsoutUs { data in
            self.tranlateText(titleText: data?.title ?? "", contentText: data?.content?.htmlToString ?? "", lable: self.lblHeaderText, txtVw: self.textView)
        }
    }
    
    
    private func escrowPolicy(){
        viewModel.escrowPolicy { data in
            self.tranlateText(titleText: "", contentText: data?.content?.htmlToString ?? "", lable: self.lblHeaderText, txtVw: self.textView)
        }
    }
    
    private func privacyPolicyApiCall(){
        viewModel.privacyPolicy { data in
            self.tranlateText(titleText: data?.title ?? "", contentText: data?.content?.htmlToString ?? "", lable: self.lblHeaderText, txtVw: self.textView)
        }
    }
    
    private func tranlateText(titleText: String,contentText: String, lable:UILabel, txtVw: UITextView){
        TranslationService.shared.translateText(textToTranslate: titleText) { tranlatedTitle, error in
            DispatchQueue.main.async {
                if error == nil {
                    lable.text = tranlatedTitle
                }else {
                    lable.text = titleText
                }
            }
        }
        
        TranslationService.shared.translateText(textToTranslate: contentText) { tranlatedTitle, error in
            DispatchQueue.main.async {
                if error == nil {
                    txtVw.text = tranlatedTitle
                }else {
                    txtVw.text = titleText
                }
            }
        }
    }
   
}
