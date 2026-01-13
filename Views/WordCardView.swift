//
//  WordCardView.swift
//  WordWise
//
//  Created by Anastasiia Inzer on 09.01.2026.
//

import SwiftUI

struct WordCardView: View {
    let word: Word
    let onLearnTapped: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(word.word)
                        .font(.headline)
                    
                    if word.isLearned {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
                
                Text(word.translation)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                Text(word.partOfSpeech)
                    .font(.caption)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(4)
                    .foregroundColor(.blue)
            }
            
            Spacer()
            
            Button(action: onLearnTapped) {
                Image(systemName: word.isLearned ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(word.isLearned ? .green : .gray)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}
