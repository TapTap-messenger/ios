//
//  SessionDevicesVC.swift
//  TapTap
//
//  Created by cqlm2 on 06/02/26.
//

import UIKit

class SessionDevicesVC: UIViewController {
   
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var deviceMainImg: UIImageView!
    @IBOutlet weak var deviceNameLbl: UILabel!
    @IBOutlet weak var currentVersionLbl: UILabel!
    @IBOutlet weak var countryLbl: UILabel!
    @IBOutlet weak var loginTimeLbl: UILabel!
    
    var titleName = String()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        titleLbl.text = titleName
        deviceNameLbl.text = UIDevice.current.name
        currentVersionLbl.text = "\(appName) \(getCurrentAppVersion())"
        countryLbl.text = "\(getCurrentCountryName()) • online"
        loginTimeLbl.text = "Last login: \(getLastLoginDayAndTime())"
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.showFlipAnimation()
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

extension SessionDevicesVC {

    private func showFlipAnimation() {
        UIView.transition(with: deviceMainImg, duration: 0.4, options: .transitionFlipFromLeft,
            animations: nil)
    }
    
    private func getCurrentCountryName() -> String {
        let regionCode = Locale.current.regionCode ?? "US"
        return Locale.current.localizedString(forRegionCode: regionCode) ?? regionCode
    }

    private func getCurrentAppVersion() -> String {
        if let infoDictionary = Bundle.main.infoDictionary,
              let currentVersion = infoDictionary["CFBundleShortVersionString"] as? String {
            return currentVersion
        }
        return ""
    }

    
    private func getLastLoginDayAndTime() -> String {
        let timestamp = Double(Store.userDetails?.lastLogin ?? 0)
        let date = Date(timeIntervalSince1970: timestamp)

        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "EEE, dd MMM yyyy - hh:mm a"

        return formatter.string(from: date)
    }

    
}


