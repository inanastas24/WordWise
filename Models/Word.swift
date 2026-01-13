//
//  Word.swift
//  WordWise
//
//  Created by Anastasiia Inzer on 08.01.2026.
//

// Word.swift
import Foundation

struct Word: Identifiable, Codable {
    let id: UUID
    let word: String
    let partOfSpeech: String
    var translation: String
    let example: String?
    let pronunciation: String?
    let dateAdded: Date
    var isLearned: Bool
    var reviewCount: Int
    var lastReviewed: Date?
    
    init(word: String, partOfSpeech: String, translation: String,
         example: String? = nil, pronunciation: String? = nil, isLearned: Bool = false) {
        self.id = UUID()
        self.word = word
        self.partOfSpeech = partOfSpeech
        self.translation = translation
        self.example = example
        self.pronunciation = pronunciation
        self.dateAdded = Date()
        self.isLearned = isLearned
        self.reviewCount = 0
    }
    
    mutating func markAsLearned() {
        self.isLearned = true
        self.lastReviewed = Date()
        self.reviewCount += 1
    }
}
