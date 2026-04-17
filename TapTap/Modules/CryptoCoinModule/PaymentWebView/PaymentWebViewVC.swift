//
//  PaymentWebViewVC.swift
//  TapTap
//
//  Created by cqlm2 on 17/03/25.
//

import UIKit
import WebKit

class PaymentWebViewVC: UIViewController {
    
    @IBOutlet weak var webView : WKWebView!
    
    var transakURL : String?
    var userWalletAddress = String()
    var coinType : coinTypeEnum = .USDT
    
    override func viewDidLoad() {
        super.viewDidLoad()
        shouldShowSwapAlert = true
        guard let transakURL = self.transakURL,let url = URL(string: transakURL) else {
            self.navigationController?.popViewController(animated: true)
            return
        }
        
        let request = URLRequest(url: url)
        webView.load(request)
        webView.navigationDelegate = self
        
    }
    
    @IBAction func btnBack(_ sender: UIButton){
        self.navigationController?.popViewController(animated: true)
    }
    
}

extension PaymentWebViewVC: WKNavigationDelegate {
    
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        print("didFailProvisionalNavigation error------",error.localizedDescription)
    }
    
    //MARK: WKNavigationDelegate Methods
    func webView(_ webView:WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url?.absoluteString else { return }
        print("decidePolicyFor - url: \(url)")
        decisionHandler(.allow)
    }
    
    //Equivalent of webViewDidStartLoad:
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        print("didStartProvisionalNavigation - webView.url: \(String(describing: webView.url?.description))")
    }
    
    //Equivalent of didFailLoadWithError:
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        print("didFail with error----",error.localizedDescription)
    }
    
    //Equivalent of webViewDidFinishLoad:
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        print("didFinish - webView.url: \(String(describing: webView.url?.description))")
    }
    
}

