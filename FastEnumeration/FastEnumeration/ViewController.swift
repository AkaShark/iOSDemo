//
//  ViewController.swift
//  FastEnumeration
//
//  Created by Sharker on 2025/6/2.
//

import UIKit


class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
//        let map = ["key1": "value1", "key2": "value2"]
//        let arr = [map, map]
//        
        
        let range = RangeEnum(length: 10)
        for i in range {
            if let index = i as? Int, index > 5 {
                break
            } else {
                print(i)
            }
        } 
        print(range.allObjects)
        
    }


}

