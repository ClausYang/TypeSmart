import SwiftUI

struct SettingsView: View {
    @StateObject private var settings = AppSettings.shared
    
    var body: some View {
        Form {
            Section(header: Text("LLM 配置").font(.headline)) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("API Key")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    SecureField("输入你的 API Key", text: $settings.llmAPIKey)
                        .textFieldStyle(.roundedBorder)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Base URL")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    TextField("https://api.deepseek.com/chat/completions", text: $settings.llmBaseURL)
                        .textFieldStyle(.roundedBorder)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Model Name")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    TextField("deepseek-chat", text: $settings.llmModelName)
                        .textFieldStyle(.roundedBorder)
                }
            }
            
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Text("使用方法")
                        .font(.headline)
                    
                    HStack(alignment: .top, spacing: 8) {
                        Text("1.")
                            .foregroundColor(.secondary)
                        Text("长按 Fn 键开始说话")
                    }
                    
                    HStack(alignment: .top, spacing: 8) {
                        Text("2.")
                            .foregroundColor(.secondary)
                        Text("松开 Fn 键停止录音")
                    }
                    
                    HStack(alignment: .top, spacing: 8) {
                        Text("3.")
                            .foregroundColor(.secondary)
                        Text("等待 2-3 秒,文本自动输入")
                    }
                }
                .padding(.vertical, 8)
            }
            
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("提示")
                        .font(.headline)
                    Text("• Fn 键通常位于键盘左下角 (地球仪图标)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("• 首次使用需要授予麦克风和语音识别权限")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("• 语音识别使用 Apple Speech Framework (本地,免费)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 8)
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(width: 550, height: 500)
    }
}


