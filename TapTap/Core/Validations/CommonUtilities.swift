//
//  CommonUtilities.swift
//  Schedula
//
//  Created by apple on 11/09/19.
//  Copyright © 2019 apple. All rights reserved.
//

import Foundation
import UIKit
import SwiftMessages

class CommonUtilities {
    static let shared = CommonUtilities()
    
    func showAlert(message :String) {
        DispatchQueue.main.async {
            let alert = UIAlertController(title: appName, message: NSLocalizedString(message, comment: ""), preferredStyle: .alert)
            let ok = UIAlertAction(title: "OK", style: .default, handler: { action in
            })
            
            alert.addAction(ok)
            DispatchQueue.main.async {
                if let topvc = currentViewController() {
                    topvc.present(alert, animated: true)
                }
            }
        }
    }
    
    
    func showAlertSingleAction(message :String,OkMove:((UIAlertAction) -> Void)?) {
        let alert = UIAlertController(title: appName, message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: "Ok", style: .default, handler: OkMove)
        alert.addAction(okAction)
        DispatchQueue.main.async {
            if let window = UIApplication.shared.keyWindow{
                DispatchQueue.main.async {
                    window.rootViewController!.present(alert, animated: true)
                }
            }
        }
    }
    
    func showAlertCustomeSheet(message :String,firstActionTitle: String = "No",secondActionTitle: String = "Yes",firstAction:((UIAlertAction) -> Void)?,secondAction:((UIAlertAction) -> Void)?) {
        
        let alert = UIAlertController(title: appName, message: message, preferredStyle: .actionSheet)
        let firstAction = UIAlertAction(title: firstActionTitle, style: .default, handler: firstAction)
        let secondAction = UIAlertAction(title: secondActionTitle, style: .default, handler: secondAction)
        let cancelAction = UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel)
        
        [firstAction,secondAction,cancelAction].forEach({$0.setValue(UIColor.white, forKey: "titleTextColor")})
        
        alert.addAction(firstAction)
        alert.addAction(secondAction)
        alert.addAction(cancelAction)
        
        DispatchQueue.main.async {
            if let topvc = UIApplication.topViewController() {
                topvc.present(alert, animated: true)
            }
        }
        
    }
    
    
    
    func showAlertCustomeBtn(message :String,firstActionTitle: String = "No",secondActionTitle: String = "Yes",OkMove:((UIAlertAction) -> Void)?,CancelMove:((UIAlertAction) -> Void)?) {
        
        let alert = UIAlertController(title: appName, message: message, preferredStyle: .alert)
        let firstAction = UIAlertAction(title: firstActionTitle, style: .destructive, handler: CancelMove)
        
        let secondAction = UIAlertAction(title: secondActionTitle, style: .default, handler: OkMove)
        
        alert.addAction(firstAction)
        alert.addAction(secondAction)
        
        
        DispatchQueue.main.async {
            if let topvc = UIApplication.topViewController() {
                topvc.present(alert, animated: true)
            }
        }
        
    }
    
    func showAlert(title: String?, message: String?, actionTitles:[String?], actions:[((UIAlertAction) -> Void)?]) {
        let alert = UIAlertController(title: title, message: message?.capitalized, preferredStyle: .alert)
        for (index, title) in actionTitles.enumerated() {
            if title == NSLocalizedString("Cancel", comment: appName) {
                let action = UIAlertAction(title: title, style: .cancel, handler: actions[index])
                alert.addAction(action)
            }
            else {
                let action = UIAlertAction(title: title, style: .default, handler: actions[index])
                alert.addAction(action)
            }
        }
        DispatchQueue.main.async {
            if let window = UIApplication.shared.keyWindow {
                DispatchQueue.main.async {
                    window.rootViewController!.present(alert, animated: true)
                }
            }
        }
        
    }
    
    func showAlert( Title :String = "", message: String , isSuccess : Theme,  duration: TimeInterval = 3) {
        SwiftMessages.hideAll()
        DispatchQueue.main.async {
            let warning = MessageView.viewFromNib(layout: .cardView)
            warning.configureTheme(isSuccess)
            warning.backgroundView.backgroundColor = (isSuccess == .success) ? #colorLiteral(red: 1, green: 0.8, blue: 0, alpha: 1) : .red
            warning.configureDropShadow()
            warning.configureContent(title: Title, body: message)
            warning.button?.isHidden = true
            
            var warningConfig = SwiftMessages.defaultConfig
            warningConfig.presentationContext = .window(windowLevel: .statusBar)
            warningConfig.duration = .seconds(seconds: duration)
            warningConfig.presentationStyle = (isSuccess == .warning) ? .bottom : .top
            SwiftMessages.show(config: warningConfig, view: warning)
        }
    }
    
    func showToast(message: String, color: UIColor? = .white, textColor: UIColor? = .white) {
        DispatchQueue.main.async {
            if let window = UIApplication.shared.windows.filter({$0.isKeyWindow}).first {
                DispatchQueue.main.async {
                    
                    let sender = window.rootViewController!
                    let toastLabel = UILabel(frame: CGRect(x: 0, y: 0, width: sender.view.frame.size.width - 100, height: 40))
                    toastLabel.center = CGPoint(x: sender.view.frame.size.width / 2, y: sender.view.frame.size.height / 2)
                    toastLabel.backgroundColor = color
                    toastLabel.textColor = textColor
                    toastLabel.textAlignment = .center
                    toastLabel.numberOfLines = 0
                    toastLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
                    toastLabel.text = message
                    toastLabel.alpha = 1.0
                    toastLabel.layer.cornerRadius = 14
                    toastLabel.clipsToBounds = true
                    sender.view.addSubview(toastLabel)
                    toastLabel.bringSubviewToFront(sender.view)
                    sender.view.bringSubviewToFront(sender.view)
                    UIView.animate(withDuration: 3.0, delay: 0.3, options: .curveEaseOut, animations: {
                        toastLabel.alpha = 0.0
                    }, completion: { (isCompleted) in
                        toastLabel.removeFromSuperview()
                    })
                }
            }
        }
    }
}

