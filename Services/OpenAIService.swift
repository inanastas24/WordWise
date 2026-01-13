//
//  OpenAIService.swift
//  WordWise
//
//  Created by Anastasiia Inzer on 08.01.2026.
//

import Foundation
import SwiftUI
import Combine

class OpenAIService {
    static let shared = OpenAIService()
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    
    private init() {}
    
    func generateWordDefinition(_ word: String, language: String = "Spanish") -> AnyPublisher<String, Error> {
        guard let url = URL(string: baseURL) else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        let systemPrompt = "You are a helpful language learning assistant. Provide clear, concise definitions suitable for language learners."
        let userPrompt = """
        Provide a definition for the English word "\(word)" in simple terms. 
        Also provide the translation to \(language) and an example sentence.
        Format: Definition: [definition]\nTranslation: [translation]\nExample: [example]
        """
        
        let requestBody: [String: Any] = [
            "model": "gpt-3.5-turbo",
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": userPrompt]
            ],
            "max_tokens": 150,
            "temperature": 0.7
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(SecretKeys.openAIKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: requestBody)
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .map(\.data)
            .tryMap { data -> String in
                guard let response = try? JSONDecoder().decode(OpenAIResponse.self, from: data),
                      let content = response.choices.first?.message.content else {
                    throw URLError(.cannotParseResponse)
                }
                return content
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}

struct OpenAIResponse: Codable {
    let choices: [Choice]
    
    struct Choice: Codable {
        let message: Message
    }
    
    struct Message: Codable {
        let content: String
    }
}
