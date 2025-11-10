//
//  ViewController.swift
//  PreventScreenshotDemo
//
//  Created by Sharker on 2025/11/8.
//

import UIKit

class SecureView: UIView {
    private lazy var textField: UITextField = {
        let view = UITextField()
        view.backgroundColor = .green
        view.isSecureTextEntry = true
        return view
    }()
    
    public var secureView: UIView? {
        get {
            textField.subviews.first
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        textField.frame = CGRectMake(10, 10, self.bounds.size.width - 20, self.bounds.size.height - 20)
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.addSubview(textField)
        
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    public func reginFirstReponder() {
        textField.resignFirstResponder()
    }
}

class ViewController: UIViewController {
    
    private lazy var secureView: SecureView = {
        let view = SecureView(frame: CGRectMake(100, 100, 200, 200))
        view.backgroundColor = .red
        return view
    }()
    
    private lazy var contentView: UIView = {
        let view = UIView(frame: CGRectMake(20, 20, 140, 140))
        view.backgroundColor = .blue
        return view
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        
        view.addSubview(secureView)
        secureView.secureView?.addSubview(contentView)
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        secureView.reginFirstReponder()
    }
    
}

