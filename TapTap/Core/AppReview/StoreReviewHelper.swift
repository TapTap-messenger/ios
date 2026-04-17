//
//  AppReviewStruct.swift
//  TapTap
//
//  Created by cqlm2 on 31/03/25.
//

import Foundation
import StoreKit

struct ReviewKitHelper {
    private static let lastPromptDateKey = "lastPromptDate"
    private static let numberOfTimesLaunchedKey = "numberOfTimesLaunched"
    
    static func displayReviewController() {
        let lastPromptDate = UserDefaults.standard.object(forKey: lastPromptDateKey) as? Date ?? Date.distantPast
        let threeMonthAgo = Calendar.current.date(byAdding: .month, value: -3, to: Date())!
        let numberOfTimesLaunched = UserDefaults.standard.integer(forKey: numberOfTimesLaunchedKey)
        
        if numberOfTimesLaunched > 2 && lastPromptDate < threeMonthAgo {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                if let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
                    SKStoreReviewController.requestReview(in: scene)
                    UserDefaults.standard.set(Date(), forKey: lastPromptDateKey)
                    UserDefaults.standard.set(0, forKey: numberOfTimesLaunchedKey) 
                }
            }
        }
    }
    
    static func incrementNumberOfTimesLaunched() {
        let currentLaunches = UserDefaults.standard.integer(forKey: numberOfTimesLaunchedKey) + 1
        UserDefaults.standard.set(currentLaunches, forKey: numberOfTimesLaunchedKey)
    }
}

