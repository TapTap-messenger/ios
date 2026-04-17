//
//  AppDelegate.swift
//  TapTap
//
//  Created by cql199 on 18/07/22.
//

import UIKit
import IQKeyboardManagerSwift
import AWSTranslate
import FirebaseCore
import FirebaseCrashlytics
import CoreData
import StoreKit

@main

class AppDelegate: UIResponder, UIApplicationDelegate {
    
    let callManager = CallManager()
    var dataUser : [String:Any] = [:]
    var providerDelegate: ProviderDelegate!
    private let storeKitObserver = StoreKitObserver()
    var callUUIDMap: [String: UUID] = [:] // callId : UUID
    
    class var shared: AppDelegate {
        return UIApplication.shared.delegate as! AppDelegate
    }
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        FirebaseApp.configure()
         
        DispatchQueue.global().async {
         
            let tranlationCred = AWSStaticCredentialsProvider(accessKey: AWS_ACCESS_KEY_ID, secretKey: AWS_SECRET_ACCESS_KEY)
            let configuration = AWSServiceConfiguration(region: .EUWest1, credentialsProvider: tranlationCred)
            AWSServiceManager.default().defaultServiceConfiguration = configuration
        }
        
        if Store.autoLogin {
            SocketIOManager.sharedInstance.connectMySocket()
        }
                
        providerDelegate = ProviderDelegate(callManager: callManager)
        IQKeyboardManager.shared.enable = true
        IQKeyboardManager.shared.keyboardDistanceFromTextField = 6
        IQKeyboardManager.shared.shouldShowToolbarPlaceholder = false
        IQKeyboardManager.shared.shouldResignOnTouchOutside = true
        UserDefaults.standard.set(false, forKey: "isWalletRegister")
        UIApplication.shared.applicationIconBadgeNumber = 0
        registerForPushNotifications()
        ReviewKitHelper.incrementNumberOfTimesLaunched()
        SKPaymentQueue.default().add(storeKitObserver)
        return true
    }


    
    // MARK: UISceneSession Lifecycle
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
    
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        NotificationCenter.default.post(name: NSNotification.Name("applicationTerminate"), object: nil, userInfo: nil)
        WebRtcChatManager.shared.closeConnection()
        NotificationCenter.default.post(name: NSNotification.Name("CallStatusNotification"), object: nil, userInfo: ["status": 3])
        SocketIOManager.sharedInstance.closeConnection()
        if RTMServices.shared.isRtmLogin {
            RTMServices.shared.logoutRTM()
        }
        SKPaymentQueue.default().remove(storeKitObserver)
    }

    
    // MARK: - Core Data
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "TapTapChat")
        
        let storeURL = NSPersistentContainer.defaultDirectoryURL().appendingPathComponent("TapTapChat.sqlite")
        let description = NSPersistentStoreDescription(url: storeURL)
        description.shouldMigrateStoreAutomatically = true
        description.shouldInferMappingModelAutomatically = true
        container.persistentStoreDescriptions = [description]
        
        container.loadPersistentStores { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved coredata error \(error), \(error.userInfo)")
            } else {
            }
        }
        return container
    }()

    
}

extension UIApplication {
    class func topViewController(controller: UIViewController? = UIApplication.shared.keyWindow?.rootViewController) -> UIViewController? {
        if let navigationController = controller as? UINavigationController {
            return topViewController(controller: navigationController.visibleViewController)
        }
        if let tabController = controller as? UITabBarController {
            if let selected = tabController.selectedViewController {
                return topViewController(controller: selected)
            }
        }
        //        if let presented = controller?.presentedViewController {
        //            return topViewController(controller: presented)
        //        }
        return controller
    }
}


final class StoreKitObserver: NSObject, SKPaymentTransactionObserver {
    func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
       
    }
}

