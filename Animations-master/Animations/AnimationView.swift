//
//  AnimationView.swift
//  Animations
//
//  Created by Dmitrii Ivanov on 11/10/2018.
//  Copyright © 2018 DI. All rights reserved.
//

import UIKit

class AnimationView: UIView {

    var alayer: AnimationLayer!

    init(type: ViewType) {
        super.init(frame: CGRect.zero)
        translatesAutoresizingMaskIntoConstraints = false
        self.alayer = AnimationLayer(type: type)
        layer.addSublayer(alayer)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        alayer.frame = bounds
    }
}


enum ViewType {
    
    case regular
    case heavyCalculation
    case unstableCalculation
    case optimizedUnstable
    case chunkedCalculation
    
    // 添加计算状态管理
    private static var calculationQueue = DispatchQueue(label: "calculation.queue", qos: .utility)
    private static var isCalculating = false
    private static var calculationProgress: Double = 0.0

    func doCalculationIfNeeded(link: CADisplayLink) {
        switch self {
        case .heavyCalculation:
            doHeavyCalculation(link: link)
        case .unstableCalculation:
            if Int.random(in: 1...3) % 3 == 0 {
                doHeavyCalculation(link: link)
            }
        case .optimizedUnstable:
            // 优化版本：使用后台队列
            doOptimizedCalculation(link: link)
        case .chunkedCalculation:
            // 分块计算版本：限制每帧的计算量
            doChunkedCalculation(link: link)
        default:
            return
        }
    }

    private func doHeavyCalculation(link: CADisplayLink) {
        var sqrtSum = 0.0
        NSLog("calculation started")
        var logged = false
        for i in 0 ..< 400_000 {
            sqrtSum += sqrt(Double(i))
            if (CACurrentMediaTime() >= link.targetTimestamp) {
                if !logged {
                    NSLog("\t took longer than 1 frame")
                    logged = true
                }
            }
        }
        NSLog("\t\t calculation finished")
    }
    
    // 优化方案1：后台队列计算
    private func doOptimizedCalculation(link: CADisplayLink) {
        // 只有在没有进行计算时才触发新的计算
        if !Self.isCalculating && Int.random(in: 1...3) % 3 == 0 {
            Self.isCalculating = true
            NSLog("optimized calculation started (background)")
            
            Self.calculationQueue.async {
                var sqrtSum = 0.0
                for i in 0 ..< 400_000 {
                    sqrtSum += sqrt(Double(i))
                    // 每1000次迭代检查一次是否需要继续
                    if i % 1000 == 0 {
                        // 可以在这里添加取消逻辑
                    }
                }
                
                DispatchQueue.main.async {
                    NSLog("optimized calculation finished")
                    Self.isCalculating = false
                }
            }
        }
    }
    
    // 优化方案2：分块计算，限制每帧执行时间
    private func doChunkedCalculation(link: CADisplayLink) {
        if Int.random(in: 1...3) % 3 == 0 {
            NSLog("chunked calculation started")
            let startTime = CACurrentMediaTime()
            let maxFrameTime = 1.0 / 60.0 * 0.8 // 80%的帧时间预算
            
            var sqrtSum = 0.0
            var i = Int(Self.calculationProgress * 400_000)
            let endIndex = 400_000
            
            while i < endIndex {
                sqrtSum += sqrt(Double(i))
                i += 1
                
                // 每100次迭代检查时间
                if i % 100 == 0 {
                    let currentTime = CACurrentMediaTime()
                    if (currentTime - startTime) > maxFrameTime {
                        // 超时，保存进度并在下一帧继续
                        Self.calculationProgress = Double(i) / Double(endIndex)
                        NSLog("\t chunked calculation paused at \(Int(Self.calculationProgress * 100))%")
                        return
                    }
                }
            }
            
            // 计算完成
            Self.calculationProgress = 0.0
            NSLog("\t chunked calculation finished")
        }
    }
}
