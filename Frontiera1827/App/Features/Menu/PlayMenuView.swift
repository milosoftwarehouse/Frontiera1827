import SwiftUI

/// Presenta le opzioni per iniziare o riprendere una partita.
struct PlayMenuView: View {
    let onNewGame: () -> Void
    let onLoadGame: () -> Void
    let onBack: () -> Void
    var onDeleteSave: () -> Void = {}
    var hasSavedGame: Bool = false

    @State private var showingNewGameConfirmation = false

    private let gold = Color(
        red: 0.88,
        green: 0.73,
        blue: 0.48
    )

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image("MainMenuBackground")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.height
                    )
                    .clipped()

                LinearGradient(
                    colors: [.black.opacity(0.78), .black.opacity(0.38), .black.opacity(0.82)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                VStack(spacing: 30) {
                    VStack(spacing: 10) {
                        Text("FRONTIERA 1827")
                            .font(.system(size: 28, weight: .bold, design: .serif))
                            .tracking(3)
                            .foregroundStyle(gold)

                        Rectangle()
                            .fill(gold.opacity(0.7))
                            .frame(width: 120, height: 1)

                        Text("LA TUA AVVENTURA")
                            .font(.system(size: 14, weight: .medium, design: .serif))
                            .tracking(3)
                            .foregroundStyle(.white.opacity(0.8))
                    }

                    VStack(spacing: 18) {
                        MenuButton(title: "NUOVA PARTITA") {
                            if hasSavedGame {
                                showingNewGameConfirmation = true
                            } else {
                                onNewGame()
                            }
                        }

                        MenuButton(title: "CARICA PARTITA") {
                            onLoadGame()
                        }
                        .disabled(!hasSavedGame)
                        .opacity(hasSavedGame ? 1 : 0.35)

                        MenuButton(title: "TORNA AL MENU") {
                            onBack()
                        }
                    }
                    .frame(maxWidth: 340)
                }
                .padding(.horizontal, 28)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
        .alert("INIZIARE UNA NUOVA PARTITA?", isPresented: $showingNewGameConfirmation) {
            Button("ANNULLA", role: .cancel) {}

            Button("SÌ, INIZIA", role: .destructive) {
                onDeleteSave()
                onNewGame()
            }
        } message: {
            Text(
                "Iniziando una nuova partita verranno eliminati il personaggio salvato e tutti i dati della partita attuale. Vuoi continuare?"
            )
        }
    }
}
