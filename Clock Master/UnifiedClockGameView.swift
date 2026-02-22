import SwiftUI

struct UnifiedClockGameView: View {
    var mode: GameMode
    var theme: AppTheme
    var onBack: () -> Void
    
    @StateObject private var engine = ClockGameEngine()
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                theme.background.ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // --- TOP BAR ---
                    HStack {
                        Button(action: onBack) {
                            HStack(spacing: 5) {
                                Image(systemName: "chevron.left")
                                Text("MENY")
                            }
                            .font(.system(size: 16, weight: .bold, design: .monospaced))
                            .foregroundColor(theme.activeColor)
                        }
                        Spacer()
                        CoinCounterView(coins: engine.coins, theme: theme)
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                    Spacer()
                    
                    // --- HEADER ---
                    Text(engine.currentLevel.questionText.uppercased())
                        .font(.system(size: 30, weight: .heavy, design: theme.fontDesign))
                        .foregroundColor(theme.activeColor)
                    
                    Spacer()
                    
                    // --- URSKIVE OMRÅDE (Sveip for å bytte design) ---
                    TabView {
                        ClassicClockView(hour: engine.currentLevel.targetHour, minute: engine.currentLevel.targetMinute, theme: theme)
                            .padding(15)
                        MinimalClockView(hour: engine.currentLevel.targetHour, minute: engine.currentLevel.targetMinute, theme: theme)
                            .padding(15)
                        RomanClockView(hour: engine.currentLevel.targetHour, minute: engine.currentLevel.targetMinute, theme: theme).padding(15)
                        PlayfulClockView(hour: engine.currentLevel.targetHour, minute: engine.currentLevel.targetMinute, theme: theme).padding(15)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .always))
                    .frame(maxWidth: 350, maxHeight: 350)
                    .modifier(ShakeEffect(animatableData: engine.shakeTrigger ? 1 : 0))
                    
                    if engine.isCompleted {
                        LevelCompleteView(
                            theme: theme,
                            wpm: 0,
                            accuracy: 100,
                            bonusWPM: 0,
                            bonusAccuracy: 0,
                            onReset: engine.reset,
                            onNext: engine.nextLevel
                        )
                    }
                    
                    Spacer()
                    
                    // --- INPUT OMRÅDE NEDERST ---
                    if !engine.isCompleted {
                        HStack(spacing: 20) {
                            Button("Gjett 14:00") { engine.checkInput(hour: 14, minute: 0) }
                                .buttonStyle(TimeInputButtonStyle(theme: theme))
                            
                            Button("Gjett 14:30") { engine.checkInput(hour: 14, minute: 30) }
                                .buttonStyle(TimeInputButtonStyle(theme: theme))
                        }
                        .padding(.bottom, 30)
                    }
                }
            }
        }
    }
}

struct TimeInputButtonStyle: ButtonStyle {
    var theme: AppTheme
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title2.bold())
            .padding()
            .background(theme.kbdKeyFill)
            .foregroundColor(theme.activeColor)
            .cornerRadius(15)
            .overlay(RoundedRectangle(cornerRadius: 15).stroke(theme.kbdBorder, lineWidth: 2))
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}
