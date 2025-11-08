//
//  AnimationLayer.swift
//  Animations
//
//  Created by Dmitrii Ivanov on 11/10/2018.
//  Copyright © 2018 DI. All rights reserved.
//

import UIKit

class AnimationLayer: CALayer {

    // MARK: - Properties
    let type: ViewType

    var displaylink: CADisplayLink!

    var x: CGFloat = 0

    var firstColor = UIColor.red.cgColor
    var secondColor = UIColor.yellow.cgColor
    
    // 添加优化相关属性
    private var lastUpdateTime: CFTimeInterval = 0
    private var frameCount: Int = 0
    private var isDrawingScheduled = false


    // MARK: - Lifecycle
    init(type: ViewType) {
        self.type = type
        super.init()

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            self.displaylink = CADisplayLink(target: self, selector: #selector(self.linkTriggered))
            
            // 为unstableCalculation类型设置更保守的帧率
            if self.type == .unstableCalculation {
                if #available(iOS 15.0, *) {
                    self.displaylink.preferredFrameRateRange = CAFrameRateRange(minimum: 10, maximum: 10)
                } else {
                    self.displaylink.preferredFramesPerSecond = 30
                }
            } else if self.type == .optimizedUnstable || self.type == .chunkedCalculation {
                // 优化版本保持高帧率
                if #available(iOS 15.0, *) {
                    self.displaylink.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120)
                } else {
                    self.displaylink.preferredFramesPerSecond = 60
                }
            }
            
            self.displaylink.add(to: .current, forMode: .default)
            RunLoop.current.run()
        }
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(in ctx: CGContext) {
        // 使用Core Graphics绘制，性能更好
        ctx.setFillColor(firstColor)
        let rect1 = CGRect(x: 0, y: 0, width: x, height: bounds.size.height)
        ctx.fill(rect1)

        ctx.setFillColor(secondColor)
        let rect2 = CGRect(x: x, y: 0, width: bounds.size.width - x, height: bounds.size.height)
        ctx.fill(rect2)
        
        // 添加边框以显示区域
        ctx.setStrokeColor(UIColor.black.cgColor)
        ctx.setLineWidth(1.0)
        ctx.stroke(bounds)
    }


    // MARK: - Public

    // MARK: - Private

    @objc func linkTriggered(displaylink: CADisplayLink) {
        let currentTime = CACurrentMediaTime()
        
        // 记录帧率信息
        frameCount += 1
        if currentTime - lastUpdateTime >= 1.0 {
            let fps = Double(frameCount) / (currentTime - lastUpdateTime)
            if frameCount % 60 == 0 { // 每60帧输出一次FPS信息
                NSLog("[\(type)] FPS: \(String(format: "%.1f", fps))")
            }
            lastUpdateTime = currentTime
            frameCount = 0
        }
        
        // 更新动画位置
        x += 1
        if x >= bounds.size.width {
            x = 0
            let col = secondColor
            secondColor = firstColor
            firstColor = col
        }
        
        // 执行计算（如果需要）
        type.doCalculationIfNeeded(link: displaylink)
        
        // 优化绘制调用，避免过度绘制
        scheduleRedraw()
    }
    
    private func scheduleRedraw() {
        guard !isDrawingScheduled else { return }
        isDrawingScheduled = true
        
        DispatchQueue.main.async { [weak self] in
            self?.setNeedsDisplay()
            self?.isDrawingScheduled = false
        }
    }
}
