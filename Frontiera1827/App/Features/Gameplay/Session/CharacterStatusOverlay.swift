import SwiftUI

struct CharacterStatusOverlay<Portrait: View, Content: View>: View {
    let characterName: String
    let country: String
    let portrait: Portrait
    let content: Content
    let close: () -> Void
    let openCharacterSheet: () -> Void

    init(
        characterName: String,
        country: String,
        portrait: Portrait,
        close: @escaping () -> Void,
        openCharacterSheet: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.characterName = characterName
        self.country = country
        self.portrait = portrait
        self.content = content()
        self.close = close
        self.openCharacterSheet = openCharacterSheet
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.72)
                .ignoresSafeArea()
                .onTapGesture(perform: close)

            VStack(spacing: 14) {
                HStack(spacing: 12) {
                    portrait
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color(red: 0.94, green: 0.86, blue: 0.70))
                        .frame(width: 46, height: 46)
                        .background(Color(red: 0.055, green: 0.045, blue: 0.03), in: RoundedRectangle(cornerRadius: 12))

                    VStack(alignment: .leading, spacing: 3) {
                        Text("IL PROTAGONISTA")
                            .font(.system(size: 9, weight: .bold, design: .serif))
                            .tracking(2)
                            .foregroundStyle(Color(red: 0.055, green: 0.045, blue: 0.03).opacity(0.62))

                        Text(characterName)
                            .font(.system(size: 20, weight: .black, design: .serif))
                            .foregroundStyle(Color(red: 0.055, green: 0.045, blue: 0.03))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)

                        Text(country.uppercased())
                            .font(.system(size: 9, weight: .semibold, design: .serif))
                            .tracking(1)
                            .foregroundStyle(Color(red: 0.055, green: 0.045, blue: 0.03).opacity(0.62))
                            .lineLimit(1)
                    }

                    Spacer(minLength: 4)

                    Button(action: close) {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color(red: 0.055, green: 0.045, blue: 0.03).opacity(0.72))
                            .frame(width: 34, height: 34)
                            .background(Color(red: 0.055, green: 0.045, blue: 0.03).opacity(0.09), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Chiudi pannello del protagonista")
                }
                .padding(12)
                .background(Color(red: 0.94, green: 0.86, blue: 0.70).opacity(0.56), in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(red: 0.66, green: 0.45, blue: 0.21).opacity(0.48), lineWidth: 1)
                }

                Rectangle()
                    .fill(Color(red: 0.66, green: 0.45, blue: 0.21))
                    .frame(height: 1)

                ScrollView {
                    content
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 13)
                        .padding(.bottom, 8)
                }
                .scrollIndicators(.hidden)

                Button(action: openCharacterSheet) {
                    HStack(spacing: 12) {
                        Image(systemName: "person.text.rectangle")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(Color(red: 0.94, green: 0.86, blue: 0.70))
                            .frame(width: 44, height: 44)
                            .background(Color(red: 0.055, green: 0.045, blue: 0.03), in: RoundedRectangle(cornerRadius: 10))

                        VStack(alignment: .leading, spacing: 3) {
                            Text("SCHEDA DEL PERSONAGGIO")
                                .font(.system(size: 12, weight: .black, design: .serif))
                                .tracking(0.7)
                                .foregroundStyle(Color(red: 0.055, green: 0.045, blue: 0.03))
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                            Text("Attributi, abilità e diario")
                                .font(.system(size: 10, design: .serif))
                                .foregroundStyle(Color(red: 0.055, green: 0.045, blue: 0.03).opacity(0.68))
                        }

                        Spacer(minLength: 4)
                        Image(systemName: "arrow.right")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Color(red: 0.055, green: 0.045, blue: 0.03))
                    }
                    .padding(11)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(red: 0.94, green: 0.86, blue: 0.70).opacity(0.78), in: RoundedRectangle(cornerRadius: 12))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(red: 0.66, green: 0.45, blue: 0.21), lineWidth: 1.2)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Apri la scheda completa del personaggio")
            }
            .padding(18)
            .frame(maxWidth: 480)
            .frame(maxHeight: 700)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.96, green: 0.90, blue: 0.77),
                        Color(red: 0.87, green: 0.76, blue: 0.57)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 16)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(red: 0.66, green: 0.45, blue: 0.21), lineWidth: 1.5)
                    .padding(3)
            }
            .shadow(color: .black.opacity(0.52), radius: 24, y: 10)
            .padding(16)
        }
        .accessibilityAddTraits(.isModal)
    }
}
