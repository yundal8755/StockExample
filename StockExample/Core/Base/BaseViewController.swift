//
//  BaseViewController.swift
//  StockExample
//
//  Created by yundal on 12/16/26.
//

import UIKit

class BaseViewController: UIViewController {

    override init(nibName: String? = nil, bundle: Bundle? = nil) {
        super.init(nibName: nibName, bundle: bundle)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

}
