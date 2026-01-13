import Foundation
import Combine

class NetworkService {
    static let shared = NetworkService()
    
    private init() {}
    
    // MARK: - Check if word exists in English
    func checkWordExists(_ word: String) -> AnyPublisher<Bool, Error> {
        let urlString = "https://api.dictionaryapi.dev/api/v2/entries/en/\(word)"
        guard let encodedURL = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: encodedURL) else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: url)
            .tryMap { data, response -> Bool in
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
                
                print("Dictionary API Status for '\(word)': \(httpResponse.statusCode)")
                
                if httpResponse.statusCode == 404 {
                    return false
                }
                
                if httpResponse.statusCode == 200 {
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]],
                       !json.isEmpty {
                        return true
                    }
                }
                
                throw URLError(.cannotParseResponse)
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Translation with fallback
    
    // MARK: - Translation with fallback

    func translateText(_ text: String, to targetLang: String) -> AnyPublisher<String, Error> {
        // Спершу пробуємо MyMemory API
        return translateWithMyMemory(text, to: targetLang)
            .catch { error -> AnyPublisher<String, Error> in
                print("MyMemory translation failed: \(error.localizedDescription)")
                
                // Якщо MyMemory не працює, пробуємо простий словник
                return self.translateWithFallback(text, to: targetLang)
                    .catch { _ -> AnyPublisher<String, Error> in
                        // Якщо все не вдається, повертаємо оригінальний текст
                        return Just(text)
                            .setFailureType(to: Error.self)
                            .eraseToAnyPublisher()
                    }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }

    private func translateWithMyMemory(_ text: String, to targetLang: String) -> AnyPublisher<String, Error> {
        let sourceLang = "en" // Завжди перекладаємо з англійської
        let urlString = "https://api.mymemory.translated.net/get?q=\(text)&langpair=\(sourceLang)|\(targetLang)"
        
        guard let encodedURL = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: encodedURL) else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.timeoutInterval = 15 // Збільшено таймаут
        
        print("Requesting translation from MyMemory: \(text) to \(targetLang)")
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { data, response -> String in
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
                
                print("MyMemory API Status: \(httpResponse.statusCode)")
                
                if let responseString = String(data: data, encoding: .utf8) {
                    print("MyMemory Response: \(responseString.prefix(200))")
                }
                
                if httpResponse.statusCode == 200 {
                    let translationResponse = try JSONDecoder().decode(MyMemoryResponse.self, from: data)
                    return translationResponse.responseData.translatedText
                } else if httpResponse.statusCode == 429 {
                    throw URLError(.dataNotAllowed) // Too many requests
                } else {
                    throw URLError(.cannotConnectToHost)
                }
            }
            .eraseToAnyPublisher()
    }
    
    private func translateWithMyMemory(_ text: String, from sourceLang: String, to targetLang: String) -> AnyPublisher<String, Error> {
        let urlString = "https://api.mymemory.translated.net/get?q=\(text)&langpair=\(sourceLang)|\(targetLang)"
        
        guard let encodedURL = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: encodedURL) else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.timeoutInterval = 15 // Збільшено таймаут
        
        print("Requesting translation from MyMemory: \(text)")
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { data, response -> String in
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
                
                print("MyMemory API Status: \(httpResponse.statusCode)")
                
                if let responseString = String(data: data, encoding: .utf8) {
                    print("MyMemory Response: \(responseString.prefix(200))")
                }
                
                if httpResponse.statusCode == 200 {
                    let translationResponse = try JSONDecoder().decode(MyMemoryResponse.self, from: data)
                    return translationResponse.responseData.translatedText
                } else if httpResponse.statusCode == 429 {
                    throw URLError(.dataNotAllowed) // Too many requests
                } else {
                    throw URLError(.cannotConnectToHost)
                }
            }
            .eraseToAnyPublisher()
    }
    
    private func translateWithFallback(_ text: String, to targetLang: String) -> AnyPublisher<String, Error> {
        // Простий словник для найбільш вживаних слів
        let simpleDictionary: [String: String] = [
            "hello": "привіт",
            "goodbye": "до побачення",
            "thank you": "дякую",
            "thank": "дякуювати",
            "please": "будь ласка",
            "yes": "так",
            "no": "ні",
            "water": "вода",
            "food": "їжа",
            "house": "дім",
            "car": "автомобіль",
            "book": "книга",
            "pen": "ручка",
            "computer": "комп'ютер",
            "phone": "телефон",
            "friend": "друг",
            "family": "сім'я",
            "work": "робота",
            "school": "школа",
            "time": "час",
            "day": "день",
            "night": "ніч",
            "love": "кохати",
            "home": "дім",
            "cat": "кіт",
            "dog": "собака",
            "apple": "яблуко",
            "red": "червоний",
            "blue": "синій",
            "green": "зелений",
            "big": "великий",
            "small": "маленький",
            "fast": "швидкий",
            "slow": "повільний",
            "hot": "гарячий",
            "cold": "холодний"
        ]
        
        let lowercasedText = text.lowercased()
        
        if let translation = simpleDictionary[lowercasedText] {
            print("Using fallback dictionary for: \(text) -> \(translation)")
            return Just(translation)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        } else {
            // Якщо слова немає в словнику, повертаємо англійське слово з позначкою
            print("No translation found for: \(text)")
            return Fail(error: NSError(domain: "Translation", code: -1,
                userInfo: [NSLocalizedDescriptionKey: "No translation available"]))
                .eraseToAnyPublisher()
        }
    }
    
    // MARK: - Get Phonetic Transcription
    
    func getPhoneticTranscription(_ word: String) -> AnyPublisher<String?, Error> {
        let urlString = "https://api.dictionaryapi.dev/api/v2/entries/en/\(word)"
        guard let encodedURL = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: encodedURL) else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        print("Requesting phonetic for: \(word)")
        
        return URLSession.shared.dataTaskPublisher(for: url)
            .tryMap { data, response -> String? in
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
                
                print("Phonetic API Status: \(httpResponse.statusCode)")
                
                if httpResponse.statusCode == 200 {
                    guard let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]],
                          let firstEntry = json.first,
                          let phonetics = firstEntry["phonetics"] as? [[String: Any]] else {
                        return nil
                    }
                    
                    for phonetic in phonetics {
                        if let text = phonetic["text"] as? String {
                            print("Found phonetic: \(text)")
                            return text
                        }
                    }
                }
                
                print("No phonetic found")
                return nil
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Test API Connection
    
    func testAPIConnection() {
        print("\n=== Testing API Connection ===")
        
        var testCancellables = Set<AnyCancellable>()
        
        // Test 1: Check if word exists
        checkWordExists("hello")
            .sink(receiveCompletion: { completion in
                switch completion {
                case .finished:
                    print("✅ Word check completed")
                case .failure(let error):
                    print("❌ Word check error: \(error.localizedDescription)")
                }
            }, receiveValue: { exists in
                print("📝 Word 'hello' exists: \(exists)")
            })
            .store(in: &testCancellables)
        
        // Test 2: Try translation
        translateText("hello", to: "ru")
            .sink(receiveCompletion: { completion in
                switch completion {
                case .finished:
                    print("✅ Translation completed")
                case .failure(let error):
                    print("❌ Translation error: \(error.localizedDescription)")
                }
            }, receiveValue: { translation in
                print("🌐 Translation: 'hello' -> '\(translation)'")
            })
            .store(in: &testCancellables)
        
        // Test 3: Get phonetic
        getPhoneticTranscription("hello")
            .sink(receiveCompletion: { completion in
                switch completion {
                case .finished:
                    print("✅ Phonetic check completed")
                case .failure(let error):
                    print("❌ Phonetic error: \(error.localizedDescription)")
                }
            }, receiveValue: { phonetic in
                if let phonetic = phonetic {
                    print("🔤 Phonetic: \(phonetic)")
                } else {
                    print("🔤 No phonetic available")
                }
            })
            .store(in: &testCancellables)
    }
}

// MARK: - Response Models

struct MyMemoryResponse: Codable {
    let responseData: TranslationData
    
    struct TranslationData: Codable {
        let translatedText: String
    }
}
