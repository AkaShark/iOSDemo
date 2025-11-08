//
//  ViewController.swift
//  OTGTest
//
//  Created by Sharker on 2025/10/26.
//

import UIKit
import SnapKit
import AVFoundation

class ViewController: UIViewController {
    
//    private lazy var desLabel = {
//        let label = UILabel()
//        label.textColor = .black
//        return label
//    }()
    
    private lazy var logTextView = {
        let textView = UITextView()
        textView.textColor = .black
        textView.backgroundColor = .white
        textView.font = UIFont.systemFont(ofSize: 12)
        textView.isEditable = false
        textView.layer.cornerRadius = 8
        textView.textContainerInset = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
        return textView
    }()
    
    private lazy var refreshButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("🔄 刷新设备列表", for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        button.backgroundColor = UIColor.systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.addTarget(self, action: #selector(refreshButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var clearButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("🗑️ 清空日志", for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        button.backgroundColor = UIColor.systemGray
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.addTarget(self, action: #selector(clearButtonTapped), for: .touchUpInside)
        return button
    }()

    let audioMonitor = AudioDeviceMonitor()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        
        // 设置日志回调
        audioMonitor.logHandler = { [weak self] message in
            self?.appendLog(message)
        }
        
        self.view.addSubview(refreshButton)
        self.view.addSubview(clearButton)
        self.view.addSubview(logTextView)
        
        refreshButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
            make.left.equalToSuperview().offset(20)
            make.height.equalTo(50)
            make.width.equalTo(180)
        }
        
        clearButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
            make.right.equalToSuperview().offset(-20)
            make.height.equalTo(50)
            make.width.equalTo(140)
        }
        
        logTextView.snp.makeConstraints { make in
            make.top.equalTo(refreshButton.snp.bottom).offset(15)
            make.left.equalToSuperview().offset(20)
            make.right.equalToSuperview().offset(-20)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-20)
        }
        
        // 请求麦克风权限并初始化
        requestMicrophonePermission()
    }
    
    private func requestMicrophonePermission() {
        appendLog("正在请求麦克风权限...")
        AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
            DispatchQueue.main.async {
                if granted {
                    self?.appendLog("麦克风权限已授予")
                    self?.initializeAudioMonitoring()
                } else {
                    self?.appendLog("麦克风权限被拒绝")
                }
            }
        }
    }
    
    private func initializeAudioMonitoring() {
        appendLog("开始初始化音频监控...")
        
        // 开始监控音频设备
        audioMonitor.setupAudioSessionMoitoring()
        
        // 检查是否连接 OTG 声卡
        if audioMonitor.isUSBAudioDeviceConnected() {
            appendLog("✅ OTG 声卡已连接")
        } else {
            appendLog("❌ OTG 声卡未连接")
        }
        
        // 打印当前所有音频设备
        audioMonitor.checkCurrentAudioDevices()
    }
    
    @objc private func refreshButtonTapped() {
        appendLog("━━━━━━━━━━━━━━━━━━━━━━")
        appendLog("👆 手动刷新设备列表")
        audioMonitor.checkCurrentAudioDevices()
        
        if audioMonitor.isUSBAudioDeviceConnected() {
            appendLog("✅ OTG 声卡已连接")
        } else {
            appendLog("❌ OTG 声卡未连接")
        }
    }
    
    @objc private func clearButtonTapped() {
        logTextView.text = ""
        appendLog("日志已清空")
    }
    
    private func appendLog(_ message: String) {
        print(message)
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            let timestamp = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium)
            let logMessage = "[\(timestamp)] \(message)\n"
            self.logTextView.text += logMessage
            
            // 自动滚动到底部
            let range = NSRange(location: self.logTextView.text.count, length: 0)
            self.logTextView.scrollRangeToVisible(range)
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }


}

