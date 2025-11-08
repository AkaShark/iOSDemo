//
//  ViewController.swift
//  Animations
//
//  Created by Dmitrii Ivanov on 11/10/2018.
//  Copyright © 2018 DI. All rights reserved.
//

import UIKit

class ViewController: UIViewController {

    var displaylink: CADisplayLink!

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
    }

    // MARK: - Privat
    private func setupViews() {
        let regularLabel = setupLabel(text: "Regular", topViewAnchor: view.safeAreaLayoutGuide.topAnchor)
        let regularView = setupAnimationView(type: .regular, topViewAnchor: regularLabel.bottomAnchor)

        let unstableLabel = setupLabel(text: "Unstable calculation (卡顿版本)", topViewAnchor: regularView.bottomAnchor)
        let unstableView = setupAnimationView(type: .unstableCalculation, topViewAnchor: unstableLabel.bottomAnchor)
        
        let optimizedLabel = setupLabel(text: "Optimized unstable (后台队列优化)", topViewAnchor: unstableView.bottomAnchor)
        let optimizedView = setupAnimationView(type: .optimizedUnstable, topViewAnchor: optimizedLabel.bottomAnchor)
        
        let chunkedLabel = setupLabel(text: "Chunked calculation (分块计算优化)", topViewAnchor: optimizedView.bottomAnchor)
        let chunkedView = setupAnimationView(type: .chunkedCalculation, topViewAnchor: chunkedLabel.bottomAnchor)
        
        let heavyLabel = setupLabel(text: "Heavy calculation (持续卡顿)", topViewAnchor: chunkedView.bottomAnchor)
        let _ = setupAnimationView(type: .heavyCalculation, topViewAnchor: heavyLabel.bottomAnchor)
    }

    private func setupLabel(text: String, topViewAnchor: NSLayoutYAxisAnchor) -> UILabel {
        let label = UILabel(forAutoLayout: ())
        label.text = text
        label.font = UIFont.systemFont(ofSize: 14)
        label.numberOfLines = 0
        view.addSubview(label)
        label.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16).isActive = true
        label.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16).isActive = true
        label.topAnchor.constraint(equalTo: topViewAnchor, constant: 20).isActive = true
        return label
    }

    private func setupAnimationView(type: ViewType, topViewAnchor: NSLayoutYAxisAnchor) -> UIView {
        let animationView = AnimationView(type: type)
        view.addSubview(animationView)
        animationView.topAnchor.constraint(equalTo: topViewAnchor, constant: 8).isActive = true
        animationView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor).isActive = true
        animationView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor).isActive = true
        animationView.heightAnchor.constraint(equalToConstant: 60).isActive = true
        return animationView
    }
}

