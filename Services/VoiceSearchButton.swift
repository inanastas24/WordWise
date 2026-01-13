//
//  VoiceSearchButton.swift
//  WordWise
//
//  Created by Anastasiia Inzer on 09.01.2026.
//

import SwiftUI

struct VoiceSearchButton: View {
    let isRecording: Bool
    let recognizedText: String
    @Binding var isPressed: Bool
    
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.blue, Color.purple]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 60, height: 60)
                .shadow(radius: 10)
            
            Image(systemName: isRecording ? "stop.circle.fill" : "mic.fill")
                .font(.title)
                .foregroundColor(.white)
                .scaleEffect(isPressed ? 0.9 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        }
        .overlay(
            Group {
                if !recognizedText.isEmpty {
                    Text(recognizedText)
                        .font(.caption)
                        .padding(8)
                        .background(Color(.systemBackground).opacity(0.9))
                        .cornerRadius(8)
                        .shadow(radius: 3)
                        .offset(y: -80)
                }
            }
        )
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    isPressed = true
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
    }
}
