//
//  ViewController.swift
//  RxSwiftDemo
//
//  Created by Sharker on 2025/10/5.
//

import UIKit
import SnapKit
import RxSwift
import RxGesture
import RxCocoa

class ViewController: UIViewController {

    private let disposedBag = DisposeBag()
    
    private var intObserver: AnyObserver<Int>?
    
    private var value: Int = 0
    
    private lazy var intObservable: Observable<Int> = {
        let observable = Observable<Int>.create { [weak self] observer in
            self?.intObserver = observer
            return Disposables.create()
        }
        return observable
    }()
    
    private lazy var textField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "测试"
        return textField
    }()
    
    private lazy var textField1: UITextField = {
        let textField = UITextField()
        textField.placeholder = "测试1"
        return textField
    }()
    
    private let intSubject: PublishSubject<Int> = PublishSubject()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        bind()
        let label = UILabel()
        label.text = "Hello RxSwift"
        view.addSubview(label)
        
        label.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        view.addSubview(textField)
        textField.snp.makeConstraints { make in
            make.top.equalTo(label.snp.bottom).offset(20)
            make.left.equalToSuperview().offset(50)
            make.right.equalToSuperview().offset(-50)
            make.height.equalTo(20)
        }
        
        view.addSubview(textField1)
        textField1.snp.makeConstraints { make in
            make.top.equalTo(textField.snp.bottom).offset(20)
            make.left.equalToSuperview().offset(50)
            make.right.equalToSuperview().offset(-50)
            make.height.equalTo(20)
        }
        
        label.rx.tapGesture().when(.recognized).bind { [weak self] tap in
            guard let self = self else { return }
            self.intObserver?.onNext(value)
            value += 1
            
        }.disposed(by: disposedBag)
        
//        let subject = BehaviorSubject(value: "初始值")
//        subject.subscribe(onNext: { print("收到: \($0)") })
//        subject.onNext("新值")
        
        intObservable.bind(to: intSubject).disposed(by: disposedBag)
        intSubject.subscribe {
            print("int Subject " + String($0))
        }.disposed(by: disposedBag)
        
        /*
         闭包定义
         { (参数名: 参数类型) -> 返回值类型 in
             // 闭包体
             return 某个值
         }
         */
        textField.rx.text.orEmpty
            .map{$0.trimmingCharacters(in: .whitespaces)}
            .filter{!$0.isEmpty}
            .debounce(.microseconds(500), scheduler: MainScheduler.instance)
            .distinctUntilChanged()
            .flatMapFirst({ [weak self] query -> Observable<String> in
            guard let self = self else { return Observable.empty() }
            return self.searchAPI(query: query)
        })
        .bind(to: label.rx.text)
        .disposed(by: disposedBag)
        
        Observable.zip  (textField.rx.text.orEmpty, textField1.rx.text.orEmpty)
            .filter{!$0.isEmpty && !$1.isEmpty}
            .bind(onNext: { value1, value2 in
                print("text", value1, value2)
            })
            .disposed(by: disposedBag)
            
        
    }
    
    private func fetchUser() -> Single<Int> {
        return Single.create { observer in
            return Disposables.create()
        }
    }
    
    private func searchAPI(query: String) -> Observable<String> {
        return Observable.create { observer in
            observer.onNext("mock search " + query)
            DispatchQueue.global().asyncAfter(deadline: .now() + 3) {
                observer.onCompleted()
            }
            return Disposables.create()
        }
    }
    
    private func bind() {
        let _ = intObservable.subscribe { value in
            print(value)
        } onCompleted: {
            print("complete")
        }.disposed(by: disposedBag)
        
        intObservable.bind { value in
            print("1" + String(value))
        }.disposed(by: disposedBag)
    }


}

