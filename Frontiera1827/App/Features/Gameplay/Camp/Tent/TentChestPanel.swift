import SwiftUI

/// Presenta il contenuto della cassa e le operazioni disponibili nella tenda.
struct TentChestPanel: View {
    let chest: WorldObject
    let storedObjects: [WorldObject]
    let carriedObjects: [WorldObject]
    let onStore: (WorldObject) -> Void
    let onRetrieve: (WorldObject) -> Void
    let onClose: () -> Void

    private let parchment = Color(red: 0.91, green: 0.82, blue: 0.64)
    private let ink = Color(red: 0.16, green: 0.11, blue: 0.07)
    private let gold = Color(red: 0.66, green: 0.45, blue: 0.21)
    @State private var isStoredObjectsExpanded = false
    @State private var isCarriedObjectsExpanded = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.opacity(0.72)
                    .ignoresSafeArea()
                    .onTapGesture(perform: onClose)

                ScrollView {
                    VStack(alignment: .leading, spacing: 13) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("BAULE DELLA TENDA")
                                    .font(.system(size: 17, weight: .black, design: .serif))
                                    .tracking(0.8)
                                Text("Abiti, armi, munizioni e attrezzatura")
                                    .font(.system(size: 11, design: .serif))
                                    .foregroundStyle(ink.opacity(0.72))
                            }

                            Spacer(minLength: 8)

                            Button(action: onClose) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 23))
                                    .foregroundStyle(ink.opacity(0.75))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Chiudi il baule")
                        }
                        .foregroundStyle(ink)

                        Rectangle().fill(gold).frame(height: 1)

                        sectionHeader("NEL BAULE · \(storedObjects.count)", isExpanded: isStoredObjectsExpanded) {
                            isStoredObjectsExpanded.toggle()
                        }

                        if isStoredObjectsExpanded {
                            if storedObjects.isEmpty {
                                Text("Il baule è vuoto.")
                                    .font(.system(size: 12, design: .serif))
                                    .foregroundStyle(ink)
                            } else {
                                ForEach(storedObjects) { item in
                                    objectRow(item, buttonTitle: "PRENDI") {
                                        onRetrieve(item)
                                    }
                                }
                            }
                        }

                        sectionHeader(
                            "OGGETTI TRASPORTATI · \(carriedObjects.count)", isExpanded: isCarriedObjectsExpanded
                        ) {
                            isCarriedObjectsExpanded.toggle()
                        }
                        .padding(.top, 3)

                        if isCarriedObjectsExpanded {
                            if carriedObjects.isEmpty {
                                Text("Non hai abiti, armi o attrezzatura da riporre.")
                                    .font(.system(size: 12, design: .serif))
                                    .foregroundStyle(ink)
                            } else {
                                ForEach(carriedObjects) { item in
                                    objectRow(item, buttonTitle: "RIPONI") {
                                        onStore(item)
                                    }
                                }
                            }
                        }
                    }
                    .padding(18)
                    .frame(maxWidth: 520, alignment: .leading)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(red: 0.94, green: 0.86, blue: 0.70),
                                Color(red: 0.83, green: 0.70, blue: 0.49)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 7)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 7)
                            .stroke(gold, lineWidth: 1.5)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height, alignment: .center)
                }
                .scrollIndicators(.hidden)
            }
        }
        .onAppear {
            isStoredObjectsExpanded = false
            isCarriedObjectsExpanded = false
        }
    }

    private func sectionHeader(
        _ title: String,
        isExpanded: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 10, weight: .black, design: .serif))
                    .tracking(1)

                Spacer()

                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.system(size: 9, weight: .bold))
            }
            .foregroundStyle(ink.opacity(0.75))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(.isButton)
    }

    private func objectRow(
        _ item: WorldObject,
        buttonTitle: String,
        action: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 8) {
            Image(systemName: symbol(for: item.category))
                .foregroundStyle(gold)
                .frame(width: 20)

            Text(item.name)
                .font(.system(size: 12, weight: .semibold, design: .serif))
                .foregroundStyle(ink)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 6)

            Button(buttonTitle, action: action)
                .font(.system(size: 9, weight: .bold, design: .serif))
                .foregroundStyle(parchment)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(ink, in: RoundedRectangle(cornerRadius: 4))
        }
        .padding(8)
        .background(parchment.opacity(0.65), in: RoundedRectangle(cornerRadius: 4))
    }

    private func symbol(for category: WorldObjectCategory) -> String {
        switch category {
        case .clothing: "tshirt.fill"
        case .weapon: "scope"
        case .ammunition: "circle.grid.3x3.fill"
        case .tool: "wrench.and.screwdriver.fill"
        case .accessory: "person.crop.circle"
        case .material: "shippingbox.fill"
        case .furniture: "chair.lounge.fill"
        case .food: "carrot.fill"
        case .drink: "drop.fill"
        case .container: "shippingbox"
        case .other: "shippingbox"
        }
    }
}
