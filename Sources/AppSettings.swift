import Foundation
import Combine

class AppSettings: ObservableObject {
    static let shared = AppSettings()
    
    @Published var llmAPIKey: String {
        didSet { UserDefaults.standard.set(llmAPIKey, forKey: "llmAPIKey") }
    }
    
    @Published var llmBaseURL: String {
        didSet { UserDefaults.standard.set(llmBaseURL, forKey: "llmBaseURL") }
    }
    
    @Published var llmModelName: String {
        didSet { UserDefaults.standard.set(llmModelName, forKey: "llmModelName") }
    }
    
    init() {
        self.llmAPIKey = UserDefaults.standard.string(forKey: "llmAPIKey") ?? ""
        self.llmBaseURL = UserDefaults.standard.string(forKey: "llmBaseURL") ?? "https://api.deepseek.com/chat/completions"
        self.llmModelName = UserDefaults.standard.string(forKey: "llmModelName") ?? "deepseek-chat"
    }
}
