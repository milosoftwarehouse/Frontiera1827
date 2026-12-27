import SwiftUI

/// Mostra gli oggetti nel deposito a terra selezionato e consente di recuperarli.
struct GroundDepositPanel: View {

    let deposit: WorldInspectionPoint
    let objects: [WorldObject]

    let onPickUp: (WorldObject) -> Void
    let onClose: () -> Void

    private let darkInk = Color(
        red: 0.19,
        green: 0.12,
        blue: 0.07
    )

    private let parchmentLight = Color(
        red: 0.94,
        green: 0.86,
        blue: 0.70
    )

    private let gold = Color(
        red: 0.66,
        green: 0.45,
        blue: 0.21
    )

    var body: some View {

        ZStack {

            Color.black
                .opacity(0.72)
                .ignoresSafeArea()
                .onTapGesture {
                    onClose()
                }

            VStack(spacing: 0) {

                header

                Rectangle()
                    .fill(gold)
                    .frame(height: 1)

                ScrollView {

                    VStack(alignment: .leading, spacing: 10) {

                        Text(deposit.description)
                            .font(
                                .system(
                                    size: 12,
                                    design: .serif
                                )
                            )
                            .foregroundStyle(darkInk)
                            .fixedSize(
                                horizontal: false,
                                vertical: true
                            )

                        HStack {

                            Text("OGGETTI DEPOSITATI")
                                .font(
                                    .system(
                                        size: 9,
                                        weight: .black,
                                        design: .serif
                                    )
                                )
                                .tracking(1.2)
                                .foregroundStyle(
                                    darkInk.opacity(0.7)
                                )

                            Spacer()

                            Text("\(objects.count)")
                                .font(
                                    .system(
                                        size: 10,
                                        weight: .bold,
                                        design: .serif
                                    )
                                )
                                .foregroundStyle(darkInk)
                        }
                        .padding(.top, 8)

                        Rectangle()
                            .fill(gold.opacity(0.5))
                            .frame(height: 1)

                        if objects.isEmpty {

                            emptyState

                        } else {

                            ForEach(objects) { object in

                                objectRow(object)
                            }
                        }
                    }
                    .padding(14)
                }
                .scrollIndicators(.hidden)

                footer
            }
            .frame(maxWidth: 430)
            .frame(maxHeight: 520)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.94, green: 0.86, blue: 0.70),
                        Color(red: 0.83, green: 0.70, blue: 0.49)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(
                RoundedRectangle(cornerRadius: 7)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 7)
                    .stroke(gold, lineWidth: 2)
                    .padding(3)
            }
            .shadow(
                color: .black.opacity(0.5),
                radius: 20,
                y: 8
            )
            .padding(GameLayout.margin)
        }
    }

    // MARK: - Intestazione

    private var header: some View {

        HStack {

            Image(systemName: "shippingbox.fill")
                .font(.system(size: 21))
                .foregroundStyle(gold)

            VStack(alignment: .leading, spacing: 3) {

                Text(deposit.name)
                    .font(
                        .system(
                            size: 15,
                            weight: .black,
                            design: .serif
                        )
                    )
                    .foregroundStyle(darkInk)

                Text("DEPOSITO SULLA SCENA")
                    .font(
                        .system(
                            size: 8,
                            weight: .bold,
                            design: .serif
                        )
                    )
                    .tracking(1.2)
                    .foregroundStyle(darkInk.opacity(0.65))
            }

            Spacer()

            Button {
                onClose()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(darkInk.opacity(0.7))
            }
            .buttonStyle(.plain)
        }
        .padding(15)
    }

    // MARK: - Deposito vuoto

    private var emptyState: some View {

        VStack(spacing: 9) {

            Image(systemName: "shippingbox")
                .font(.system(size: 31))
                .foregroundStyle(gold)

            Text("IL DEPOSITO È VUOTO")
                .font(
                    .system(
                        size: 11,
                        weight: .black,
                        design: .serif
                    )
                )
                .tracking(1)
                .foregroundStyle(darkInk)

            Text(
                "Non ci sono oggetti da raccogliere in questo punto."
            )
            .font(
                .system(
                    size: 11,
                    design: .serif
                )
            )
            .foregroundStyle(darkInk.opacity(0.75))
            .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
    }

    // MARK: - Riga dell’oggetto

    private func objectRow(
        _ object: WorldObject
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            HStack(spacing: 10) {

                Image(systemName: "cube.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(gold)
                    .frame(width: 30)

                VStack(alignment: .leading, spacing: 3) {

                    Text(object.name)
                        .font(
                            .system(
                                size: 12,
                                weight: .bold,
                                design: .serif
                            )
                        )
                        .foregroundStyle(darkInk)

                    Text("Oggetto a terra")
                        .font(
                            .system(
                                size: 9,
                                design: .serif
                            )
                        )
                        .foregroundStyle(
                            darkInk.opacity(0.65)
                        )
                }

                Spacer()
            }

            Button {

                onPickUp(object)

            } label: {

                HStack {

                    Image(systemName: "hand.raised.fill")

                    Text("RACCOGLI")
                }
                .font(
                    .system(
                        size: 9,
                        weight: .bold,
                        design: .serif
                    )
                )
                .tracking(0.8)
                .foregroundStyle(parchmentLight)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(darkInk)
                .clipShape(
                    RoundedRectangle(cornerRadius: 4)
                )
            }
            .buttonStyle(.plain)
        }
        .padding(10)
        .background(
            parchmentLight.opacity(0.65)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 4)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 4)
                .stroke(
                    gold.opacity(0.35),
                    lineWidth: 1
                )
        }
    }

    // MARK: - Piè di pagina

    private var footer: some View {

        Button {
            onClose()
        } label: {

            Text("CHIUDI")
                .font(
                    .system(
                        size: 10,
                        weight: .bold,
                        design: .serif
                    )
                )
                .tracking(1.5)
                .foregroundStyle(parchmentLight)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(darkInk)
        }
        .buttonStyle(.plain)
    }
}
