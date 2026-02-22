//
//  ClockGamingEngine.swift
//  Clock Master
//
//  Created by Frode Halrynjo on 22/02/2026.
//
import SwiftUI
import Combine

struct ClockLevel {
    let id: Int
    let title: String
    let targetHour: Int
    let targetMinute: Int
    let questionText: String // F.eks. "Vis meg halv tre"
}

class ClockGameEngine: ObservableObject {
    let trainingLevels = [
        ClockLevel(id: 1, title: "Hele timer", targetHour: 14, targetMinute: 0, questionText: "Klokken to"),
        ClockLevel(id: 2, title: "Halve timer", targetHour: 14, targetMinute: 30, questionText: "Halv tre")
    ]
    
    @Published var coins: Int = 0
    @Published var currentLevelIndex = 0
    @Published var isCompleted = false
    @Published var shakeTrigger = false
    
    var currentLevel: ClockLevel {
        trainingLevels[currentLevelIndex]
    }
    
    func checkInput(hour: Int, minute: Int) {
        if hour == currentLevel.targetHour && minute == currentLevel.targetMinute {
            coins += 10
            isCompleted = true // Viser LevelCompleteView når riktig
        } else {
            withAnimation(.default) { shakeTrigger.toggle() }
        }
    }
    
    func nextLevel() {
        if currentLevelIndex < trainingLevels.count - 1 {
            currentLevelIndex += 1
        } else {
            currentLevelIndex = 0
        }
        reset()
    }
    
    func reset() {
        isCompleted = false
    }
}
