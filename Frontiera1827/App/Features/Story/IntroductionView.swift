import SwiftUI

/// Presenta la sequenza introduttiva prima di proseguire nel gioco.
struct IntroductionView: View {
    @Environment(GameSettings.self) private var settings

    let onContinue: () -> Void

    @State private var visibleText = ""
    @State private var isComplete = false

    private let gold = Color(
        red: 0.88,
        green: 0.73,
        blue: 0.48
    )

    private let introductionText = """
        Anno del Signore 1827.

        Oltre le terre conosciute, dove le strade si perdono tra montagne, pianure e territori selvaggi, si estende una terra difficile da conquistare.

        È la Frontiera.

        Una terra di promesse e pericoli, dove la legge non sempre riesce ad arrivare e dove la sopravvivenza dipende spesso dalla forza, dal coraggio e dalla capacità di distinguere un amico da un nemico.

        In queste terre, piccoli insediamenti cercano di prosperare, commercianti attraversano territori ostili, uomini e donne inseguono fortuna, libertà o una seconda possibilità.

        Ma la Frontiera non fa sconti a nessuno.

        Qui ogni scelta ha un prezzo. Ogni incontro può cambiare il destino. E ogni vita ha una storia da raccontare.

        Benvenuto a Redstone County.
        """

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
                    colors: [.black.opacity(0.82), .black.opacity(0.52), .black.opacity(0.88)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                VStack(spacing: 18) {
                    VStack(spacing: 8) {
                        Text("PROLOGO")
                            .font(.system(size: 13, weight: .bold, design: .serif))
                            .tracking(4)
                            .foregroundStyle(gold)
                        Rectangle()
                            .fill(gold.opacity(0.65))
                            .frame(width: 70, height: 1)
                        Text("REDSTONE COUNTY · 1827")
                            .font(.system(size: 11, weight: .medium, design: .serif))
                            .tracking(2.5)
                            .foregroundStyle(.white.opacity(0.72))
                    }
                    .padding(.top, 12)

                    ScrollViewReader { proxy in
                        ScrollView(showsIndicators: false) {
                            Text(visibleText + (isComplete ? "" : "▌"))
                                .font(.system(size: 17, weight: .regular, design: .serif))
                                .foregroundStyle(Color(red: 0.96, green: 0.92, blue: 0.84))
                                .lineSpacing(9)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 26)
                                .id("introductionText")
                        }
                        .onChange(of: visibleText) {
                            withAnimation(.linear(duration: 0.03)) {
                                proxy.scrollTo("introductionText", anchor: .bottom)
                            }
                        }
                    }
                    .frame(maxWidth: 660)
                    .background(
                        LinearGradient(
                            colors: [Color(red: 0.13, green: 0.105, blue: 0.075).opacity(0.97), .black.opacity(0.92)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 14)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(gold.opacity(0.48), lineWidth: 1)
                    }
                    .shadow(color: .black.opacity(0.5), radius: 18, y: 8)

                    if isComplete {
                        MenuButton(title: "ENTRA NELLA FRONTIERA") {
                            AudioManager.shared.stopAllAudio()
                            onContinue()
                        }
                        .frame(maxWidth: 340)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    } else {
                        Button {
                            skipAnimation()
                        } label: {
                            Text("SALTA INTRODUZIONE")
                                .font(.system(size: 12, weight: .bold, design: .serif))
                                .tracking(2)
                                .foregroundStyle(gold.opacity(0.9))
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 28)
                .padding(.top, 55)
                .padding(.bottom, 35)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
        .onAppear {
            AudioManager.shared.beginIntroduction(settings: settings)
        }
        .task {
            await typeIntroduction()
        }
    }

    @MainActor
    private func typeIntroduction() async {
        for character in introductionText {
            if isComplete {
                return
            }

            visibleText.append(character)

            let delay: UInt64 =
                character == "\n"
                ? 350_000_000
                : 32_000_000

            try? await Task.sleep(nanoseconds: delay)
        }

        finishIntroduction()
    }

    private func skipAnimation() {
        finishIntroduction()
        AudioManager.shared.stopAllAudio()
        onContinue()
    }

    private func finishIntroduction() {
        AudioManager.shared.stopTypewriter()

        withAnimation(.easeIn(duration: 0.4)) {
            isComplete = true
        }
    }
}
