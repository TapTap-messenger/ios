//
//  AppColors.swift
//  TapTap
//
//  Created by cqlm2 on 01/08/25.
//

import Foundation
import UIKit

enum AppColors {
    case appColor
    case appThemeLightColor
    case btnBgColor
    case buttonColor
    case chatDeleteColor
    case chatMuteColor
    case chatPinColor
    case fontColor
    case lightBlue
    case lightGreen
    case lightGreyBg
    case newOrangeColor
    case parrotColor
    case textColor
    case translationColor
    case viewBGGrey
    case walletBgColor
    case whiteColor
    case yellowNew
    case dardGreyBg
    case green
    case readMsgColor
    
    
    var value: UIColor {
        switch self {
        case .appColor : UIColor(named: "appColor") ?? .orange
        case .appThemeLightColor:  UIColor(named: "AppThemeLightColor") ?? .systemOrange
        case .btnBgColor:  UIColor(named: "btnBgColor") ?? .lightGray
        case .buttonColor:  UIColor(named: "buttonColor") ?? .yellow
        case .chatDeleteColor:  UIColor(named: "chatDeleteColor") ?? .red
        case .chatMuteColor:  UIColor(named: "chatMuteColor") ?? .systemGreen
        case .chatPinColor:  UIColor(named: "chatPinColor") ?? .yellow
        case .fontColor:  UIColor(named: "FontColor") ?? .systemOrange
        case .lightBlue:  UIColor(named: "LightBlue") ?? .systemBlue
        case .lightGreen:  UIColor(named: "lightGreen") ?? .systemGreen
        case .lightGreyBg:  UIColor(named: "LightGreyBg") ?? .systemGreen
        case .newOrangeColor:  UIColor(named: "NewOrangeColor") ?? .orange
        case .parrotColor:  UIColor(named: "parrotColor") ?? .systemGreen
        case .textColor:  UIColor(named: "textColor") ?? .systemGray4
        case .translationColor:  UIColor(named: "translationColor") ?? .yellow
        case .viewBGGrey:  UIColor(named: "ViewBGGrey") ?? .darkGray
        case .walletBgColor:  UIColor(named: "walletBgColor") ?? .darkGray
        case .whiteColor:  UIColor(named: "whiteColor") ?? .white
        case .yellowNew:  UIColor(named: "yellowNew") ?? .yellow
        case .dardGreyBg:  UIColor(named: "DardGreyBg") ?? .darkGray
        case .green:  UIColor(named: "green") ?? .darkGray
        case .readMsgColor:  UIColor(named: "readMsgColor") ?? .systemGreen
        
        }
    }
    
}
