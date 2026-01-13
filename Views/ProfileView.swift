//
//  ProfileView.swift
//  WordWise
//
//  Created by Anastasiia Inzer on 08.01.2026.
//


import SwiftUI
import Combine

struct ProfileView: View {
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Account")) {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.largeTitle)
                            .foregroundColor(.blue)
                        VStack(alignment: .leading) {
                            Text("User Name")
                                .font(.headline)
                            Text("Free plan")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                        }
                        .padding(.leading, 8)
                    }
                    .padding(.vertical, 8)
                }
                
                Section(header: Text("App Settings")) {
                    NavigationLink(destination: Text("Settings View")) {
                        Label("Settings", systemImage: "gearshape.fill")
                    }
                    NavigationLink(destination: Text("Help & Support View")) {
                        Label("Help & Support", systemImage: "questionmark.circle.fill")
                    }
                }
                
                Section {
                    NavigationLink(destination: Text("About View")) {
                        Label("About", systemImage: "info.circle.fill")
                    }
                }
                
                Section {
                    VStack(alignment: .center) {
                        Text("WordWise © 2026")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Text("Learn smarter, not harder")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                }
            }
            .navigationTitle("Profile")
        }
    }
}
