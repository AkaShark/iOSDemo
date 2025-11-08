//
//  AudioDeviceMonitor.swift
//  OTGTest
//
//  Created by Sharker on 2025/10/26.
//
//  功能：监控音频设备，智能识别 OTG 声卡与普通 USB 耳机
//

import Foundation
import AVFoundation

// MARK: - AudioDeviceMonitor

/// 音频设备监控器
/// 负责：
/// 1. 监听音频路由变化
/// 2. 识别和区分 OTG 声卡与 USB 耳机
/// 3. 提供详细的设备信息日志
class AudioDeviceMonitor {
    
    // MARK: - Public Properties
    
    /// 日志输出回调
    var logHandler: ((String) -> Void)?
    
    /// OTG 识别阈值（默认 5 分）
    /// 得分 >= 此值时判定为 OTG 声卡，可根据实际情况调整
    var otgScoreThreshold: Int = 5
    
    /// 是否显示详细的打分日志（默认开启）
    var showScoringDetails: Bool = true
    
    /// 是否显示详细的设备特征信息（用于调试，默认关闭）
    var showDetailedDeviceInfo: Bool = true
    
    // MARK: - Setup
    
    /// 初始化音频会话监控
    /// 配置音频会话并注册路由变化监听
    func setupAudioSessionMoitoring() {
        let audioSession = AVAudioSession.sharedInstance()
        do {
            log("正在配置音频会话...")
            
            // 设置音频类别：录音+播放，支持蓝牙和 USB 音频
            try audioSession.setCategory(
                .playAndRecord,
                mode: .default,
                options: [.allowBluetooth, .allowBluetoothA2DP, .defaultToSpeaker]
            )
            
            // 激活音频会话
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
            log("音频会话已激活")
            
            // 注册路由变化监听器
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(audioRouteChanged),
                name: AVAudioSession.routeChangeNotification,
                object: audioSession
            )
            log("已注册音频路由变化监听器")
            
        } catch {
            log("❌ 设置音频会话失败: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Device Detection
    
    /// 检测当前是否连接了 OTG 声卡
    /// - Returns: true 表示已连接 OTG 声卡
    func isUSBAudioDeviceConnected() -> Bool {
        let currentRoute = AVAudioSession.sharedInstance().currentRoute
        
        // 检查输入和输出设备中是否有 OTG 设备
        let hasOTGInput = currentRoute.inputs.contains { isOTGDevice($0) }
        let hasOTGOutput = currentRoute.outputs.contains { isOTGDevice($0) }
        
        return hasOTGInput || hasOTGOutput
    }
    
    /// 检查并输出当前所有音频设备信息
    func checkCurrentAudioDevices() {
        let currentRoute = AVAudioSession.sharedInstance().currentRoute
        
        log("━━━━━━━━━━━━━━━━━━━━━━")
        log("📋 当前音频路由信息")
        log("━━━━━━━━━━━━━━━━━━━━━━")
        
        // 检查输入设备
        logDevices(currentRoute.inputs, type: "输入", icon: "🎤")
        
        // 检查输出设备
        logDevices(currentRoute.outputs, type: "输出", icon: "🔊")
        
        log("━━━━━━━━━━━━━━━━━━━━━━")
    }
    
    // MARK: - Route Change Notification
    
    /// 音频路由变化通知处理
    @objc private func audioRouteChanged(_ notification: Notification) {
        log("🔔 收到音频路由变化通知")
        
        // 解析变化原因
        if let reason = extractRouteChangeReason(from: notification) {
            log("📱 路由变化原因: \(reason)")
        }
        
        // 检查当前设备
        checkCurrentAudioDevices()
    }
    
    // MARK: - Private Methods - Logging
    
    /// 输出日志
    private func log(_ message: String) {
        logHandler?(message)
    }
    
    /// 输出设备列表日志
    private func logDevices(_ devices: [AVAudioSessionPortDescription], type: String, icon: String) {
        if devices.isEmpty {
            log("⚠️ 没有\(type)设备")
            return
        }
        
        log("\(icon) \(type)设备数量: \(devices.count)")
        for (index, device) in devices.enumerated() {
            log("  [\(index + 1)] \(type)设备:")
            log("    📛 名称: \(device.portName)")
            log("    🔌 类型: \(device.portType.rawValue)")
            log("    🆔 UID: \(device.uid)")
            
            // OTG 检测
            let isOTG = isOTGDevice(device)
            if isOTG {
                log("    ✅ 检测到 OTG 声卡\(type)!")
            }
            
            // 详细信息（可选）
            if showDetailedDeviceInfo {
                logDetailedDeviceInfo(for: device)
            }
        }
    }
    
    /// 输出详细的设备特征信息（调试用）
    private func logDetailedDeviceInfo(for port: AVAudioSessionPortDescription) {
        log("      ── 详细特征 ──")
        
        // 数据源信息
        if let dataSources = port.dataSources, !dataSources.isEmpty {
            log("        数据源 (\(dataSources.count) 个):")
            for (index, dataSource) in dataSources.enumerated() {
                var info = "[\(index + 1)] \(dataSource.dataSourceName)"
                if let patterns = dataSource.supportedPolarPatterns, !patterns.isEmpty {
                    let patternNames = patterns.map { $0.rawValue }.joined(separator: ", ")
                    info += " [极性: \(patternNames)]"
                }
                log("          \(info)")
            }
        }
        
        // 声道信息
        if let channels = port.channels, !channels.isEmpty {
            log("        声道 (\(channels.count) 个):")
            for (index, channel) in channels.enumerated() {
                log("          [\(index + 1)] \(channel.channelName) (编号: \(channel.channelNumber), 标签: \(channel.channelLabel))")
            }
        }
    }
    
    /// 提取路由变化原因
    private func extractRouteChangeReason(from notification: Notification) -> String? {
        guard let userInfo = notification.userInfo,
              let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else {
            return nil
        }
        
        switch reason {
        case .newDeviceAvailable: return "新设备已连接"
        case .oldDeviceUnavailable: return "设备已断开"
        case .categoryChange: return "音频类别改变"
        case .override: return "音频被覆盖"
        case .wakeFromSleep: return "从睡眠唤醒"
        case .noSuitableRouteForCategory: return "没有合适的路由"
        case .routeConfigurationChange: return "路由配置改变"
        default: return "其他原因 (rawValue: \(reasonValue))"
        }
    }
    
    // MARK: - Private Methods - OTG Detection
    
    /// 判断设备是否为内置设备
    private func isBuiltInDevice(_ port: AVAudioSessionPortDescription) -> Bool {
        let uid = port.uid.lowercased()
        
        // 检查 UID 关键字
        let builtInKeywords = ["built-in", "builtin", "speaker", "receiver"]
        if builtInKeywords.contains(where: { uid.contains($0) }) {
            return true
        }
        
        // 检查端口类型
        switch port.portType {
        case .builtInMic, .builtInSpeaker, .builtInReceiver:
            return true
        default:
            return false
        }
    }
    
    /// 判断是否为 OTG/USB 声卡（基于多维度打分）
    private func isOTGDevice(_ port: AVAudioSessionPortDescription) -> Bool {
        let (isOTG, score, details) = calculateOTGScore(for: port)
        
        // 输出打分详情
        if showScoringDetails && (score != 0 || !details.isEmpty) {
            log("      🔍 OTG 识别打分: \(score) 分 → \(isOTG ? "✅ 声卡" : "❌ 非声卡")")
            details.forEach { log("        • \($0)") }
        }
        
        return isOTG
    }
    
    /// 计算设备的 OTG 声卡得分（核心算法）
    /// - Returns: (是否为OTG, 总分, 打分详情)
    private func calculateOTGScore(for port: AVAudioSessionPortDescription) -> (Bool, Int, [String]) {
        var score = 0
        var details: [String] = []
        let uid = port.uid.lowercased()
        let portName = port.portName.lowercased()
        
        // 1️⃣ 端口类型判断（权重最高）
        score += evaluatePortType(port.portType, details: &details)
        
        // 2️⃣ 声道数量判断
        if let channels = port.channels {
            score += evaluateChannelCount(channels.count, details: &details)
        }
        
////        // 3️⃣ 数据源分析（专业设备特征）
//        if let dataSources = port.dataSources {
//            score += evaluateDataSources(dataSources, details: &details)
//        }
        
        // 4️⃣ 设备名称分析
        score += evaluateDeviceName(portName: portName, uid: uid, details: &details)
        
        // 5️⃣ USB 连接判断
        if uid.contains("usb") {
            score += 1
            details.append("UID 包含 USB 标识: +1 分")
        }
        
        // 6️⃣ 输入输出配对检测
        if checkForMatchingInputOutput(uid: uid) {
            score += 3
            details.append("检测到配对的输入/输出设备: +3 分（声卡特征）")
        }
        
        // 7️⃣ 内置设备排除（强制）
        if isBuiltInDevice(port) {
            score -= 10
            details.append("内置设备: -10 分（强制排除）")
        }
        
        // 最终判断
        details.append("────────────────────")
        details.append("总分: \(score) 分（阈值: ≥\(otgScoreThreshold)）")
        
        let isOTG = score >= otgScoreThreshold
        return (isOTG, score, details)
    }
    
    // MARK: - Private Methods - Scoring Helpers
    
    /// 评估端口类型得分
    private func evaluatePortType(_ portType: AVAudioSession.Port, details: inout [String]) -> Int {
        switch portType {
        case .usbAudio:
            details.append("端口类型 .usbAudio: +10 分（明确的 USB 音频接口）")
            return 10
        case .headphones:
            details.append("端口类型 .headphones: -5 分（通常是耳机）")
            return -5
        case .headsetMic:
            details.append("端口类型 .headsetMic: 0 分（需进一步判断）")
            return 0
        default:
            details.append("端口类型 \(portType.rawValue): 0 分")
            return 0
        }
    }
    
    /// 评估声道数量得分
    private func evaluateChannelCount(_ count: Int, details: inout [String]) -> Int {
        if count >= 4 {
            details.append("声道数量 \(count): +4 分（专业多声道）")
            return 4
        } else if count >= 2 {
            details.append("声道数量 \(count): +1 分（标准立体声）")
            return 1
        } else {
            details.append("声道数量 \(count): 0 分")
            return 0
        }
    }
    
    
    /// 评估设备名称得分
    private func evaluateDeviceName(portName: String, uid: String, details: inout [String]) -> Int {
        var score = 0
        
        // 专业声卡品牌/关键词
        let audioBrands = [
            "focusrite", "presonus", "behringer", "m-audio", "steinberg",
            "roland", "yamaha", "motu", "rme", "apogee", "audient", "arturia",
            "scarlett", "interface", "audio interface", "audiobox"
        ]
        if audioBrands.contains(where: { portName.contains($0) || uid.contains($0) }) {
            score += 5
            details.append("设备名称包含专业品牌/关键词: +5 分")
        }
        
        // 耳机品牌/关键词
        let headphoneBrands = [
            "headphone", "headset", "earphone", "earbud", "airpods",
            "jbl", "sony", "bose", "beats", "sennheiser", "audio-technica",
            "akg", "beyerdynamic"
        ]
        if headphoneBrands.contains(where: { portName.contains($0) || uid.contains($0) }) {
            score -= 4
            details.append("设备名称包含耳机品牌/关键词: -4 分")
        }
        
        return score
    }
    
    /// 检查是否有配对的输入/输出设备（声卡通常同时有输入输出）
    private func checkForMatchingInputOutput(uid: String) -> Bool {
        let currentRoute = AVAudioSession.sharedInstance().currentRoute
        
        // 提取 UID 的核心部分（去掉 input/output 后缀）
        let coreUID = uid
            .replacingOccurrences(of: "-input", with: "")
            .replacingOccurrences(of: "-output", with: "")
            .replacingOccurrences(of: "input", with: "")
            .replacingOccurrences(of: "output", with: "")
        
        // 检查是否有相似的 UID 在输入和输出中都存在
        let inputUIDs = currentRoute.inputs.map { $0.uid.lowercased() }
        let outputUIDs = currentRoute.outputs.map { $0.uid.lowercased() }
        
        let hasMatchingInput = inputUIDs.contains { $0.contains(coreUID) || coreUID.contains($0) }
        let hasMatchingOutput = outputUIDs.contains { $0.contains(coreUID) || coreUID.contains($0) }
        
        return hasMatchingInput && hasMatchingOutput
    }
}
