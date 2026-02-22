//
//  GameComponents.swift
//  Clock Master
//
//  Created by Frode Halrynjo on 22/02/2026.
//
import SwiftUI

struct FlyingCoin: Identifiable {
    let id = UUID()
    let startPoint: CGPoint
}

// --- UI COMPONENTS ---

struct CoinCounterView: View {
    let coins: Int
    let theme: AppTheme
    let isPhone = UIDevice.current.userInterfaceIdiom == .phone
    
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "dollarsign.circle.fill")
                .foregroundColor(.yellow)
            Text("\(coins)")
                .font(.system(size: isPhone ? 16 : 22, weight: .bold, design: .monospaced))
                .foregroundColor(["candy", "rainbow"].contains(theme.id) ? .black : .white)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            ["candy", "rainbow"].contains(theme.id)
            ? Color.white.opacity(0.6)
            : Color.black.opacity(0.6)
        )
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(theme.activeColor.opacity(0.5), lineWidth: 1)
        )
    }
}

struct LevelCompleteView: View {
    let theme: AppTheme
    let wpm: Int
    let accuracy: Int
    let bonusWPM: Int
    let bonusAccuracy: Int
    
    let onReset: () -> Void
    let onNext: () -> Void
    
    var isLightTheme: Bool {
        ["candy", "rainbow"].contains(theme.id)
    }
    
    var isPhone: Bool { UIDevice.current.userInterfaceIdiom == .phone }
    
    // Oppdatert skaleringsfunksjon som tar hensyn til landskapsmodus
    func fitScale(size: CGSize, isLandscape: Bool) -> CGFloat {
        // Bredere base i landskap, og litt smalere base-høyde
        let viewBaseWidth: CGFloat = isLandscape ? 480.0 : 350.0
        let viewBaseHeight: CGFloat = isLandscape ? 300.0 : 450.0
        
        let widthScale = size.width / viewBaseWidth
        
        let maxVerticalSpace: CGFloat
        if isPhone {
            maxVerticalSpace = isLandscape ? 0.85 : 0.60
        } else {
            maxVerticalSpace = isLandscape ? 0.70 : 0.60
        }
        
        let heightScale = (size.height * maxVerticalSpace) / viewBaseHeight
        let finalScale = min(widthScale, heightScale)
        
        return min(finalScale, 1.2)
    }
    
    var body: some View {
        GeometryReader { geo in
            // Sjekker om vi er i landskapsmodus basert på skjermstørrelsen
            let isLandscape = geo.size.width > geo.size.height
            
            VStack(spacing: isLandscape ? 12 : 25) { // Krymper avstand i høyden
                // --- HEADER ---
                HStack(spacing: 15) {
                    Image(systemName: "star.fill")
                    Text("NIVÅ FULLFØRT!")
                        .font(.system(size: 26, weight: .heavy, design: theme.fontDesign))
                    Image(systemName: "star.fill")
                }
                .foregroundColor(theme.activeColor)
                .padding(.top, isLandscape ? 5 : 10)
                
                // --- STATISTIKK KORT ---
                HStack(spacing: isLandscape ? 30 : 20) { // Gir kortene mer pusterom i bredden
                    StatCard(title: "OPM", value: "\(wpm)", bonus: bonusWPM, theme: theme)
                    StatCard(title: "NØYAKTIGHET", value: "\(accuracy)%", bonus: bonusAccuracy, theme: theme, isValueGood: accuracy >= 90)
                }
                
                // --- TOTAL BONUS OPPSUMMERING ---
                let totalBonus = bonusWPM + bonusAccuracy
                if totalBonus > 0 {
                    HStack {
                        Image(systemName: "dollarsign.circle.fill")
                            .font(.title2)
                        Text("+\(totalBonus) BONUS MYNTER")
                            .font(.headline.bold())
                    }
                    .foregroundColor(.yellow)
                    .padding(.vertical, isLandscape ? 2 : 5)
                }
                
                // --- KNAPPER ---
                HStack(spacing: 15) {
                    Button(action: onReset) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.title2.bold())
                            .frame(width: isLandscape ? 55 : 60, height: isLandscape ? 55 : 60)
                            .background(theme.kbdKeyFill)
                            .foregroundColor(theme.textColor)
                            .cornerRadius(15)
                            .overlay(RoundedRectangle(cornerRadius: 15).stroke(theme.kbdBorder.opacity(0.5), lineWidth: 1))
                    }
                    
                    Button(action: onNext) {
                        HStack {
                            Text("NESTE NIVÅ")
                                .font(.headline.bold())
                            Image(systemName: "arrow.right")
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: isLandscape ? 55 : 60)
                        .background(theme.activeColor)
                        .foregroundColor(["cyber", "matrix"].contains(theme.id) ? .black : .white)
                        .cornerRadius(15)
                        .shadow(color: theme.activeColor.opacity(0.5), radius: 5, x: 0, y: 3)
                    }
                }
                .padding(.top, isLandscape ? 5 : 10)
            }
            .padding(isLandscape ? 10 : 30) // Litt strammere padding
            // Her gjør vi selve rammen bredere hvis skjermen er lagt sidelengs
            .frame(width: isLandscape ? 600 : 350)
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(isLightTheme ? Color.white.opacity(0.95) : Color.black.opacity(0.85))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 25)
                    .stroke(theme.activeColor.opacity(0.6), lineWidth: 2)
            )
            .shadow(color: theme.activeColor.opacity(0.2), radius: 20, x: 0, y: 10)
            // Sender isLandscape inn i funksjonen for riktige utregninger
            .scaleEffect(fitScale(size: geo.size, isLandscape: isLandscape))
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let bonus: Int
    let theme: AppTheme
    var isValueGood: Bool = true
    
    var isLightTheme: Bool {
        ["candy", "rainbow"].contains(theme.id)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .bold, design: theme.fontDesign))
                .foregroundColor(theme.textColor.opacity(0.8))
            
            Text(value)
                .font(.system(size: 38, weight: .heavy, design: .monospaced))
                .foregroundColor(isValueGood ? theme.activeColor : .orange)
            
            HStack(spacing: 4) {
                Image(systemName: "plus.circle.fill")
                    .font(.caption)
                Text("\(bonus)")
                    .font(.subheadline.bold())
            }
            .foregroundColor(bonus > 0 ? .yellow : .gray.opacity(0.5))
            .padding(.top, 5)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(theme.kbdKeyFill.opacity(isLightTheme ? 0.5 : 0.8))
        .cornerRadius(15)
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(theme.kbdBorder.opacity(0.3), lineWidth: 1)
        )
    }
}

struct MenuButton: View {
    let title: String
    let icon: String
    let theme: AppTheme
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(.title3)
                    .fontWeight(.bold)
                Spacer()
                Image(systemName: "chevron.right")
            }
            .padding()
            .frame(maxWidth: 300)
            .background(theme.activeColor.opacity(0.1))
            .foregroundColor(theme.activeColor)
            .cornerRadius(15)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(theme.activeColor, lineWidth: 2)
            )
        }
    }
}

struct FlyingCoinView: View {
    let start: CGPoint
    let end: CGPoint
    let onComplete: () -> Void
    @State private var position: CGPoint
    @State private var opacity: Double = 1.0
    @State private var scale: CGFloat = 0.5
    
    init(start: CGPoint, end: CGPoint, onComplete: @escaping () -> Void) {
        self.start = start
        self.end = end
        self.onComplete = onComplete
        _position = State(initialValue: start)
    }

    var body: some View {
        Image(systemName: "dollarsign.circle.fill")
            .font(.title)
            .foregroundColor(.yellow)
            .shadow(color: .black.opacity(0.3), radius: 2, x: 1, y: 1)
            .scaleEffect(scale)
            .position(position)
            .opacity(opacity)
            .onAppear {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                    position = end
                    scale = 1.0
                }
                withAnimation(.easeIn(duration: 0.2).delay(0.5)) {
                    opacity = 0
                    scale = 0.2
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                    onComplete()
                }
            }
    }
}

// Hvis du har definert "FlyingCoin" i en annen fil, kan du inkludere denne:
struct FlyingCoinsOverlay: View {
    let coins: [FlyingCoin]
    let target: CGPoint
    let onRemove: (UUID) -> Void
    
    var body: some View {
        ForEach(coins) { coin in
            FlyingCoinView(
                start: coin.startPoint,
                end: target,
                onComplete: { onRemove(coin.id) }
            )
        }
    }
}

struct ThemedToggleStyle: ToggleStyle {
    var theme: AppTheme
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundColor(configuration.isOn ? theme.activeColor : .gray)
            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.black.opacity(0.6))
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(configuration.isOn ? theme.activeColor.opacity(0.6) : .gray.opacity(0.3), lineWidth: 2))
                    .shadow(color: configuration.isOn ? theme.activeColor.opacity(0.6) : .clear, radius: 8)
                    .frame(width: 50, height: 26)
                RoundedRectangle(cornerRadius: 2)
                    .fill(configuration.isOn ? theme.activeColor : .gray)
                    .frame(width: 20, height: 18)
                    .padding(4)
                    .offset(x: configuration.isOn ? 12 : -12)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isOn)
            }
            .onTapGesture { configuration.isOn.toggle() }
        }
    }
}

struct ShakeEffect: GeometryEffect {
    var amount: CGFloat = 10
    var shakesPerUnit = 3
    var animatableData: CGFloat
    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: amount * sin(animatableData * .pi * CGFloat(shakesPerUnit)), y: 0))
    }
}
struct AnalogClockView: View {
    var hour: Int
    var minute: Int
    var theme: AppTheme
    
    var body: some View {
        GeometryReader { geometry in
            // Finner den minste verdien av bredde/høyde for å holde klokken perfekt sirkulær
            let size = min(geometry.size.width, geometry.size.height)
            let center = size / 2
            
            ZStack {
                // --- BAKGRUNN OG RAMME ---
                Circle()
                    // Bruker kbdKeyFill for å gi urskiven en subtil bakgrunnsfarge som passer temaet
                    .fill(theme.kbdKeyFill.opacity(0.3))
                    .overlay(
                        Circle()
                            .stroke(theme.activeColor, lineWidth: 4)
                    )
                    .shadow(color: theme.activeColor.opacity(0.3), radius: 10)
                
                // --- TALL (1 til 12) ---
                ForEach(1...12, id: \.self) { i in
                    let angle = Double(i) * 30.0 * .pi / 180.0
                    let radius = size / 2 - (size * 0.15) // Dynamisk avstand fra kanten
                    
                    let x = center + CGFloat(sin(angle)) * radius
                    let y = center - CGFloat(cos(angle)) * radius
                    
                    Text("\(i)")
                        .font(.system(size: size * 0.12, weight: .bold, design: theme.fontDesign))
                        .foregroundColor(theme.textColor)
                        .position(x: x, y: y)
                }
                
                // --- MINUTTVISER ---
                Path { path in
                    path.move(to: CGPoint(x: center, y: center))
                    path.addLine(to: CGPoint(x: center, y: center - size * 0.35))
                }
                .stroke(theme.activeColor.opacity(0.7), style: StrokeStyle(lineWidth: size * 0.015, lineCap: .round))
                // Regner ut vinkelen basert på minutter
                .rotationEffect(.degrees(Double(minute) / 60.0 * 360.0), anchor: .center)
                
                // --- TIMEVISER ---
                Path { path in
                    path.move(to: CGPoint(x: center, y: center))
                    path.addLine(to: CGPoint(x: center, y: center - size * 0.22))
                }
                .stroke(theme.activeColor, style: StrokeStyle(lineWidth: size * 0.025, lineCap: .round))
                // Regner ut vinkelen basert på timer + hvor langt minuttviseren har gått
                .rotationEffect(.degrees((Double(hour % 12) + Double(minute) / 60.0) / 12.0 * 360.0), anchor: .center)
                
                // --- SENTER-PRIKK ---
                Circle()
                    .fill(theme.textColor)
                    .frame(width: size * 0.05, height: size * 0.05)
            }
            .frame(width: size, height: size)
            // Sentrerer klokken i midten av det tilgjengelige området
            .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }
    }
}
