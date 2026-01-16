import Foundation

class LLMService {
    func refineText(_ text: String) async throws -> String {
        let settings = AppSettings.shared
        
        guard !settings.llmAPIKey.isEmpty else {
            print("LLM API Key 未配置,跳过优化")
            return text
        }
        
        guard let url = URL(string: settings.llmBaseURL) else {
            throw NSError(domain: "LLMService", code: 1, userInfo: [NSLocalizedDescriptionKey: "无效的 URL"])
        }
        
        let systemPrompt = """
        你是一个专业的文本清理助手。你的任务是清理语音识别的原始文本，但**绝对不能改变用户的原意**。
        
        严格规则：
        1. **保持原语言**：中文输入输出中文，英文输入输出英文，不要翻译。
        2. **只删除口语停顿词**：删除"嗯"、"啊"、"呃"、"那个"、"这个"、"um"、"uh"、"like"等无意义的停顿词。
        3. **添加标点符号**：根据语义添加逗号、句号、问号、感叹号等标点。
        4. **智能分段**：如果文本较长，按照语义分成自然段落。
        5. **绝对不要改写内容**：
           - 不要改变用户的用词
           - 不要改变用户的表述方式
           - 不要替换同义词
           - 不要修改事实陈述
           - 不要添加或删除实质性内容
           - 保持用户的语气和风格
        
        示例：
        输入："嗯这个问题的答案可能是A吧"
        正确输出："这个问题的答案可能是A。"
        错误输出："这个问题的答案需要我进一步确认。" ❌（改变了原意）
        
        输入："我今天嗯去了超市然后买了一些水果"
        正确输出："我今天去了超市，然后买了一些水果。"
        
        只输出清理后的文本，不要有任何解释或额外的话。
        """
        
        let requestBody: [String: Any] = [
            "model": settings.llmModelName,
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": text]
            ],
            "temperature": 0.3
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(settings.llmAPIKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        request.timeoutInterval = 30
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            print("LLM 请求失败,使用原始文本")
            return text
        }
        
        let llmResponse = try JSONDecoder().decode(LLMResponse.self, from: data)
        return llmResponse.choices.first?.message.content ?? text
    }
}

struct LLMResponse: Codable {
    struct Choice: Codable {
        struct Message: Codable {
            let content: String
        }
        let message: Message
    }
    let choices: [Choice]
}
