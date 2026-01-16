import AppKit

class VolumeWindow: NSWindow {
    private var progressView: ProgressBarView!
    private var label: NSTextField?
    private var containerView: NSVisualEffectView!
    
    enum Mode {
        case volume
        case thinking
    }
    
    private var currentMode: Mode = .volume
    
    override init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing backingStoreType: NSWindow.BackingStoreType, defer flag: Bool) {
        // 更小更精致的尺寸
        let rect = NSRect(x: 0, y: 0, width: 180, height: 32)
        super.init(contentRect: rect, styleMask: [.borderless], backing: .buffered, defer: false)
        
        self.level = .floating
        self.backgroundColor = .clear
        self.isOpaque = false
        self.hasShadow = true
        self.ignoresMouseEvents = true
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        
        setupUI()
        positionWindow()
    }
    
    convenience init() {
        self.init(contentRect: .zero, styleMask: [.borderless], backing: .buffered, defer: false)
    }
    
    private func positionWindow() {
        if let screen = NSScreen.main {
            let screenRect = screen.visibleFrame
            let x = screenRect.midX - 90  // 180/2
            let y = screenRect.minY + 40
            self.setFrameOrigin(NSPoint(x: x, y: y))
        }
    }
    
    private func setupUI() {
        // 使用 NSVisualEffectView 实现液态玻璃效果
        containerView = NSVisualEffectView(frame: self.contentView!.bounds)
        containerView.material = .hudWindow
        containerView.blendingMode = .behindWindow
        containerView.state = .active
        containerView.wantsLayer = true
        containerView.layer?.cornerRadius = 16
        containerView.layer?.masksToBounds = true
        
        // 进度条 - 更小更精致
        progressView = ProgressBarView(frame: NSRect(x: 12, y: 12, width: 156, height: 4))
        containerView.addSubview(progressView)
        
        self.contentView = containerView
    }
    
    func switchToVolumeMode() {
        currentMode = .volume
        label?.removeFromSuperview()
        label = nil
        
        // 调整窗口高度
        var frame = self.frame
        frame.size.height = 28
        self.setFrame(frame, display: true, animate: false)
        
        // 重新定位进度条
        progressView.frame = NSRect(x: 12, y: 10, width: 156, height: 4)
        progressView.setColor(NSColor.systemGreen)
    }
    
    func switchToThinkingMode() {
        currentMode = .thinking
        
        // 调整窗口高度以容纳文字
        var frame = self.frame
        frame.size.height = 40
        self.setFrame(frame, display: true, animate: false)
        
        // 添加 "Thinking..." 标签
        if label == nil {
            label = NSTextField(frame: NSRect(x: 12, y: 22, width: 156, height: 14))
            label?.stringValue = "Thinking..."
            label?.isEditable = false
            label?.isBordered = false
            label?.backgroundColor = .clear
            label?.textColor = .white.withAlphaComponent(0.9)
            label?.alignment = .center
            label?.font = NSFont.systemFont(ofSize: 10, weight: .medium)
            containerView.addSubview(label!)
        }
        
        // 重新定位进度条
        progressView.frame = NSRect(x: 12, y: 6, width: 156, height: 4)
        progressView.setColor(NSColor.systemBlue)  // 苹果蓝色
        progressView.setProgress(0.0)  // 重置进度
    }
    
    func updateProgress(_ progress: Float) {
        progressView.setProgress(progress)
    }
}

// 自定义进度条视图 - 液态玻璃风格
class ProgressBarView: NSView {
    private var progress: Float = 0.0
    private var color: NSColor = .systemGreen
    
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        self.wantsLayer = true
        self.layer?.cornerRadius = 2
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setProgress(_ progress: Float) {
        let newProgress = min(max(progress, 0.0), 1.0)
        // 确保进度只增不减（thinking 模式）
        if newProgress >= self.progress {
            self.progress = newProgress
            self.needsDisplay = true
        }
    }
    
    func setColor(_ color: NSColor) {
        self.color = color
        self.progress = 0.0  // 切换颜色时重置进度
        self.needsDisplay = true
    }
    
    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        
        // 背景条 - 半透明
        let backgroundPath = NSBezierPath(roundedRect: bounds, xRadius: 2, yRadius: 2)
        NSColor.white.withAlphaComponent(0.15).setFill()
        backgroundPath.fill()
        
        // 进度条 - 带渐变的液态效果
        if progress > 0 {
            let progressWidth = bounds.width * CGFloat(progress)
            let progressRect = NSRect(x: 0, y: 0, width: progressWidth, height: bounds.height)
            
            context.saveGState()
            
            let progressPath = NSBezierPath(roundedRect: progressRect, xRadius: 2, yRadius: 2)
            progressPath.addClip()
            
            // 创建渐变
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            let startColor = color.withAlphaComponent(0.8).cgColor
            let endColor = color.withAlphaComponent(1.0).cgColor
            let colors = [startColor, endColor] as CFArray
            let locations: [CGFloat] = [0.0, 1.0]
            
            if let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: locations) {
                let startPoint = CGPoint(x: 0, y: bounds.height / 2)
                let endPoint = CGPoint(x: progressWidth, y: bounds.height / 2)
                context.drawLinearGradient(gradient, start: startPoint, end: endPoint, options: [])
            }
            
            context.restoreGState()
            
            // 添加高光效果
            let highlightPath = NSBezierPath(roundedRect: NSRect(x: 0, y: bounds.height * 0.5, width: progressWidth, height: bounds.height * 0.5), xRadius: 2, yRadius: 2)
            NSColor.white.withAlphaComponent(0.2).setFill()
            highlightPath.fill()
        }
    }
}
