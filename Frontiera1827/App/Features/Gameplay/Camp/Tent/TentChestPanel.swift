import SwiftUI

/// Presenta il contenuto della cassa e le operazioni disponibili nella tenda.
struct TentChestPanel: View {
    let chest: WorldObject
    let feedback: String?
    let dressingLesson: Bool
    let storedObjects: [WorldObject]
    let carriedObjects: [WorldObject]
    let onStore: (WorldObject) -> Void
    let onRetrieve: (WorldObject) -> Void
    let onEquip: (WorldObject, String) -> Void
    let onClose: () -> Void

    private let parchment = Color(red: 0.91, green: 0.82, blue: 0.64)
    private let ink = Color(red: 0.16, green: 0.11, blue: 0.07)
    private let gold = FrontierPalette.gold
    @State private var isStoredObjectsExpanded = true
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

                        if let feedback {
                            Text(feedback).font(.callout).foregroundStyle(ink)
                        }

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
                                    objectRow(item, buttonTitle: "PRENDI", fromChest: true) {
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

                        if isCarriedObjectsExpanded || (dressingLesson && !carriedObjects.isEmpty) {
                            if carriedObjects.isEmpty {
                                Text("Non hai abiti, armi o attrezzatura da riporre.")
                                    .font(.system(size: 12, design: .serif))
                                    .foregroundStyle(ink)
                            } else {
                                ForEach(carriedObjects) { item in
                                    if dressingLesson, let slot = InventoryStorageSlots.bodySlot(for: item) {
                                        objectRow(item, buttonTitle: "INDOSSA") { onEquip(item, slot) }
                                    } else {
                                        objectRow(item, buttonTitle: "RIPONI") { onStore(item) }
                                    }
                                }
                            }
                        }
                    }
                    .padding(GameLayout.margin)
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
                    .padding(GameLayout.margin)
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height, alignment: .center)
                }
                .scrollIndicators(.hidden)
            }
        }
        .onAppear {
            isStoredObjectsExpanded = true
            isCarriedObjectsExpanded = false
        }
    }

    private func sectionHeader(
        _ title: String,
        isExpanded: Bool,
        fromChest: Bool = false,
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
        fromChest: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(item.name, systemImage: symbol(for: item.category))
                .font(.system(.subheadline, design: .serif).weight(.semibold))
                .foregroundStyle(ink)
            HStack {
                Button(buttonTitle, action: action)
                    .accessibilityLabel("\(buttonTitle) \(item.name)")
                if fromChest, let slot = InventoryStorageSlots.equipmentDestination(for: item) {
                    let title = InventoryStorageSlots.bodySlot(for: item) == nil ? "EQUIPAGGIA" : "INDOSSA"
                    Button(title) { onEquip(item, slot) }
                        .accessibilityLabel("\(title) \(item.name)")
                }
            }
            .font(.system(.footnote, design: .serif).bold())
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
