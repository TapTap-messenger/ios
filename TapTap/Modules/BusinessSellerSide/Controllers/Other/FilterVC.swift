//
//  FilterVC.swift
//  TapTap
//
//  Created by CQL on 26/09/23.
//

import UIKit
//import RangeSeekSlider
class FilterVC: UIViewController{
                    //,RangeSeekSliderDelegate {
   
    
    
    
    //MARK: - OUTLETS
    @IBOutlet weak var collView: UICollectionView!
    @IBOutlet weak var lblPrice: UILabel!
   // @IBOutlet weak var rangeS: RangeSeekSlider!
    
    //MARK: - VARIABLES
    var array = [NSLocalizedString("1 Star", comment: ""),NSLocalizedString("2 Star", comment: ""),NSLocalizedString("3 Star", comment: ""),NSLocalizedString("4 Star", comment: "")]
    var callBackApply : (()->())?
    var callBackStarValue : ((String)->())?
    var callBackPrice : ((String)->())?
    
    private var totalStar = String()
    private var price = String()
    private var collIndex = -1
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    
    //MARK: - FUCNTION
    private func setup(){
        collView.delegate = self
        collView.dataSource = self
       // updateMinValueLabelWithValue(value: Int(rangeS.selectedMaxValue))
//        rangeS.selectedMinValue = 1
//        rangeS.selectedMaxValue = 10000
//        rangeS.delegate = self
    }
    
    //Dismiss kro
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true, completion: nil)}
    }
    func updateMinValueLabelWithValue(value: Int) {
        lblPrice.text = "$\(value)"
    }
    
    //MARK: - ACTION
    
//    func rangeSeekSlider(_ slider: RangeSeekSlider, didChange minValue: CGFloat, maxValue: CGFloat) {
//        let minValue = Int(slider.selectedMaxValue)
//        updateMinValueLabelWithValue(value: minValue)
//    }
//    
//    
//    @IBAction func sliderValueChanged(_ sender: RangeSeekSlider) {
//        
//    }
    @IBAction func btnCloseAction(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    @IBAction func btnApplyAction(_ sender: UIButton) {
        callBackStarValue?(totalStar)
        callBackPrice?(price)
        callBackApply?()
    }
}

//Collection cell
extension FilterVC : UICollectionViewDelegate , UICollectionViewDataSource , UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return array.count
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collView.dequeueReusableCell(withReuseIdentifier: "FilterCVC", for: indexPath) as! FilterCVC
        cell.backView.layer.cornerRadius = 6
        //set data
        cell.lblStar.text = array[indexPath.row]
        
        //check for is index is selected or not
        //is true
        if indexPath.row == collIndex {
            cell.backView.backgroundColor  = .orange
            cell.lblStar.textColor = .white
            cell.backView.layer.borderWidth = 0
        }
        //is false
        else {
            cell.lblStar.textColor = .orange
            cell.backView.backgroundColor  = .white
            cell.backView.layer.borderWidth = 0.5
        }
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 2
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (collView.frame.size.width / 3.5) - 5, height: collView.layer.bounds.height)
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collIndex = indexPath.row
        if indexPath.row == 0 {
            totalStar = "1"
        }
        else if indexPath.row == 1 {
            totalStar = "2"
        }
        else if  indexPath.row == 2 {
            totalStar = "3"
        }
        else {
            totalStar = "4"
        }
        self.collView.reloadData()
    }
}

//CELL
class FilterCVC : UICollectionViewCell {
    
    //MARK: - OUTLETS
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var lblStar: UILabel!
    
}

//API's
extension FilterVC {
    //    private func filterList(){
    //        listViewModel.getProductListWithParamApi(categoryId: self.catId, rating: self.totalStar , price: self.price ) { data in
    //            self.listData = data ?? [GetProductListingModelBody?]()
    //            print(self.listData.count)
    //            self.dismiss(animated: true)
    //        }
    //    }
}
