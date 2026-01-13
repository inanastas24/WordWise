//
//  SearchView.swift
//  WordWise
//
//  Created by Anastasiia Inzer on 08.01.2026.
//


import SwiftUI
import Combine

struct SearchView: View {
    @State private var searchQuery = ""
    
    var body: some View {
        NavigationView {
            VStack {
                HStack {
                    Image(systemName: "magnifyingglass")
                    TextField("Search for a word...", text: $searchQuery)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                .padding()
                
                Spacer()
                
                Text("Discover New Words")
                    .font(.headline)
                    .foregroundColor(.gray)
                Text("Type any English word above to get instant AI-powered translations, definitions, and pronunciations")
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .padding()
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .navigationTitle("Search")
        }
    }
}
