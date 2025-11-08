//
//  ViewController.swift
//  MethodDispatchDemo
//
//  Created by Sharker on 2025/7/26.
//

import UIKit

protocol Animation {
    func eat()
}

extension Animation {
    func eat() {
        print("吃")
    }
    
    func sleep() {
        print("睡觉")
    }
}

class Cat: Animation {
    func eat() {
        print("吃鱼")
    }
    
    func sleep() {
        print("猫睡觉")
    }
}

class Vehicle {
    func run() {
        print("Vehicle run")
    }
    func stop() {
        print("Vehicle stop")
    }
}

class Car: Vehicle {
    override func run() {
        print("Car run")
    }
}

class Truck: Vehicle {
    override func run() {
        print("Truck run")
    }
}

final class Keyboard {
    func tick() {
        print("xxx")
    }
}

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        
//        let cat: Cat = Cat()
//        cat.eat()
//        cat.sleep()
        
        let car: Vehicle = Car()
        car.stop()
    }


}

