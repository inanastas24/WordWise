//
//  AllWordsView.swift
//  WordWise
//
//  Created by Anastasiia Inzer on 08.01.2026.
//

import SwiftUI
import Foundation

struct AllWordsView: View {
    @ObservedObject var store: VocabularyStore
    @State private var sortOption: SortOption = .newestFirst
    @State private var searchText = ""
    
    enum SortOption: String, CaseIterable {
        case newestFirst = "Newest First"
        case oldestFirst = "Oldest First"
        case alphabetically = "A-Z"
        case learned = "Learned First"
    }
    
    var filteredAndSortedWords: [Word] {
        var words = store.sortedWords
        
        // Фільтрація пошуку
        if !searchText.isEmpty {
            words = words.filter { word in
                word.word.lowercased().contains(searchText.lowercased()) ||
                word.translation.lowercased().contains(searchText.lowercased())
            }
        }
        
        // Сортування
        switch sortOption {
        case .newestFirst:
            return words.sorted { $0.dateAdded > $1.dateAdded }
        case .oldestFirst:
            return words.sorted { $0.dateAdded < $1.dateAdded }
        case .alphabetically:
            return words.sorted { $0.word.lowercased() < $1.word.lowercased() }
        case .learned:
            return words.sorted { $0.isLearned && !$1.isLearned }
        }
    }
    
    var body: some View {
        VStack {
            // Пошук і сортування
            VStack(spacing: 10) {
                // Пошук
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    
                    TextField("Search words...", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                    
                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)
                
                // Сортування
                HStack {
                    Text("Sort by:")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Picker("Sort by", selection: $sortOption) {
                        ForEach(SortOption.allCases, id: \.self) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding(.horizontal)
            }
            .padding(.top)
            
            // Список слів
            List {
                ForEach(filteredAndSortedWords) { word in
                    WordListRow(word: word, store: store)
                }
                .onDelete { indexSet in
                    deleteWords(at: indexSet)
                }
            }
            .listStyle(PlainListStyle())
            
            // Статистика
            VStack(spacing: 5) {
                Text("Total: \(store.totalWordsCount) words")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text("Learned: \(store.learnedWordsCount) words")
                    .font(.caption)
                    .foregroundColor(.green)
            }
            .padding(.bottom)
        }
        .navigationTitle("My Vocabulary")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            EditButton()
        }
    }
    
    private func deleteWords(at offsets: IndexSet) {
        let wordsToDelete = offsets.map { filteredAndSortedWords[$0] }
        for word in wordsToDelete {
            store.removeWord(word)
        }
    }
}

struct WordListRow: View {
    let word: Word
    @ObservedObject var store: VocabularyStore
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(word.word)
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        if word.isLearned {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    }
                    
                    Text(word.translation)
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(word.partOfSpeech)
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(4)
                    
                    if let pronunciation = word.pronunciation {
                        Text(pronunciation)
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                    
                    Text(formattedDate(word.dateAdded))
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
            
            // Приклад використання (якщо є)
            if let example = word.example {
                Text("\"\(example)\"")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .italic()
                    .padding(.top, 4)
            }
        }
        .padding(.vertical, 6)
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                store.removeWord(word)
            } label: {
                Label("Delete", systemImage: "trash")
            }
            
            Button {
                var updatedWord = word
                updatedWord.isLearned.toggle()
                store.updateWord(updatedWord)
            } label: {
                Label(word.isLearned ? "Unlearn" : "Learn",
                      systemImage: word.isLearned ? "circle" : "checkmark.circle.fill")
            }
            .tint(word.isLearned ? .orange : .green)
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
