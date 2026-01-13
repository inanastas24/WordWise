//
//  VocabularyView.swift
//  WordWise
//
//  Created by Anastasiia Inzer on 08.01.2026.
//


import SwiftUI
import Combine

struct VocabularyView: View {
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Your Progress")) {
                    HStack {
                        Text("Words learned")
                        Spacer()
                        Text("1")
                            .fontWeight(.bold)
                    }
                }
                
                Section(header: Text("My Vocabulary")) {
                    Text("home - noun")
                        .padding(.vertical, 4)
                }
                
                Section(header: Text("Statistics")) {
                    Text("Daily streak: 1 day")
                    Text("Accuracy: 100%")
                }
                
                Section {
                    Button("Export Vocabulary") {
                        // Експорт
                    }
                }
            }
            .navigationTitle("Vocabulary")
        }
    }
}
