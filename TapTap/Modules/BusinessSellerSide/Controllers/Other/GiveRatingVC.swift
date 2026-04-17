//
//  GiveRatingVC.swift
//  TapTap
//
//  Created by CQL on 09/10/23.
//

import UIKit
import Cosmos
class GiveRatingVC: UIViewController {
    
    //MARK: - OUTLETS
    @IBOutlet weak var viewStars: CosmosView!
    
    //MARK: - VARIABLES
    private var viewModel = AuthViewModel()
    var shopIdInt = Int()
    private var ratingInt = Double()
    var callBack: (()->())?
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    //MARK: - ACTION
    @IBAction func btnGiveRatingAction(_ sender: UIButton) {
        ratingInt =  viewStars.rating
        getApiCall()
    }
    
    //MARK: - FUCNTION
    private func  setup(){
        
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true, completion: nil)
        }}
}

//MARK: - API's
extension GiveRatingVC {
    private func getApiCall(){
        viewModel.giveRating(shopId: self.shopIdInt, rating: Int(self.ratingInt)) {
            self.dismiss(animated: true){
                self.callBack?()
            }
        }
    }
}
