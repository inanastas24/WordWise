//
//  SpeechService.swift
//  WordWise
//
//  Created by Anastasiia Inzer on 08.01.2026.
//

import Foundation
import AVFoundation
import Combine

class SpeechService: NSObject, ObservableObject {
    static let shared = SpeechService()
    
    private let synthesizer = AVSpeechSynthesizer()
    private var audioSession: AVAudioSession?
    
    @Published var isSpeaking = false
    @Published var currentWord: String = ""
    
    private override init() {
        super.init()
        synthesizer.delegate = self
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            audioSession = AVAudioSession.sharedInstance()
            try audioSession?.setCategory(.playback, mode: .default, options: [.duckOthers, .interruptSpokenAudioAndMixWithOthers])
            try audioSession?.setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    func speakWord(_ word: String, language: String = "en-US") {
        // Зупиняємо попереднє відтворення
        stopSpeaking()
        
        // Очищаємо слово від транскрипційних символів
        let cleanWord = cleanPronunciation(word)
        
        // Створюємо utterance
        let utterance = AVSpeechUtterance(string: cleanWord)
        utterance.voice = AVSpeechSynthesisVoice(language: language)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.5 // Повільніша вимова
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        
        // Зберігаємо поточне слово
        currentWord = word
        
        // Починаємо відтворення
        synthesizer.speak(utterance)
        isSpeaking = true
    }
    
    func stopSpeaking() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }
    
    func toggleSpeaking(_ word: String, language: String = "en-US") {
        if isSpeaking && currentWord == word {
            stopSpeaking()
        } else {
            speakWord(word, language: language)
        }
    }
    
    private func cleanPronunciation(_ text: String) -> String {
        // Видаляємо транскрипційні символи для чистого відтворення
        var cleaned = text
        
        // Видаляємо символи транскрипції
        let transcriptionSymbols = ["/", "[", "]", "ˈ", "ˌ", "ː", "ˈ", "ˌ"]
        for symbol in transcriptionSymbols {
            cleaned = cleaned.replacingOccurrences(of: symbol, with: "")
        }
        
        // Якщо залишився порожній рядок, повертаємо оригінал
        return cleaned.isEmpty ? text : cleaned
    }
    
    deinit {
        stopSpeaking()
        try? audioSession?.setActive(false)
    }
}

// MARK: - AVSpeechSynthesizerDelegate
extension SpeechService: AVSpeechSynthesizerDelegate {
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = true
        }
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = false
            self.currentWord = ""
        }
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = false
            self.currentWord = ""
        }
    }
}
