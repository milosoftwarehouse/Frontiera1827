import SwiftUI

/// Traduce i tocchi sulla scena in posizioni di deposito o selezioni di punti esistenti.
struct GroundDepositSceneOverlay: View {

    let inspectionPoints: [WorldInspectionPoint]
    let isPlacementMode: Bool

    let onPositionSelected: (WorldScenePosition) -> Void
    let onDepositSelected: (WorldInspectionPoint) -> Void

    var body: some View {

        GeometryReader { geometry in

            ZStack(alignment: .topLeading) {

                // MARK: - Scelta del punto di deposito

                if isPlacementMode {

                    Color.clear
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onEnded { value in

                                    let width = geometry.size.width
                                    let height = geometry.size.height

                                    guard width > 0, height > 0 else {
                                        return
                                    }

                                    let x = min(
                                        max(value.location.x / width, 0),
                                        1
                                    )

                                    let y = min(
                                        max(value.location.y / height, 0),
                                        1
                                    )

                                    onPositionSelected(
                                        WorldScenePosition(
                                            x: x,
                                            y: y
                                        )
                                    )
                                }
                        )
                        .zIndex(10)
                }

                // MARK: - Indicatori dei depositi esistenti

                ForEach(
                    inspectionPoints.filter {
                        $0.isPlayerCreated && $0.category == .deposit && $0.isEnabled
                    }
                ) { point in

                    Button {

                        guard !isPlacementMode else {
                            return
                        }

                        onDepositSelected(point)

                    } label: {

                        VStack(spacing: 3) {

                            Image(systemName: "shippingbox.fill")
                                .font(
                                    .system(
                                        size: 17,
                                        weight: .bold
                                    )
                                )
                                .foregroundStyle(
                                    Color(
                                        red: 0.96,
                                        green: 0.82,
                                        blue: 0.49
                                    )
                                )
                                .frame(width: 35, height: 35)
                                .background(
                                    Color(
                                        red: 0.19,
                                        green: 0.12,
                                        blue: 0.07
                                    )
                                    .opacity(0.94)
                                )
                                .clipShape(Circle())
                                .overlay {
                                    Circle()
                                        .stroke(
                                            Color(
                                                red: 0.72,
                                                green: 0.51,
                                                blue: 0.25
                                            ),
                                            lineWidth: 1.5
                                        )
                                }

                            Text(point.name)
                                .font(
                                    .system(
                                        size: 8,
                                        weight: .black,
                                        design: .serif
                                    )
                                )
                                .tracking(0.5)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(
                                    Color.black.opacity(0.82)
                                )
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 3)
                                )
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(isPlacementMode)
                    .position(
                        x: geometry.size.width * point.position.x,
                        y: geometry.size.height * point.position.y
                    )
                    .zIndex(1)
                    .accessibilityLabel(
                        "Apri deposito: \(point.name)"
                    )
                }

                // MARK: - Istruzioni per il posizionamento

                if isPlacementMode {

                    VStack {

                        Text("SCEGLI DOVE LASCIARE L'OGGETTO")
                            .font(
                                .system(
                                    size: 10,
                                    weight: .black,
                                    design: .serif
                                )
                            )
                            .tracking(0.8)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .background(
                                Color.black.opacity(0.85)
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: 4)
                            )
                            .padding(.top, 12)

                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                    .allowsHitTesting(false)
                    .zIndex(20)
                }
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
        }
    }
}
