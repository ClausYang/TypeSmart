import SwiftUI
import AppKit
import AVFoundation
import Speech

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var hotkeyManager: HotkeyManager?
    var audioRecorder: AudioRecorder?
    var volumeWindow: VolumeWindow?  // 改用 VolumeWindow
    var settingsWindow: NSWindow?  // 设置窗口
    var isRecording = false
    var recordingURL: URL?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // ... (省略之前的代码)
        NSApp.setActivationPolicy(.accessory)
        
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "mic.fill", accessibilityDescription: "TypeSmart")
            button.image?.isTemplate = true
        }
        
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "状态: 就绪", action: nil, keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "设置...", action: #selector(openSettings), keyEquivalent: ","))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "退出", action: #selector(quit), keyEquivalent: "q"))
        statusItem?.menu = menu
        
        // 初始化服务
        audioRecorder = AudioRecorder()
        volumeWindow = VolumeWindow()  // 初始化音量窗口
        
        // 绑定音量回调
        audioRecorder?.onVolumeUpdate = { [weak self] volume in
            self?.volumeWindow?.updateProgress(volume)
        }
        
        // ... (剩余代码)
        hotkeyManager = HotkeyManager()
        hotkeyManager?.onKeyDown = { [weak self] in
            self?.startRecording()
        }
        hotkeyManager?.onKeyUp = { [weak self] in
            self?.stopRecording()
        }
        
        requestPermissions()
    }
    
    func requestPermissions() {
        // 请求麦克风权限
        AVCaptureDevice.requestAccess(for: .audio) { granted in
            if granted {
                print("麦克风权限已授予")
            } else {
                print("麦克风权限被拒绝")
            }
        }
        
        // 请求语音识别权限
        SFSpeechRecognizer.requestAuthorization { status in
            if status == .authorized {
                print("语音识别权限已授予")
            }
        }
    }
    
    @objc func openSettings() {
        // 如果窗口已存在,直接显示
        if let window = settingsWindow {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }
        
        // 创建设置视图
        let settingsView = SettingsView()
        let hostingController = NSHostingController(rootView: settingsView)
        
        // 创建窗口
        let window = NSWindow(contentViewController: hostingController)
        window.title = "TypeSmart 设置"
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.center()
        window.setFrameAutosaveName("SettingsWindow")
        
        // 保存窗口引用
        settingsWindow = window
        
        // 显示窗口
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    @objc func quit() {
        NSApplication.shared.terminate(nil)
    }
    
    func startRecording() {
        guard !isRecording else { return }
        
        statusItem?.button?.image = NSImage(systemSymbolName: "record.circle.fill", accessibilityDescription: "Recording")
        NSSound(named: "Tink")?.play()
        
        recordingURL = audioRecorder?.startRecording()
        isRecording = true
        
        // 显示音量条
        volumeWindow?.switchToVolumeMode()
        volumeWindow?.orderFront(nil)
    }
    
    func stopRecording() {
        guard isRecording else { return }
        
        audioRecorder?.stopRecording()
        isRecording = false
        
        // 隐藏音量条
        volumeWindow?.orderOut(nil)
        
        statusItem?.button?.image = NSImage(systemSymbolName: "hourglass", accessibilityDescription: "Processing")
        NSSound(named: "Pop")?.play()
        
        if let url = recordingURL {
            Task {
                await processAudio(url: url)
            }
        }
    }
    
    func processAudio(url: URL) async {
        // 切换到思考模式
        await MainActor.run {
            volumeWindow?.switchToThinkingMode()
            volumeWindow?.orderFront(nil)
        }
        
        // 启动进度模拟
        let progressTask = Task {
            for i in 0..<19 {
                let currentProgress = Float(i) * 0.05
                try? await Task.sleep(nanoseconds: 100_000_000) // 0.1秒
                await MainActor.run {
                    self.volumeWindow?.updateProgress(currentProgress)
                }
                if Task.isCancelled { break }
            }
        }
        
        do {
            // 1. 语音识别
            let recognizer = SpeechRecognizer()
            let rawText = try await recognizer.recognize(audioURL: url)
            print("识别结果: \(rawText)")
            
            // 更新进度到 50%
            await MainActor.run {
                volumeWindow?.updateProgress(0.5)
            }
            
            // 2. LLM 优化
            let llmService = LLMService()
            let refinedText = try await llmService.refineText(rawText)
            print("优化结果: \(refinedText)")
            
            // 更新进度到 90%
            await MainActor.run {
                volumeWindow?.updateProgress(0.9)
            }
            
            // 3. 输入文本
            await TextInputService.shared.pasteText(refinedText)
            
            // 完成，进度到 100%
            await MainActor.run {
                volumeWindow?.updateProgress(1.0)
            }
            
            // 稍等一下让用户看到完成状态
            try? await Task.sleep(nanoseconds: 300_000_000) // 0.3秒
            
            // 取消进度任务
            progressTask.cancel()
            
            // 隐藏窗口并重置图标
            await MainActor.run {
                volumeWindow?.orderOut(nil)
                statusItem?.button?.image = NSImage(systemSymbolName: "mic.fill", accessibilityDescription: "TypeSmart")
            }
            
            // 删除临时文件
            try? FileManager.default.removeItem(at: url)
        } catch {
            print("处理错误: \(error)")
            progressTask.cancel()
            await MainActor.run {
                volumeWindow?.orderOut(nil)
                statusItem?.button?.image = NSImage(systemSymbolName: "mic.fill", accessibilityDescription: "TypeSmart")
            }
        }
    }
}
