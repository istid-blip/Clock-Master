//
//  ClockDesigns.swift
//  Clock Master
//
//  Created by Frode Halrynjo on 22/02/2026.
//
import SwiftUI

// 1. KLASSISK (Tall 1-12)
struct ClassicClockView: View {
    var hour: Int; var minute: Int; var theme: AppTheme
    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let center = size / 2
            ZStack {
                Circle().fill(theme.kbdKeyFill.opacity(0.3)).overlay(Circle().stroke(theme.activeColor, lineWidth: 4))
                ForEach(1...12, id: \.self) { i in
                    let angle = Double(i) * 30.0 * .pi / 180.0
                    let radius = size / 2 - (size * 0.15)
                    Text("\(i)").font(.system(size: size * 0.12, weight: .bold, design: theme.fontDesign))
                        .foregroundColor(theme.textColor)
                        .position(x: center + CGFloat(sin(angle)) * radius, y: center - CGFloat(cos(angle)) * radius)
                }
                ClockHands(hour: hour, minute: minute, size: size, theme: theme)
            }.frame(width: size, height: size).position(x: geometry.size.width/2, y: geometry.size.height/2)
        }
    }
}

// 2. MINIMALISTISK (Kun streker, ingen tall)
struct MinimalClockView: View {
    var hour: Int; var minute: Int; var theme: AppTheme
    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            ZStack {
                Circle().fill(theme.kbdKeyFill.opacity(0.1)).overlay(Circle().stroke(theme.activeColor, lineWidth: 2))
                ForEach(0..<12, id: \.self) { i in
                    Rectangle()
                        .fill(i % 3 == 0 ? theme.activeColor : theme.textColor.opacity(0.5))
                        .frame(width: i % 3 == 0 ? size * 0.03 : size * 0.015, height: size * 0.08)
                        .offset(y: -size / 2 + (size * 0.08))
                        .rotationEffect(.degrees(Double(i) * 30))
                }
                ClockHands(hour: hour, minute: minute, size: size, theme: theme, handStyle: .straight)
            }.frame(width: size, height: size).position(x: geometry.size.width/2, y: geometry.size.height/2)
        }
    }
}

// 3. MODERNE (Romertall)
struct RomanClockView: View {
    var hour: Int; var minute: Int; var theme: AppTheme
    let numerals = ["XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"]
    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let center = size / 2
            ZStack {
                Circle().fill(theme.kbdKeyFill.opacity(0.5)).overlay(Circle().stroke(theme.activeColor, lineWidth: 6))
                ForEach(0..<12, id: \.self) { i in
                    let angle = Double(i) * 30.0 * .pi / 180.0
                    let radius = size / 2 - (size * 0.16)
                    Text(numerals[i]).font(.system(size: size * 0.09, weight: .heavy, design: .serif))
                        .foregroundColor(theme.textColor)
                        .position(x: center + CGFloat(sin(angle)) * radius, y: center - CGFloat(cos(angle)) * radius)
                }
                ClockHands(hour: hour, minute: minute, size: size, theme: theme)
            }.frame(width: size, height: size).position(x: geometry.size.width/2, y: geometry.size.height/2)
        }
    }
}

// 4. LEKEN (Prikker som tall)
struct PlayfulClockView: View {
    var hour: Int; var minute: Int; var theme: AppTheme
    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let center = size / 2
            ZStack {
                Circle().fill(theme.kbdKeyFill).overlay(Circle().stroke(theme.activeColor.opacity(0.5), lineWidth: 8))
                ForEach(1...12, id: \.self) { i in
                    let angle = Double(i) * 30.0 * .pi / 180.0
                    let radius = size / 2 - (size * 0.12)
                    Circle()
                        .fill(i % 3 == 0 ? theme.activeColor : theme.textColor.opacity(0.3))
                        .frame(width: size * 0.06)
                        .position(x: center + CGFloat(sin(angle)) * radius, y: center - CGFloat(cos(angle)) * radius)
                }
                ClockHands(hour: hour, minute: minute, size: size, theme: theme, handStyle: .rounded)
            }.frame(width: size, height: size).position(x: geometry.size.width/2, y: geometry.size.height/2)
        }
    }
}

// Hjelpe-komponent for å tegne viserne, slik at vi slipper å repetere denne koden
struct ClockHands: View {
    var hour: Int; var minute: Int; var size: CGFloat; var theme: AppTheme
    enum HandStyle { case normal, straight, rounded }
    var handStyle: HandStyle = .normal
    
    var body: some View {
        ZStack {
            // Minuttviser
            Path { path in
                path.move(to: CGPoint(x: size/2, y: size/2))
                path.addLine(to: CGPoint(x: size/2, y: size/2 - size * 0.35))
            }
            .stroke(theme.activeColor.opacity(0.7), style: StrokeStyle(lineWidth: size * 0.015, lineCap: handStyle == .straight ? .square : .round))
            .rotationEffect(.degrees(Double(minute) / 60.0 * 360.0))
            
            // Timeviser
            Path { path in
                path.move(to: CGPoint(x: size/2, y: size/2))
                path.addLine(to: CGPoint(x: size/2, y: size/2 - size * 0.22))
            }
            .stroke(theme.activeColor, style: StrokeStyle(lineWidth: size * 0.03, lineCap: handStyle == .straight ? .square : .round))
            .rotationEffect(.degrees((Double(hour % 12) + Double(minute) / 60.0) / 12.0 * 360.0))
            
            // Senter-prikk
            Circle()
                .fill(theme.textColor)
                .frame(width: size * 0.06, height: size * 0.06)
        }
    }
}
