//
//  SceneDelegate.swift
//  TapTap
//
//  Created by cql199 on 18/07/22.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    // MARK: - VARIABLES
    var window: UIWindow?
    
    // MARK: - FUNCTIONS
    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard (scene as? UIWindowScene) != nil else { return }
        
        autoLogin()
        
        if let authKey = Store.authKey, !authKey.isEmpty {
            clearbadgeAPI()
        }
        
        if let url = connectionOptions.urlContexts.first?.url {
            openLink(url: url)
        }
    }

    
    func sceneDidEnterBackground(_ scene: UIScene) {
        if let authKey = Store.authKey, !authKey.isEmpty {
            clearbadgeAPI()
        }
    }
    
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        if let url = URLContexts.first?.url {
            openLink(url: url)
        }
    }
    
    // MARK: - Deeplink Handler
    func openLink(url: URL?) {
        guard let url = url else { return }
        guard let scheme = url.scheme else { return }
        
        // Share extension case
        if scheme == "ShareExtensionTapTapMessenger" {
            
            guard let authKey = Store.authKey, !authKey.isEmpty else { return }
            
            let defaults = UserDefaults(suiteName: "group.TapTapMessenger")
            
            if let videoPath = defaults?.string(forKey: "incomingVideoPath") {
                SharePayload.type = .video
                SharePayload.videoPath = videoPath
                defaults?.removeObject(forKey: "incomingVideoPath")

            } else if let imagePath = defaults?.string(forKey: "incomingImagePath") {
                SharePayload.type = .image
                SharePayload.imagePath = imagePath
                defaults?.removeObject(forKey: "incomingImagePath")

            } else if let sharedURL = defaults?.string(forKey: "incomingURL") {
                SharePayload.type = .text
                SharePayload.text = sharedURL
                defaults?.removeObject(forKey: "incomingURL")

            } else if let sharedText = defaults?.string(forKey: "incomingText") {
                SharePayload.type = .text
                SharePayload.text = sharedText
                defaults?.removeObject(forKey: "incomingText")
            }
            
            self.handleIncomingShareExt()
            return
        }
        
        // Main app deeplink
        guard scheme.localizedCaseInsensitiveContains("com.live.TapTap.client"),
              let authKey = Store.authKey, !authKey.isEmpty else { return }
        
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        guard let queryItems = components?.queryItems else { return }
        let handlers: [String: (String) -> Void] = [
            "productId": handleProduct,
            "postId": handlePost,
            "storyId": handleStory,
            "groupId": handleGroup
        ]
        
        for item in queryItems {
            if let value = item.value, let handler = handlers[item.name] {
                handler(value)
                break
            }
        }
    }
    
    // MARK: - Deeplink Handlers
    private func handleProduct(_ id: String) {
        let productID = Int(id) ?? 0
        let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        let tabStoryBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let nav = storyBoard.instantiateViewController(withIdentifier: "nav") as! UINavigationController
        let tab = tabStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
        let vc = storyBoard.instantiateViewController(withIdentifier: "ProductDetailsVC") as! ProductDetailsVC
        
        vc.productId = productID
        vc.hidesBottomBarWhenPushed = true
        setRoot(nav, with: [tab, vc])
    }
    
    private func handlePost(_ id: String) {
        let postId = Int(id) ?? 0
        let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let tab = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
        let vc = mainStoryBoard.instantiateViewController(withIdentifier: "ScrollVideoAndImageVC") as! ScrollVideoAndImageVC
        
        let nav = UINavigationController(rootViewController: vc)
        nav.navigationBar.isHidden = true
        vc.postId = postId
        vc.hidesBottomBarWhenPushed = true
        setRoot(nav, with: [tab, vc])
    }
    
    private func handleStory(_ id: String) {
        let storyId = Int(id) ?? 0
        let personalStoryBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
        let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let tab = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
        let vc = personalStoryBoard.instantiateViewController(withIdentifier: "NewStoryViewVC") as! NewStoryViewVC
        
        let nav = UINavigationController(rootViewController: vc)
        nav.navigationBar.isHidden = true
        vc.storyId = storyId
        vc.hidesBottomBarWhenPushed = true
        setRoot(nav, with: [tab, vc])
    }
    
    private func handleGroup(_ id: String) {
        let groupId = Int(id) ?? 0
        let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let tabVC = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
        isJoinGroupLink = true
        joinGroupID = groupId
        tabVC.selectedIndex = 1
        
        let nav = UINavigationController(rootViewController: tabVC)
        nav.isNavigationBarHidden = true
        setRoot(nav)
    }
    
    private func handleIncomingShareExt() {
        
        let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
        
        let tabVC = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
        isShareExtLink = true
        tabVC.selectedIndex = 1
        let nav = UINavigationController(rootViewController: tabVC)
        nav.isNavigationBarHidden = true
        setRoot(nav)
    }
    
    // MARK: - Navigation Helper
    private func setRoot(_ nav: UINavigationController, with vcs: [UIViewController]? = nil) {
        if let vcs = vcs {
            nav.viewControllers = vcs
        }
        window?.rootViewController = nav
        window?.makeKeyAndVisible()
    }
    
    // MARK: - APIs
    func clearbadgeAPI() {
        WebService.service(.clearBadgeCount,
                           service: .post,
                           showHud: false,
                           showErr: false) { (modeldata: NewCommonModel, _, _) in
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
    }
    
    // MARK: - Auto Login
    func autoLogin() {
        selectType = "personal"
        let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
        
        if Store.autoLogin {
            let tabVC = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
            tabVC.selectedIndex = 1
            let nav = UINavigationController(rootViewController: tabVC)
            nav.isNavigationBarHidden = true
            setRoot(nav)
        } else {
            let onboardingVC = mainStoryBoard.instantiateViewController(withIdentifier: "OnBoardingVC") as! OnBoardingVC
            let nav = UINavigationController(rootViewController: onboardingVC)
            nav.isNavigationBarHidden = true
            setRoot(nav)
        }
    }
}
