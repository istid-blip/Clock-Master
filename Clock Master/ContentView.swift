//
//  ContentView.swift
//  Clock Master
//
//  Created by Frode Halrynjo on 22/02/2026.
//

import SwiftUI

enum GameMode {
    case training
    case story
}

struct ContentView: View {
    @State private var currentThemeIndex = 0
    @State private var selectedMode: GameMode? = nil
    
    // Antar at AppTheme fra Touch Master er kopiert over
    var currentTheme: AppTheme {
        return AppTheme.allThemes[currentThemeIndex]
    }
    
    var body: some View {
        if let mode = selectedMode {
            // Sender brukeren til spillvisningen, akkurat som i Touch Master
            UnifiedClockGameView(
                mode: mode,
                theme: currentTheme,
                onBack: { selectedMode = nil }
            )
        } else {
            ZStack {
                currentTheme.background.ignoresSafeArea()
                
                VStack(spacing: 40) {
                    VStack(spacing: 10) {
                        Text("KLOKKEMESTER")
                            .font(.system(size: 40, weight: .black, design: currentTheme.fontDesign))
                            .foregroundColor(currentTheme.activeColor)
                            .shadow(color: currentTheme.activeColor.opacity(0.5), radius: 10)
                        Text("VELG MODUS")
                            .font(.headline)
                            .tracking(4)
                            .foregroundColor(currentTheme.textColor.opacity(0.7))
                    }
                    .padding(.top, 50)
                    
                    VStack(spacing: 20) {
                        // Gjenbruker MenuButton fra GameComponents.swift
                        MenuButton(title: "LÆR HELE TIMER", icon: "clock", theme: currentTheme) {
                            withAnimation { selectedMode = .training }
                        }
                        MenuButton(title: "STORY MODE", icon: "book.closed.fill", theme: currentTheme) {
                            withAnimation { selectedMode = .story }
                        }
                    }
                    
                    Spacer()
                    
                    // Temavelgeren fra Touch Master beholdes identisk
                    Button(action: toggleTheme) {
                        HStack {
                            Image(systemName: "paintpalette.fill")
                            Text("TEMA: \(currentTheme.id.uppercased())")
                                .fontWeight(.bold)
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 20)
                        .foregroundColor(currentTheme.activeColor)
                        .background(
                            ZStack {
                                currentTheme.background
                                currentTheme.activeColor.opacity(0.1)
                            }
                        )
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(currentTheme.activeColor, lineWidth: 1)
                        )
                        .shadow(color: currentTheme.activeColor.opacity(0.3), radius: 5)
                    }
                    .padding(.bottom, 10)
                }
            }
            .transition(.opacity)
        }
    }
    
    func toggleTheme() {
        if currentThemeIndex < AppTheme.allThemes.count - 1 {
            currentThemeIndex += 1
        } else {
            currentThemeIndex = 0
        }
    }
}
