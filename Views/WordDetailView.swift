//
//  WordDetailView.swift
//  WordWise
//
//  Created by Anastasiia Inzer on 08.01.2026.
//


// WordDetailView.swift
import SwiftUI

struct WordDetailView: View {
    @Environment(\.dismiss) var dismiss
    let word: Word
    @ObservedObject var store: VocabularyStore
    @StateObject private var speechService = SpeechService.shared
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 25) {
                    // Заголовок з кнопками
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(word.word)
                                .font(.system(size: 40, weight: .bold))
                                .foregroundColor(.primary)
                            
                            HStack(spacing: 15) {
                                // Кнопка голосу (більша)
                                Button(action: {
                                    speechService.toggleSpeaking(word.word)
                                }) {
                                    HStack(spacing: 8) {
                                        Image(systemName: speechService.isSpeaking && speechService.currentWord == word.word ?
                                              "stop.circle.fill" : "speaker.wave.3.fill")
                                            .font(.title2)
                                        
                                        Text(speechService.isSpeaking && speechService.currentWord == word.word ?
                                             "Stop" : "Listen")
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(
                                        LinearGradient(
                                            gradient: Gradient(colors: [Color.blue, Color.purple]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                                    .shadow(color: Color.blue.opacity(0.3), radius: 5, x: 0, y: 3)
                                }
                                
                                // Кнопка вивчення
                                Button(action: {
                                    var updatedWord = word
                                    updatedWord.isLearned.toggle()
                                    store.updateWord(updatedWord)
                                }) {
                                    Image(systemName: word.isLearned ? "checkmark.circle.fill" : "circle")
                                        .font(.title2)
                                        .foregroundColor(word.isLearned ? .green : .gray)
                                        .padding(12)
                                        .background(Color.gray.opacity(0.1))
                                        .cornerRadius(10)
                                }
                            }
                        }
                        
                        Spacer()
                    }
                    
                    // Інформаційна панель
                    VStack(alignment: .leading, spacing: 15) {
                        // Частина мови
                        HStack {
                            Text(word.partOfSpeech.uppercased())
                                .font(.caption)
                                .fontWeight(.bold)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.blue.opacity(0.2))
                                .cornerRadius(8)
                            
                            // Транскрипція з кнопкою відтворення
                            if let pronunciation = word.pronunciation {
                                HStack(spacing: 10) {
                                    Text("/\(pronunciation)/")
                                        .font(.body)
                                        .foregroundColor(.gray)
                                        .italic()
                                    
                                    Button(action: {
                                        speechService.toggleSpeaking(word.word)
                                    }) {
                                        Image(systemName: speechService.isSpeaking && speechService.currentWord == word.word ?
                                              "stop.fill" : "speaker.wave.2.fill")
                                            .foregroundColor(speechService.isSpeaking && speechService.currentWord == word.word ?
                                                           .red : .blue)
                                    }
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                            }
                        }
                        
                        // Переклад
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Translation")
                                .font(.headline)
                                .foregroundColor(.blue)
                            
                            Text(word.translation)
                                .font(.title3)
                                .fontWeight(.medium)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.blue.opacity(0.05))
                                .cornerRadius(12)
                        }
                        
                        // Приклад використання
                        if let example = word.example {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("Example")
                                        .font(.headline)
                                        .foregroundColor(.green)
                                    
                                    Spacer()
                                    
                                    // Кнопка відтворення прикладу
                                    Button(action: {
                                        speechService.toggleSpeaking(example)
                                    }) {
                                        Image(systemName: speechService.isSpeaking && speechService.currentWord == example ?
                                              "stop.fill" : "speaker.wave.1.fill")
                                            .foregroundColor(speechService.isSpeaking && speechService.currentWord == example ?
                                                           .red : .green)
                                    }
                                }
                                
                                Text("\"\(example)\"")
                                    .font(.body)
                                    .italic()
                                    .padding()
                                    .background(Color.green.opacity(0.05))
                                    .cornerRadius(12)
                            }
                        }
                        
                        // Дата додавання
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Added")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            Text(formatDate(word.dateAdded))
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 5)
                    }
                    
                    Spacer()
                    
                    // Кнопки дій
                    HStack(spacing: 15) {
                        Button(action: {
                            store.addWord(word)
                            dismiss()
                        }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text("Add to Vocabulary")
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        
                        Button("Cancel") {
                            dismiss()
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.gray.opacity(0.2))
                        .foregroundColor(.primary)
                        .cornerRadius(12)
                    }
                }
                .padding()
            }
            .navigationTitle("Word Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .onDisappear {
                // Зупиняємо відтворення при закритті
                speechService.stopSpeaking()
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    struct WordListRow: View {
        let word: Word
        @ObservedObject var store: VocabularyStore
        @StateObject private var speechService = SpeechService.shared
        
        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text(word.word)
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            // Кнопка відтворення в списку
                            Button(action: {
                                speechService.toggleSpeaking(word.word)
                            }) {
                                Image(systemName: speechService.isSpeaking && speechService.currentWord == word.word ?
                                      "stop.fill" : "speaker.wave.1.fill")
                                    .font(.caption)
                                    .foregroundColor(speechService.isSpeaking && speechService.currentWord == word.word ?
                                                   .red : .blue)
                            }
                            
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
                            HStack(spacing: 4) {
                                Text(pronunciation)
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                                
                                Button(action: {
                                    speechService.toggleSpeaking(word.word)
                                }) {
                                    Image(systemName: speechService.isSpeaking && speechService.currentWord == word.word ?
                                          "stop.fill" : "speaker.wave.1.fill")
                                        .font(.caption2)
                                        .foregroundColor(speechService.isSpeaking && speechService.currentWord == word.word ?
                                                       .red : .blue)
                                }
                            }
                        }
                        
                        Text(formattedDate(word.dateAdded))
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
                
                // Приклад використання (якщо є)
                if let example = word.example {
                    HStack {
                        Text("\"\(example)\"")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .italic()
                        
                        Spacer()
                        
                        Button(action: {
                            speechService.toggleSpeaking(example)
                        }) {
                            Image(systemName: speechService.isSpeaking && speechService.currentWord == example ?
                                  "stop.fill" : "speaker.wave.1.fill")
                                .font(.caption2)
                                .foregroundColor(.green)
                        }
                    }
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
}
