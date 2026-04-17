//
//  FilterViewController.swift
//  TapTap
//
//  Created by cqlios12 on 15/12/23.
//

import UIKit

class FilterViewController: UIViewController {

    @IBOutlet weak var filtertbView: UITableView!
    
    var callbackFilter: ((String)->())?
        
    var filterListShow: [String] = ["Original","Pointillize", "Cube", "Posterize", "Crystallize", "Invert", "Monochrome",
        "FalseColor", "Component", "Chrome", "Fade",
        "Instant", "Noir", "Process", "Tonal", "Transfer",
        "SepiaTone", "Vignette", "TorusLens", "Twirl", "Vortex",
        "Gaussian Blur", "Motion Blur", "Zoom Blur"]
    
    var filterList: [String] = [
        "Original","CIPointillize", "CIColorCubeWithColorSpace", "CIColorPosterize", "CICrystallize", "CIColorInvert", "CIColorMonochrome",
        "CIFalseColor", "CIMaximumComponent", "CIPhotoEffectChrome", "CIPhotoEffectFade",
        "CIPhotoEffectInstant", "CIPhotoEffectNoir", "CIPhotoEffectProcess", "CIPhotoEffectTonal", "CIPhotoEffectTransfer",
        "CISepiaTone", "CIVignetteEffect", "CITorusLensDistortion", "CITwirlDistortion", "CIVortexDistortion",
        "CIGaussianBlur", "CIMotionBlur", "CIZoomBlur"]
    
    override func viewDidLoad(){
        super.viewDidLoad()
        filtertbView.delegate = self
        filtertbView.dataSource = self
    }

    @IBAction func closeBtnClick(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
         if touches.first?.view == self.view {
             self.dismiss(animated: true, completion: nil)
         }
     }
}

//MARK: - TBL DELEGATE DATASOURCE
extension FilterViewController : UITableViewDelegate , UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filterList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = self.filtertbView.dequeueReusableCell(withIdentifier:"CountryTVC") as! CountryTVC
        cell.lbl.text = filterListShow[indexPath.row]
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.dismiss(animated: true, completion: nil)
        DispatchQueue.main.async {
            self.callbackFilter?(self.filterList[indexPath.row])
        }
    }
    
}
