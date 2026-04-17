//
//  StoryVc.swift
//  TapTap
//
//  Created by cql136 on 02/08/22.
//

import UIKit

class StoryVc: UIViewController {

    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
    }

    //MARK: - ACTION
    @IBAction func btnPop(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
}
