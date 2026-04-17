//
//  ForceUpdateManager.swift
//  TapTap
//
//  Created by cqlm2 on 30/01/25.
//
import UIKit
import Foundation

class ForceUpdateManager {
    static let shared = ForceUpdateManager()

    func checkForUpdate() {
        guard let infoDictionary = Bundle.main.infoDictionary,
              let bundleIdentifier = infoDictionary["CFBundleIdentifier"] as? String,
              let currentVersion = infoDictionary["CFBundleShortVersionString"] as? String,
              let url = URL(string: "https://itunes.apple.com/lookup?bundleId=\(bundleIdentifier)") else {
            print("Unable to retrieve app info")
            return
        }

        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                print("Network error: \(error.localizedDescription)")
                return
            }

            guard let data = data,
                  let lookup = (try? JSONSerialization.jsonObject(with: data, options: [])) as? [String: Any],
                  let results = lookup["results"] as? [[String: Any]],
                  let appStoreVersion = results.first?["version"] as? String else {
                print("Failed to parse App Store data")
                return
            }

            print("App Store Version: \(appStoreVersion)") // Log App Store version

            if currentVersion.compare(appStoreVersion, options: .numeric) == .orderedAscending {
                DispatchQueue.main.async {
                    self.promptForUpdate(currentVersion: currentVersion, appStoreVersion: appStoreVersion)
                }
            } else {
               // ReviewKitHelper.displayReviewController()
            }
        }.resume()
    }

    private func promptForUpdate(currentVersion: String, appStoreVersion: String) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootVC = windowScene.windows.first?.rootViewController else {
            return
        }

        let storyboard = UIStoryboard(name: "PersonalUse", bundle: nil)
        guard let alert = storyboard.instantiateViewController(withIdentifier: "ForceUpdatePopupVC") as? ForceUpdatePopupVC else { return }
        alert.accessibilityHint = appStoreVersion
        alert.modalPresentationStyle = .overCurrentContext
        alert.modalTransitionStyle = .crossDissolve
        alert.callBack = {
            if let url = URL(string: "https://apps.apple.com/in/app/taptap-messenger/id6473171245"), UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            }
        }
        rootVC.present(alert, animated: true, completion: nil)
    }
}
