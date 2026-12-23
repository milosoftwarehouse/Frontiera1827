import SwiftUI

/// Controlla i punti disponibili e i limiti applicati alla creazione del personaggio.
struct CharacterStatsAllocationView: View {
    let onConfirm: ([String: Int], [String: Int]) -> Void

    @State private var attributeValues: [String: Int] =
        Dictionary(
            uniqueKeysWithValues: CharacterAttribute.allCases.map {
                ($0.rawValue, 2)
            })

    @State private var abilityValues: [String: Int] =
        Dictionary(
            uniqueKeysWithValues: CharacterAbility.allCases.map {
                ($0.rawValue, 0)
            })

    private let availableAttributeValues = [2, 3, 4]
    private let requiredAttributeValues = [2, 2, 3, 3, 4]
    private let gold = Color(red: 0.88, green: 0.73, blue: 0.48)

    private var attributesAreValid: Bool {
        attributeValues.values.sorted() == requiredAttributeValues
    }

    private var assignedAbilityPoints: Int {
        abilityValues.values.reduce(0, +)
    }

    private var remainingAbilityPoints: Int {
        18 - assignedAbilityPoints
    }

    private var abilitiesAreValid: Bool {
        assignedAbilityPoints == 18 && abilityValues.values.allSatisfy { (0...3).contains($0) }
    }

    private var canConfirm: Bool {
        attributesAreValid && abilitiesAreValid
    }

    var body: some View {
        ZStack {
            Image("MainMenuBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .overlay {
                    LinearGradient(
                        colors: [.black.opacity(0.82), .black.opacity(0.62), .black.opacity(0.90)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()
                }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    AllocationHeader(gold: gold)

                    AllocationPanel(
                        title: "ATTRIBUTI",
                        subtitle: "Distribuisci i valori 4, 3, 3, 2 e 2.",
                        symbol: "chart.bar.xaxis",
                        gold: gold
                    ) {
                        VStack(spacing: 9) {
                            Button(action: randomizeAttributes) {
                                Label("GENERA ATTRIBUTI CASUALI", systemImage: "die.face.5.fill")
                                    .font(.system(size: 11, weight: .bold, design: .serif))
                                    .tracking(0.9)
                                    .foregroundStyle(gold)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 11)
                                    .background(gold.opacity(0.10), in: RoundedRectangle(cornerRadius: 9))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 9)
                                            .stroke(gold.opacity(0.35), lineWidth: 1)
                                    }
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint("Assegna casualmente i valori 4, 3, 3, 2 e 2 agli attributi.")

                            ForEach(CharacterAttribute.allCases) { attribute in
                                AttributeAllocationRow(
                                    title: attribute.rawValue,
                                    value: attributeBinding(for: attribute),
                                    values: availableAttributeValues,
                                    gold: gold
                                )
                            }

                            AllocationStatusRow(
                                isValid: attributesAreValid,
                                validText: "Distribuzione corretta",
                                invalidText: "Assegna esattamente 4, 3, 3, 2 e 2",
                                gold: gold
                            )
                        }
                    }

                    AllocationPanel(
                        title: "ABILITÀ",
                        subtitle: "Distribuisci 18 punti, fino a 3 per abilità.",
                        symbol: "scope",
                        gold: gold
                    ) {
                        VStack(spacing: 9) {
                            Button(action: randomizeAbilities) {
                                Label("GENERA ABILITÀ CASUALI", systemImage: "die.face.5.fill")
                                    .font(.system(size: 11, weight: .bold, design: .serif))
                                    .tracking(0.9)
                                    .foregroundStyle(gold)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 11)
                                    .background(gold.opacity(0.10), in: RoundedRectangle(cornerRadius: 9))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 9)
                                            .stroke(gold.opacity(0.35), lineWidth: 1)
                                    }
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint("Distribuisce casualmente tutti i 18 punti, fino a 3 per abilità.")

                            AbilityPointsSummary(
                                remaining: remainingAbilityPoints,
                                gold: gold
                            )

                            ForEach(CharacterAbility.allCases) { ability in
                                AbilityAllocationRow(
                                    title: ability.rawValue,
                                    value: abilityValues[ability.rawValue, default: 0],
                                    canDecrease: abilityValues[ability.rawValue, default: 0] > 0,
                                    canIncrease: abilityValues[ability.rawValue, default: 0] < 3
                                        && remainingAbilityPoints > 0,
                                    gold: gold,
                                    onDecrease: { changeAbility(ability, by: -1) },
                                    onIncrease: { changeAbility(ability, by: 1) }
                                )
                            }

                            AllocationStatusRow(
                                isValid: abilitiesAreValid,
                                validText: "Hai distribuito tutti i 18 punti",
                                invalidText: "Assegna tutti i punti disponibili",
                                gold: gold
                            )
                        }
                    }

                    Button {
                        onConfirm(attributeValues, abilityValues)
                    } label: {
                        HStack(spacing: 10) {
                            Text("CONFERMA PERSONAGGIO")
                                .font(.system(size: 15, weight: .bold, design: .serif))
                                .tracking(1.4)
                            Image(systemName: "arrow.right")
                                .font(.system(size: 13, weight: .bold))
                        }
                        .foregroundStyle(canConfirm ? Color(red: 0.12, green: 0.09, blue: 0.06) : .white.opacity(0.52))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .background(
                            canConfirm ? gold : Color.white.opacity(0.12),
                            in: RoundedRectangle(cornerRadius: 10)
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(gold.opacity(canConfirm ? 0.9 : 0.25), lineWidth: 1)
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(!canConfirm)
                    .padding(.top, 2)
                    .padding(.bottom, 20)
                }
                .padding(.horizontal, 18)
                .padding(.top, 26)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func randomizeAttributes() {
        let values = requiredAttributeValues.shuffled()
        attributeValues = Dictionary(
            uniqueKeysWithValues: zip(CharacterAttribute.allCases, values).map { attribute, value in
                (attribute.rawValue, value)
            }
        )
    }

    private func randomizeAbilities() {
        var randomizedValues = Dictionary(
            uniqueKeysWithValues: CharacterAbility.allCases.map { ($0.rawValue, 0) }
        )

        for _ in 0..<18 {
            let availableAbilities = CharacterAbility.allCases.filter {
                randomizedValues[$0.rawValue, default: 0] < 3
            }
            guard let ability = availableAbilities.randomElement() else { return }
            randomizedValues[ability.rawValue, default: 0] += 1
        }

        abilityValues = randomizedValues
    }

    private func attributeBinding(for attribute: CharacterAttribute) -> Binding<Int> {
        Binding(
            get: { attributeValues[attribute.rawValue, default: 2] },
            set: { attributeValues[attribute.rawValue] = $0 }
        )
    }

    private func changeAbility(_ ability: CharacterAbility, by amount: Int) {
        let currentValue = abilityValues[ability.rawValue, default: 0]
        let newValue = currentValue + amount

        guard (0...3).contains(newValue) else { return }
        guard amount <= 0 || remainingAbilityPoints > 0 else { return }

        abilityValues[ability.rawValue] = newValue
    }
}

private struct AllocationHeader: View {
    let gold: Color

    var body: some View {
        VStack(spacing: 10) {
            Label("SCHEDA DEL PERSONAGGIO", systemImage: "scroll")
                .font(.system(size: 11, weight: .bold, design: .serif))
                .tracking(2.2)
                .foregroundStyle(gold)

            Text("Costruisci il tuo personaggio")
                .font(.system(size: 28, weight: .bold, design: .serif))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)

            Text("Definisci le tue qualità e distribuisci i punti abilità.")
                .font(.system(size: 14, design: .serif))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 2)
    }
}

private struct AllocationPanel<Content: View>: View {
    let title: String
    let subtitle: String
    let symbol: String
    let gold: Color
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: symbol)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(gold)
                    .frame(width: 38, height: 38)
                    .background(gold.opacity(0.12), in: RoundedRectangle(cornerRadius: 9))

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 17, weight: .bold, design: .serif))
                        .tracking(1.8)
                        .foregroundStyle(gold)
                    Text(subtitle)
                        .font(.system(size: 12, design: .serif))
                        .foregroundStyle(.white.opacity(0.68))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Rectangle()
                .fill(gold.opacity(0.24))
                .frame(height: 1)

            content
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [Color(red: 0.13, green: 0.105, blue: 0.075).opacity(0.97), .black.opacity(0.88)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 14)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .stroke(gold.opacity(0.40), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.32), radius: 14, y: 6)
    }
}

private struct AttributeAllocationRow: View {
    let title: String
    @Binding var value: Int
    let values: [Int]
    let gold: Color

    var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.system(size: 14, weight: .medium, design: .serif))
                .foregroundStyle(.white)
                .lineLimit(1)

            Spacer(minLength: 4)

            Picker(title, selection: $value) {
                ForEach(values, id: \.self) { option in
                    Text("\(option)").tag(option)
                }
            }
            .pickerStyle(.segmented)
            .tint(gold)
            .frame(width: 138)
            .accessibilityLabel("Valore di \(title)")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 9))
    }
}

private struct AbilityPointsSummary: View {
    let remaining: Int
    let gold: Color

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("PUNTI DISPONIBILI")
                    .font(.system(size: 10, weight: .bold, design: .serif))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(0.62))
                Text(remaining == 0 ? "Distribuzione completata" : "Scegli dove investirli")
                    .font(.system(size: 12, design: .serif))
                    .foregroundStyle(.white.opacity(0.82))
            }

            Spacer()

            Text("\(remaining)")
                .font(.system(size: 25, weight: .bold, design: .serif).monospacedDigit())
                .foregroundStyle(remaining == 0 ? Color.green : gold)
            Text("/ 18")
                .font(.system(size: 12, weight: .medium, design: .serif).monospacedDigit())
                .foregroundStyle(.white.opacity(0.58))
                .padding(.leading, -7)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(gold.opacity(0.08), in: RoundedRectangle(cornerRadius: 9))
    }
}

private struct AbilityAllocationRow: View {
    let title: String
    let value: Int
    let canDecrease: Bool
    let canIncrease: Bool
    let gold: Color
    let onDecrease: () -> Void
    let onIncrease: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Text(title)
                .font(.system(size: 13, weight: .medium, design: .serif))
                .foregroundStyle(.white)
                .lineLimit(1)

            Spacer(minLength: 4)

            Button(action: onDecrease) {
                Image(systemName: "minus")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(canDecrease ? gold : .white.opacity(0.32))
                    .frame(width: 34, height: 34)
                    .background(.white.opacity(0.06), in: Circle())
            }
            .buttonStyle(.plain)
            .disabled(!canDecrease)
            .accessibilityLabel("Riduci \(title)")

            Text("\(value)")
                .font(.system(size: 16, weight: .bold, design: .serif).monospacedDigit())
                .foregroundStyle(.white)
                .frame(width: 24)
                .contentTransition(.numericText())

            Button(action: onIncrease) {
                Image(systemName: "plus")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(canIncrease ? Color(red: 0.12, green: 0.09, blue: 0.06) : .white.opacity(0.32))
                    .frame(width: 34, height: 34)
                    .background(canIncrease ? gold : .white.opacity(0.06), in: Circle())
            }
            .buttonStyle(.plain)
            .disabled(!canIncrease)
            .accessibilityLabel("Aumenta \(title)")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 9))
    }
}

private struct AllocationStatusRow: View {
    let isValid: Bool
    let validText: String
    let invalidText: String
    let gold: Color

    var body: some View {
        Label(
            isValid ? validText : invalidText,
            systemImage: isValid ? "checkmark.circle.fill" : "info.circle.fill"
        )
        .font(.system(size: 11, weight: .medium, design: .serif))
        .foregroundStyle(isValid ? Color.green.opacity(0.95) : gold.opacity(0.88))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 2)
    }
}
