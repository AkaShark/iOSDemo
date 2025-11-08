//
//  ViewController.swift
//  ImageViewIntrinsic
//
//  Created by Sharker on 2025/7/23.
//

import UIKit
import SnapKit
import SDWebImage

class IntrinsicContentView: UIView {
    override var intrinsicContentSize: CGSize {
        return CGSize(width: 88, height: 88)
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .red
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

class IntrinsicImageView: UIImageView {
    public func sd_setImageIntrinsic(_ url: String) {
        self.sd_setImage(with: URL(string: url)) { [weak self] image, error, type, url in
            guard let self = self else { return }
            self.invalidateIntrinsicContentSize()
        }
    }
}

class ViewController: UIViewController {
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.sd_setImage(with: URL(string: "https://ali-imv.static.yximgs.com/bs2/upload-imvstore/2397037294696649394.png"), placeholderImage: nil, options: .fromLoaderOnly, context: [
                .storeCacheType: SDImageCacheType.none.rawValue
            ]
        )
        return imageView
    }()
    
    private lazy var intrinsicView: UIView = {
        let view = IntrinsicContentView()
        return view
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
//        view.addSubview(intrinsicView)
//        intrinsicView.snp.makeConstraints { make in
//            make.center.equalToSuperview()
//        }
        
    }


}

