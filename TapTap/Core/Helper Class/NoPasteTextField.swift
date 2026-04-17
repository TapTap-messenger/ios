//
//  NoPasteTextField.swift
//  TapTap
//
//  Created by cqlm2 on 14/07/25.
//

import Foundation
import UIKit

class NoPasteTextField: UITextField {
    
    override func buildMenu(with builder: UIMenuBuilder) {
        if #available(iOS 17.0, *) {
            builder.remove(menu: .autoFill)
            
        }
        super.buildMenu(with: builder)
    }
    
    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        if #available(iOS 16.0, *) {
            if action == #selector(UIResponderStandardEditActions.paste(_:)) || action == #selector(UIResponderStandardEditActions.cut(_:)) || action == #selector(UIResponderStandardEditActions.copy(_:)) || action == #selector(UIResponderStandardEditActions.select(_:)) || action == #selector(UIResponderStandardEditActions.selectAll(_:)) || action == #selector(UIResponderStandardEditActions.findAndReplace(_:)) || action == #selector(UIResponderStandardEditActions.pasteAndSearch(_:)) || action == #selector(UIResponderStandardEditActions.pasteAndGo(_:)) || action == #selector(UIResponderStandardEditActions.pasteAndMatchStyle(_:)) || action == #selector(UIResponderStandardEditActions.rename(_:)) ||
                action == #selector(paste(_:)) {
                return false
            }
        } else {
            // Fallback on earlier versions
        }
        return super.canPerformAction(action, withSender: sender)
    }
}
