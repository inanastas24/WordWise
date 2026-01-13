import SwiftUI
import Combine

class VocabularyStore: ObservableObject {
    @Published var words: [Word] = []
    
    var sortedWords: [Word] {
        words.sorted { $0.dateAdded > $1.dateAdded }
    }
    
    var totalWordsCount: Int { words.count }
    var learnedWordsCount: Int { words.filter { $0.isLearned }.count }
    
    var learningProgress: Double {
        guard totalWordsCount > 0 else { return 0 }
        return Double(learnedWordsCount) / Double(totalWordsCount)
    }
    
    func recentWords(_ count: Int) -> [Word] {
        Array(sortedWords.prefix(count))
    }
    
    func addWord(_ word: Word) {
        words.append(word)
    }
    
    func removeWord(_ word: Word) {
        words.removeAll { $0.id == word.id }
    }
    
    func updateWord(_ word: Word) {
        if let index = words.firstIndex(where: { $0.id == word.id }) {
            words[index] = word
        }
    }
    
    func markWordAsLearned(_ word: Word) {
        var updatedWord = word
        updatedWord.isLearned.toggle()
        updateWord(updatedWord)
    }
}
