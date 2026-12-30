import SwiftUI

enum IllustratedScenePalette {
    static let artworkAspectRatio: CGFloat = 2.0 / 3.0
    static let parchment = Color(red: 0.88, green: 0.78, blue: 0.59)
    static let parchmentLight = Color(red: 0.94, green: 0.86, blue: 0.70)
    static let gold = Color(red: 0.66, green: 0.45, blue: 0.21)
    static let darkInk = Color(red: 0.055, green: 0.045, blue: 0.03)
}

struct IllustratedSceneCommand: Identifiable {
    let id: String
    let title: String
    let symbol: String
    let isSelected: Bool
    var isEnabled = true
    let action: () -> Void
}

struct IllustratedSceneCommandBoard: View {
    let title: String
    let commands: [IllustratedSceneCommand]

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 7), count: commands.count == 1 ? 1 : 3)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 7) {
                Image(systemName: "square.grid.3x3.fill")
                    .font(.system(size: 11, weight: .bold))
                Text(title.uppercased())
                    .font(.system(size: 10, weight: .black, design: .serif))
                    .tracking(1.3)
                Spacer(minLength: 0)
                Text("SCEGLI UN’AREA")
                    .font(.system(size: 8, weight: .bold, design: .serif))
                    .tracking(0.7)
                    .opacity(0.65)
            }
            .foregroundStyle(IllustratedScenePalette.parchmentLight)

            LazyVGrid(columns: columns, spacing: 7) {
                ForEach(commands) { command in
                    Button(action: command.action) {
                        HStack(spacing: 6) {
                            Image(systemName: command.symbol)
                                .font(.system(size: 12, weight: .bold))
                                .frame(width: 17)
                            Text(command.title.uppercased())
                                .font(.system(size: 9, weight: .bold, design: .serif))
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                            Spacer(minLength: 0)
                            if command.isSelected {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 9, weight: .black))
                            }
                        }
                        .foregroundStyle(command.isSelected ? IllustratedScenePalette.darkInk : IllustratedScenePalette.parchmentLight)
                        .padding(.horizontal, 8)
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .background(
                            command.isSelected ? IllustratedScenePalette.gold : IllustratedScenePalette.darkInk.opacity(0.88),
                            in: RoundedRectangle(cornerRadius: 6, style: .continuous)
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .strokeBorder(command.isSelected ? IllustratedScenePalette.parchmentLight : IllustratedScenePalette.gold.opacity(0.55), lineWidth: 1)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier(command.id)
                    .disabled(!command.isEnabled)
                    .opacity(command.isEnabled ? 1 : 0.48)
                    .accessibilityAddTraits(command.isSelected ? .isSelected : [])
                }
            }
        }
        .padding(9)
        .background(
            LinearGradient(
                colors: [Color(red: 0.20, green: 0.14, blue: 0.09), .black.opacity(0.88)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 9, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .strokeBorder(IllustratedScenePalette.gold.opacity(0.8), lineWidth: 1)
        }
    }
}

struct IllustratedSceneDock: View {
    let title: String
    let symbol: String
    let isSelected: Bool
    let isExpanded: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: symbol)
                    .foregroundStyle(IllustratedScenePalette.parchment)
                Text(title.uppercased())
                    .font(.system(size: 13, weight: .bold, design: .serif))
                    .tracking(0.8)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: isSelected ? "xmark" : isExpanded ? "chevron.down" : "chevron.up")
                    .font(.system(size: 14, weight: .bold))
            }
            .foregroundStyle(IllustratedScenePalette.parchmentLight)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [IllustratedScenePalette.darkInk, .black.opacity(0.5)],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                in: RoundedRectangle(cornerRadius: 6)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 6)
                    .strokeBorder(IllustratedScenePalette.gold.opacity(0.6))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(isSelected ? "Chiudi scheda" : isExpanded ? "Nascondi descrizione" : "Mostra descrizione")
    }
}

struct IllustratedSceneHeader: View {
    var body: some View {
        VStack(spacing: -2) {
            Text("FRONTIERA")
                .font(.system(size: 29, weight: .black, design: .serif))
                .tracking(5)
                .foregroundStyle(LinearGradient(
                    colors: [.white, IllustratedScenePalette.parchmentLight, Color(red: 0.79, green: 0.57, blue: 0.31)],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .lineLimit(1)
                .minimumScaleFactor(0.65)

            HStack(spacing: 10) {
                Rectangle()
                    .fill(LinearGradient(colors: [.clear, IllustratedScenePalette.gold], startPoint: .leading, endPoint: .trailing))
                    .frame(height: 1)
                Rectangle().fill(IllustratedScenePalette.gold).frame(width: 5, height: 5).rotationEffect(.degrees(45))
                Text("1827")
                    .font(.system(size: 14, weight: .bold, design: .serif))
                    .tracking(5)
                    .foregroundStyle(IllustratedScenePalette.parchment)
                    .fixedSize()
                Rectangle().fill(IllustratedScenePalette.gold).frame(width: 5, height: 5).rotationEffect(.degrees(45))
                Rectangle()
                    .fill(LinearGradient(colors: [IllustratedScenePalette.gold, .clear], startPoint: .leading, endPoint: .trailing))
                    .frame(height: 1)
            }
            .frame(maxWidth: 250)
        }
        .shadow(color: .black, radius: 3, y: 2)
        .frame(height: 52)
        .accessibilityElement(children: .combine)
    }
}

struct IllustratedCharacterBar<Portrait: View, Clock: View>: View {
    let name: String
    let condition: String
    let portrait: Portrait
    let clock: Clock
    let location: String
    let hydration: Int
    let energy: Int
    let fatigue: Int
    let showStatus: () -> Void

    init(
        name: String,
        condition: String,
        location: String,
        hydration: Int,
        energy: Int,
        fatigue: Int,
        showStatus: @escaping () -> Void,
        @ViewBuilder portrait: () -> Portrait,
        @ViewBuilder clock: () -> Clock
    ) {
        self.name = name
        self.condition = condition
        self.location = location
        self.hydration = hydration
        self.energy = energy
        self.fatigue = fatigue
        self.showStatus = showStatus
        self.portrait = portrait()
        self.clock = clock()
    }

    var body: some View {
        HStack(spacing: 8) {
            Button(action: showStatus) {
                HStack(spacing: 7) {
                    portrait
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(IllustratedScenePalette.gold, lineWidth: 1.5))
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 1) {
                        Text(name)
                            .font(.system(size: 13, weight: .bold, design: .serif))
                            .foregroundStyle(IllustratedScenePalette.parchmentLight)
                            .lineLimit(1)
                        Text(condition)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(IllustratedScenePalette.parchment)
                            .lineLimit(1)
                        HStack(spacing: 7) {
                            Label("\(hydration)%", systemImage: "drop.fill")
                                .accessibilityLabel("Idratazione \(hydration)%")
                            Label("\(energy)%", systemImage: "bolt.fill")
                                .accessibilityLabel("Energia \(energy)%")
                            Label("\(fatigue)%", systemImage: "bed.double.fill")
                                .accessibilityLabel("Fatica \(fatigue)%")
                        }
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(IllustratedScenePalette.parchmentLight)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    }

                    Image(systemName: "chevron.up.circle.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(IllustratedScenePalette.gold)
                }
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Condizioni di \(name)")
            .accessibilityHint("Mostra ora, condizioni e riepilogo del personaggio")

            Rectangle()
                .fill(IllustratedScenePalette.gold.opacity(0.65))
                .frame(width: 1, height: 32)

            VStack(spacing: 3) {
                clock.foregroundStyle(IllustratedScenePalette.parchmentLight)
                Text(location.uppercased())
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 86)
                    .font(.system(size: 8, weight: .bold, design: .serif))
                    .tracking(0.8)
                    .foregroundStyle(IllustratedScenePalette.parchmentLight)
            }
            .fixedSize(horizontal: true, vertical: false)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .frame(minHeight: 60, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [IllustratedScenePalette.darkInk.opacity(0.88), .black.opacity(0.94)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .overlay(alignment: .top) {
            Rectangle().fill(IllustratedScenePalette.gold.opacity(0.8)).frame(height: 1)
        }
    }
}

struct IllustratedSceneLayout<Header: View, CharacterBar: View, Artwork: View, Controls: View>: View {
    let header: Header
    let characterBar: CharacterBar
    let artwork: Artwork
    let headerHeight: CGFloat
    let errorMessage: String?
    let backdropArtwork: String?
    let controls: (CGFloat) -> Controls

    init(
        headerHeight: CGFloat = 52,
        errorMessage: String? = nil,
        backdropArtwork: String? = nil,
        @ViewBuilder header: () -> Header,
        @ViewBuilder characterBar: () -> CharacterBar,
        @ViewBuilder artwork: () -> Artwork,
        @ViewBuilder controls: @escaping (CGFloat) -> Controls
    ) {
        self.headerHeight = headerHeight
        self.errorMessage = errorMessage
        self.backdropArtwork = backdropArtwork
        self.header = header()
        self.characterBar = characterBar()
        self.artwork = artwork()
        self.controls = controls
    }

    var body: some View {
        GeometryReader { area in
            let wide = area.size.width > area.size.height
            let titleHeight = headerHeight
            let controlHeight: CGFloat = 44
            let available = max(0, area.size.height - titleHeight - controlHeight)
            let sceneWidth = min(area.size.width, available * 2 / 3)

            HStack(spacing: 8) {
                if wide {
                    artwork
                    VStack(spacing: 4) {
                        header
                        Spacer(minLength: 0)
                        controls(max(44, area.size.height - (titleHeight == 0 ? 252 : 176)))
                        characterBar.frame(height: 60)
                    }
                    .frame(width: min(
                        area.size.width * 0.6,
                        max(area.size.width * 0.48, area.size.width - area.size.height * 2 / 3 - 8)
                    ))
                } else {
                    VStack(spacing: 0) {
                        if titleHeight > 0 {
                            header.frame(height: titleHeight)
                        }
                        artwork.frame(
                            width: sceneWidth,
                            height: sceneWidth / IllustratedScenePalette.artworkAspectRatio
                        )
                        Spacer(minLength: 0)
                    }
                    .frame(width: sceneWidth, height: area.size.height, alignment: .top)
                    .overlay(alignment: .bottom) {
                        VStack(spacing: 0) {
                            controls(area.size.height * 0.49)
                            characterBar.frame(height: 60)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .top) {
                if let errorMessage {
                    Text(errorMessage)
                        .font(.callout)
                        .foregroundStyle(.white)
                        .padding(10)
                        .background(.black.opacity(0.9), in: RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            ZStack {
                IllustratedScenePalette.darkInk
                if let backdropArtwork {
                    Image(backdropArtwork)
                        .resizable()
                        .scaledToFill()
                        .blur(radius: 24)
                        .opacity(0.24)
                        .accessibilityHidden(true)
                }
            }
            .clipped()
            .ignoresSafeArea()
        }
    }
}
