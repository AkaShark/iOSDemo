//
//  DisplayLinkTest.swift
//  DisplayLinkDemo
//
//  Created by Sharker on 2025/6/5.
//

import UIKit

enum LinkType {
    case regular
    case cal
    
    func cal(displayLink: CADisplayLink) {
        switch self {
        case .regular:
            regular(displayLink: displayLink)
        case .cal:
            doHeavyCalculation(link: displayLink)
        }
    }
    
    func regular(displayLink: CADisplayLink) {
//        NSLog("targetTS: %@  currentTS: %@ thread:%@", displayLink.targetTimestamp, CACurrentMediaTime(), Thread.current)
    }
    
    func doHeavyCalculation(link: CADisplayLink) {
        print("currentTimestamp: \(CACurrentMediaTime()) timestamp:\(link.timestamp) targetTimestamp:\(link.targetTimestamp) duration:\(link.duration)")
        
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
}

class DisplayLinkTest {
    
    let type: LinkType
    private var displayLink: CADisplayLink!
    
    init(type: LinkType) {
        self.type = type
        DispatchQueue.global().async {
            self.displayLink = CADisplayLink(target: self, selector: #selector(self.test))
            self.displayLink.add(to: .current, forMode: .default)
            RunLoop.current.run()
        }
    }
    
    @objc private func test(display: CADisplayLink) {
        type.cal(displayLink: display)
    }
}
