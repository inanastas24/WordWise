//
//  ContentView.swift
//  WordWise
//
//  Created by Anastasiia Inzer on 08.01.2026.
//

import SwiftUI
import Combine

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            SearchView()
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }
            
            VocabularyView()
                .tabItem {
                    Label("Vocabulary", systemImage: "book.fill")
                }
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
        }
    }
}
