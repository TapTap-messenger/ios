//
//  ShareProductVC.swift
//  TapTap
//
//  Created by CQL on 04/12/23.
//

import UIKit
//import Lottie

class ShareProductVC: UIViewController {

    // MARK: - OUTLETS
    @IBOutlet weak var lblVapPoints: UILabel!
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var lblProductName: UILabel!
    @IBOutlet weak var btnBack: UIButton!
    @IBOutlet weak var btnShare: UIButton!
    //MARK: - OUTLETS
   // private var lottieAnimation = AnimationView()
    private var detailViewModel = ProductDetailsOrListViewModel()
    var productId : Int?
    // MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        self.lblProductName.text = ""
        setUpData()
    }
    
    func setUpData() {
        if let id = self.productId {
            detailViewModel.getProductDetailApi(id: id) { data in
                self.imageView.imageLoad2(imageUrl:(data?.image ?? ""))
                self.lblVapPoints.text = "\(data?.vaporianaPoint?.description ?? "0.0") vapc"
                //self.lottie()
                //self.lblProductName.text = "Share \(data?.name ?? "")"
                TranslationService.shared.translateText(textToTranslate: "Share \(data?.name ?? "")", completion: { translatedText, error in
                    
                        DispatchQueue.main.async{
                            if error == nil { 
                                self.lblProductName.text = translatedText
                            }else {
                                self.lblProductName.text = "Share \(data?.name ?? "")"
                            }
                        }
                })
                
            }
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    // MARK: - FUNCTION
//    func lottie(){
//        self.lottieAnimation = AnimationView(name: "animation_lmaai2li.json")
//        self.lottieAnimation.frame = view.bounds
//        self.lottieAnimation.contentMode = .scaleAspectFill
//        self.lottieAnimation.frame = CGRect(x: 0, y: 0, width: 350, height: 700)
//        self.lottieAnimation.center = self.view.center
//        self.view.addSubview(self.lottieAnimation)
//        self.view.bringSubviewToFront(btnShare)
//        self.view.bringSubviewToFront(btnBack)
//        self.lottieAnimation.loopMode = .loop
//        self.lottieAnimation.play { _ in
//            self.lottieAnimation.removeFromSuperview()
//        }
//    }
    
    // MARK: - ACTION
    @IBAction func btnShareNewAction(_ sender: UIButton) {
        let items = [shareUrl+(self.productId?.description ?? "")]
        let ac = UIActivityViewController(activityItems: items, applicationActivities: nil)
        present(ac, animated: true)
        
    }
    @IBAction func btnBackAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}
