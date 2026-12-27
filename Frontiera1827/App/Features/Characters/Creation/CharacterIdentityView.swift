import SwiftUI

/// Raccoglie i dati identificativi del protagonista prima della conferma.
struct CharacterIdentityView: View {
    let gender: ProtagonistGender
    let origin: HistoricalOrigin
    let onBack: () -> Void
    let onContinue: (String, String) -> Void

    @Environment(GameSettings.self) private var settings

    @State private var firstName = ""
    @State private var lastName = ""

    @FocusState private var focusedField: IdentityField?

    private enum IdentityField {
        case firstName
        case lastName
    }

    private let gold = FrontierPalette.gold
    private let darkWood = Color(red: 0.10, green: 0.075, blue: 0.045)

    private var isIdentityValid: Bool {
        !firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                MenuBackdrop()
                Color.black.opacity(0.74).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        Spacer()

                        Text("FRONTIERA 1827")
                            .font(.system(size: 30, weight: .bold, design: .serif))
                            .tracking(3)
                            .foregroundStyle(gold)

                        Text("IDENTITÀ DEL PROTAGONISTA")
                            .font(.system(size: 13, weight: .bold, design: .serif))
                            .tracking(2)
                            .foregroundStyle(gold.opacity(0.8))
                            .padding(.top, 12)

                        Text("Come ti chiami?")
                            .font(.system(size: 25, weight: .semibold, design: .serif))
                            .foregroundStyle(.white)
                            .padding(.top, GameLayout.inset)

                        Text("Origine: \(origin.name)")
                            .font(.system(size: 14, design: .serif))
                            .foregroundStyle(.white.opacity(0.75))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, GameLayout.inset)
                            .padding(.top, 8)

                        Button(action: generateIdentity) {
                            Label("GENERA NOME E COGNOME", systemImage: "dice.fill")
                                .font(.system(size: 12, weight: .bold, design: .serif))
                                .tracking(1.1)
                                .foregroundStyle(gold)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(darkWood.opacity(0.92))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 4)
                                        .stroke(gold.opacity(0.65), lineWidth: 1)
                                }
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, GameLayout.inset)
                        .padding(.top, GameLayout.inset)
                        .accessibilityHint(
                            "Genera un nome e un cognome coerenti con il sesso e la provenienza selezionati.")

                        VStack(alignment: .leading, spacing: GameLayout.inset) {
                            identityField(
                                title: "NOME",
                                placeholder: "Inserisci il tuo nome",
                                text: $firstName,
                                field: .firstName,
                                nextField: .lastName
                            )

                            identityField(
                                title: "COGNOME",
                                placeholder: "Inserisci il tuo cognome",
                                text: $lastName,
                                field: .lastName,
                                nextField: nil
                            )
                        }
                        .padding(.horizontal, GameLayout.inset)
                        .padding(.top, GameLayout.inset)

                        Spacer()

                        HStack(spacing: 10) {
                            Button {
                                HapticManager.shared.buttonTap(settings: settings)
                                focusedField = nil
                                onBack()
                            } label: {
                                Label("INDIETRO", systemImage: "arrow.uturn.backward")
                                    .font(.system(size: 11, weight: .bold, design: .serif))
                                    .tracking(0.8)
                                    .foregroundStyle(gold)
                                    .frame(width: 112)
                                    .frame(height: 52)
                                    .background(darkWood.opacity(0.88))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 5)
                                            .stroke(gold.opacity(0.6), lineWidth: 1.2)
                                    }
                            }
                            .buttonStyle(.plain)

                            Button {
                                guard isIdentityValid else { return }
                                HapticManager.shared.buttonTap(settings: settings)

                                focusedField = nil
                                onContinue(
                                    firstName.trimmingCharacters(in: .whitespacesAndNewlines),
                                    lastName.trimmingCharacters(in: .whitespacesAndNewlines)
                                )
                            } label: {
                                Text("CONTINUA")
                                    .font(.system(size: 12, weight: .bold, design: .serif))
                                    .tracking(1.2)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                                    .foregroundStyle(gold)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 52)
                                    .background(darkWood)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 5)
                                            .stroke(gold.opacity(0.8), lineWidth: 1.5)
                                    }
                            }
                            .buttonStyle(.plain)
                            .disabled(!isIdentityValid)
                            .opacity(isIdentityValid ? 1 : 0.4)
                        }
                        .padding(.horizontal, GameLayout.inset)
                        .padding(.bottom, GameLayout.margin)
                    }
                    .frame(maxWidth: 620, minHeight: geometry.size.height)
                    .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .onTapGesture {
                focusedField = nil
            }
        }
        .preferredColorScheme(.dark)
    }

    private func generateIdentity() {
        HapticManager.shared.buttonTap(settings: settings)
        let generatedName = CharacterNameGenerator.generate(gender: gender, origin: origin)
        firstName = generatedName.firstName
        lastName = generatedName.lastName
        focusedField = nil
    }

    private func identityField(
        title: String,
        placeholder: String,
        text: Binding<String>,
        field: IdentityField,
        nextField: IdentityField?
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 13, weight: .bold, design: .serif))
                .tracking(2)
                .foregroundStyle(gold)

            TextField(placeholder, text: text)
                .font(.system(size: 17, design: .serif))
                .foregroundStyle(.white)
                .textContentType(field == .firstName ? .givenName : .familyName)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(nextField == nil ? .done : .next)
                .focused($focusedField, equals: field)
                .onSubmit {
                    if let nextField {
                        focusedField = nextField
                    } else {
                        focusedField = nil
                    }
                }
                .padding(.horizontal, 15)
                .padding(.vertical, 17)
                .background(darkWood.opacity(0.95))
                .overlay {
                    RoundedRectangle(cornerRadius: 3)
                        .stroke(gold.opacity(0.55), lineWidth: 1)
                }
                .onChange(of: text.wrappedValue) {
                }
        }
    }
}
