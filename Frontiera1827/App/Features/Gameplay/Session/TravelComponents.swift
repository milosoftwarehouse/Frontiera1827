import SwiftUI

enum TrailPalette {
    static let pine = FrontierPalette.pine
    static let panel = FrontierPalette.pineLight
    static let gold = FrontierPalette.gold
    static let paper = FrontierPalette.paper
}

struct TrailMetric: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Label(title, systemImage: icon)
                .font(.caption.weight(.medium)).foregroundStyle(TrailPalette.gold)
            Text(value).font(.system(.subheadline, design: .serif).bold()).monospacedDigit()
                .foregroundStyle(TrailPalette.paper)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

struct RouteMetrics: View {
    let kilometers: Double
    let minutes: Int
    let status: TrailStatus
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(alignment: .top, spacing: 8))
        layout {
            TrailMetric(title: "Distanza", value: kilometers.formatted(.number.precision(.fractionLength(1))) + " km", icon: "signpost.right")
            TrailMetric(title: "Durata", value: TravelState.duration(minutes), icon: "hourglass")
            TrailMetric(title: "Arrivo", value: status.arrival(after: minutes), icon: "clock")
        }
        .padding(12)
        .background(TrailPalette.panel, in: RoundedRectangle(cornerRadius: 13))
    }
}

struct TrailVitals: View {
    let status: TrailStatus
    @State private var details = false

    var body: some View {
        DisclosureGroup(isExpanded: $details) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Fatica \(status.fatigue)% · Otre \(status.water) ml")
                Text("Cavallo · Cura \(Int(status.horse.condition))% · Cibo \(Int(status.horse.feed))% · Acqua \(Int(status.horse.water))%")
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(.top, 6)
        } label: {
            HStack {
                TrailMetric(title: "Energia", value: "\(status.energy)%", icon: "bolt.fill")
                TrailMetric(title: "Idratazione", value: "\(status.hydration)%", icon: "drop.fill")
                TrailMetric(title: "Cavallo", value: "\(Int(status.horse.condition))%", icon: "horseshoe")
            }
        }
        .tint(TrailPalette.gold)
        .padding(12).background(TrailPalette.panel, in: RoundedRectangle(cornerRadius: 13))
    }
}

struct TrailDestinationList: View {
    let markers: [TravelMapMarker]
    let routes: [String: [CGPoint]]
    let choose: (TravelMapMarker) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""

    var body: some View {
        NavigationStack {
            List {
                ForEach(markers.filter {
                    search.isEmpty || $0.id.localizedStandardContains(search)
                }.sorted { $0.id < $1.id }) { marker in
                    Button {
                        dismiss()
                        choose(marker)
                    } label: {
                        HStack(spacing: 12) {
                            TravelPainting(art: .place(marker.id)).frame(width: 56, height: 56)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            VStack(alignment: .leading) {
                                Text(marker.id).font(.headline)
                                if marker.isExpansionLocked {
                                    Label("Espansione", systemImage: "lock.fill")
                                } else {
                                    let km = CountyRoads.length(routes[marker.id] ?? [])
                                    Text(km == 0 ? "Sei qui" : km.formatted(.number.precision(.fractionLength(1))) + " km")
                                }
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .foregroundStyle(TrailPalette.paper)
                    }
                    .listRowBackground(TrailPalette.panel)
                }
            }
            .scrollContentBackground(.hidden).background(TrailPalette.pine)
            .navigationTitle("Località")
            .searchable(text: $search, prompt: "Cerca nella contea")
            .toolbar { Button("Chiudi") { dismiss() } }
        }
        .tint(TrailPalette.gold).preferredColorScheme(.dark)
    }
}

struct TrailRouteCard: View {
    let marker: TravelMapMarker
    let status: TrailStatus
    let route: [CGPoint]
    let minutes: Int
    let canPlan: Bool
    let plan: () -> Void
    let close: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                TravelPainting(art: .place(marker.id)).frame(width: 60, height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                VStack(alignment: .leading, spacing: 4) {
                    Text(marker.id).font(.system(.title3, design: .serif).bold())
                    if marker.isExpansionLocked {
                        Text("Espansione dedicata ai Nativi")
                    } else if minutes == 0 {
                        Text("Sei qui")
                    } else if CountyRoads.usesFerry(route) {
                        Label("Traghetto · cavallo incluso", systemImage: "ferry.fill")
                    } else {
                        Label("A cavallo", systemImage: "signpost.right.fill")
                    }
                }
                .font(.caption)
                Spacer()
                Button(action: close) { Image(systemName: "xmark.circle.fill").frame(width: 44, height: 44) }
                    .accessibilityLabel("Deseleziona meta")
            }
            if minutes > 0 && !marker.isExpansionLocked {
                RouteMetrics(kilometers: CountyRoads.length(route), minutes: minutes, status: status)
                if canPlan {
                    Button("Imposta meta", action: plan).buttonStyle(TrailCommandStyle(fill: TrailPalette.gold))
                }
            }
        }
        .padding(14).foregroundStyle(TrailPalette.paper)
        .background(TrailPalette.pine, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(TrailPalette.gold.opacity(0.6)))
    }
}
