//
//  UIColor+Hex.swift
//  StockExample
//
//  Created by mac on 12/9/26.
//

import UIKit

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        precondition(hex <= 0xFF_FF_FF, "Expected a six-digit RGB hex value")

        let red = CGFloat((hex >> 16) & 0xFF) / 255
        let green = CGFloat((hex >> 8) & 0xFF) / 255
        let blue = CGFloat(hex & 0xFF) / 255

        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
}
