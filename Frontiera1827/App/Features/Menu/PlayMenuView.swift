import SwiftUI

/// Presenta le opzioni per iniziare o riprendere una partita.
struct PlayMenuView: View {
    let onNewGame: () -> Void
    let onLoadGame: () -> Void
    let onBack: () -> Void
    var hasSavedGame: Bool = false

    @State private var showingNewGameConfirmation = false

    private let gold = FrontierPalette.gold

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                MenuBackdrop()
                Color.black.opacity(0.52).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: GameLayout.inset) {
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

                        VStack(spacing: GameLayout.inset) {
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
                    .padding(.horizontal, GameLayout.inset)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, GameLayout.margin)
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .preferredColorScheme(.dark)
        .alert("INIZIARE UNA NUOVA PARTITA?", isPresented: $showingNewGameConfirmation) {
            Button("ANNULLA", role: .cancel) {}

            Button("SÌ, INIZIA", role: .destructive) {
                onNewGame()
            }
        } message: {
            Text(
                "Se confermi, non potrai più caricare la partita attuale. «Carica partita» tornerà disponibile al primo salvataggio dei nuovi progressi. Vuoi continuare?"
            )
        }
    }
}
