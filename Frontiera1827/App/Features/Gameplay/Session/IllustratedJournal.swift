import SwiftUI

private extension Journey {
    // The arrival illustration closes the diary on a separate page.
    var journalPageCount: Int {
        (pages?.count ?? 0) + (finished ? 1 : 0)
    }
}

private enum JournalPalette {
    static let ink = Color(red: 0.17, green: 0.095, blue: 0.055)
    static let leather = Color(red: 0.25, green: 0.145, blue: 0.08)
    static let brass = Color(red: 0.87, green: 0.66, blue: 0.36)
    static let paper = Color(red: 0.97, green: 0.89, blue: 0.73)
    static let shade = Color(red: 0.84, green: 0.71, blue: 0.50)
    static let backdrop = LinearGradient(
        colors: [leather, ink, Color(red: 0.06, green: 0.04, blue: 0.025)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}

private struct JournalHeading: View {
    let title: String
    let isReader: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                Button { dismiss() } label: {
                    Image(systemName: isReader ? "chevron.left" : "xmark")
                        .font(.headline)
                        .frame(width: 44, height: 44)
                        .background(JournalPalette.ink.opacity(0.65), in: Circle())
                        .overlay(Circle().strokeBorder(JournalPalette.brass.opacity(0.6)))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isReader ? "Torna indietro" : "Chiudi i diari")

                VStack(spacing: 3) {
                    Text("FRONTIERA 1827")
                        .font(.system(.caption2, design: .serif, weight: .bold))
                        .tracking(2.5)
                        .foregroundStyle(JournalPalette.brass)
                    Text(title)
                        .font(.system(.title2, design: .serif, weight: .black))
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                }
                .frame(maxWidth: .infinity)
                Image(systemName: isReader ? "book.fill" : "books.vertical.fill")
                    .font(.title2)
                    .foregroundStyle(JournalPalette.brass)
                    .frame(width: 44)
                    .accessibilityHidden(true)
            }
            HStack(spacing: 9) {
                Rectangle().frame(height: 1)
                Rectangle().frame(width: 6, height: 6).rotationEffect(.degrees(45))
                Rectangle().frame(height: 1)
            }
            .foregroundStyle(JournalPalette.brass.opacity(0.75))
        }
        .foregroundStyle(JournalPalette.paper)
        .padding(.top, 6)
    }
}

struct JournalShelf: View {
    let books: [Journey]
    @State private var selectedBook: Journey?

    var body: some View {
        VStack(spacing: 0) {
            JournalHeading(title: "Diari di viaggio", isReader: false)
            ScrollView {
                LazyVStack(spacing: GameLayout.margin) {
                    ForEach(books) { book in
                        Button {
                            selectedBook = book
                        } label: {
                            JournalCover(book: book)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, GameLayout.inset)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .padding(.horizontal, GameLayout.margin)
        .frame(maxWidth: 620)
        .frame(maxWidth: .infinity)
        .background(JournalPalette.backdrop.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .fullScreenCover(item: $selectedBook) { book in
            IllustratedJournal(book: book)
        }
    }
}

private struct JournalCover: View {
    let book: Journey

    var body: some View {
        let count = book.journalPageCount
        let cover = book.finished ? TravelArtwork.place(book.goal) : book.illustrations?[0] ?? .moment(15)
        HStack(spacing: 12) {
            TravelPainting(art: cover)
                .frame(width: 86, height: 86)
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(JournalPalette.brass))

            VStack(alignment: .leading, spacing: 5) {
                Text(book.finished ? "A DESTINAZIONE" : "IN CAMMINO")
                    .font(.system(.caption2, design: .serif, weight: .bold))
                    .tracking(1.2)
                    .foregroundStyle(JournalPalette.brass)
                Text(book.goal)
                    .font(.system(.title3, design: .serif, weight: .bold))
                if let first = book.pages?.first {
                    Text(first)
                        .font(.system(.footnote, design: .serif))
                        .lineLimit(2)
                }
                Text(count == 1 ? "1 pagina" : "\(count) pagine")
                    .font(.system(.caption, design: .serif, weight: .semibold))
                    .foregroundStyle(JournalPalette.shade)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right")
                .font(.footnote.bold())
                .foregroundStyle(JournalPalette.brass)
        }
        .foregroundStyle(JournalPalette.paper)
        .padding(12)
        .padding(.leading, 5)
        .background(JournalPalette.leather.gradient)
        .overlay(alignment: .leading) {
            Rectangle().fill(JournalPalette.brass.opacity(0.6)).frame(width: 2).padding(.leading, 6)
        }
        .clipShape(RoundedRectangle(cornerRadius: GameLayout.corner))
        .overlay(RoundedRectangle(cornerRadius: GameLayout.corner).strokeBorder(JournalPalette.brass.opacity(0.65)))
        .shadow(color: .black.opacity(0.3), radius: 4, y: 3)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

struct IllustratedJournal: View {
    let book: Journey
    @State private var page = 0

    var body: some View {
        let pages = book.pages ?? []
        let total = book.journalPageCount
        VStack(spacing: GameLayout.gap) {
            JournalHeading(title: book.goal, isReader: true)
            ScrollView {
                VStack(spacing: 16) {
                    if pages.indices.contains(page) {
                        let text = pages[page]
                        Text("Pagina \(page + 1)")
                            .font(.system(.headline, design: .serif).italic())
                        if let art = book.illustration(at: page, text: text) {
                            JournalPlate(art: art, caption: text)
                        }
                        Text(text)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if let id = book.eventID(at: page),
                           book.followed?.contains(id) == true || (book.followed == nil && book.lingered == true) {
                            JournalPlate(art: .finding(id), caption: TrailStory.story(id).discovery)
                        }
                    } else if book.finished {
                        let arrival = PlaceNote.all[book.goal]?.arrival
                        Text("Arrivo a \(book.goal)")
                            .font(.system(.title3, design: .serif, weight: .bold))
                            .multilineTextAlignment(.center)
                        JournalPlate(art: .place(book.goal), caption: arrival ?? book.goal)
                        if let arrival {
                            Text(arrival).frame(maxWidth: .infinity, alignment: .leading)
                        }
                    } else {
                        Text("Questo diario non contiene ancora pagine.")
                    }
                    Image(systemName: "leaf.fill")
                        .foregroundStyle(JournalPalette.leather.opacity(0.7))
                        .accessibilityHidden(true)
                }
                .font(.system(.body, design: .serif))
                .foregroundStyle(JournalPalette.ink)
                .lineSpacing(5)
                .textSelection(.enabled)
                .padding(18)
                .frame(maxWidth: .infinity)
            }
            .id(page)
            .scrollBounceBehavior(.basedOnSize)
            .background(LinearGradient(
                colors: [JournalPalette.shade, JournalPalette.paper, JournalPalette.paper, JournalPalette.shade],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ))
            .clipShape(RoundedRectangle(cornerRadius: GameLayout.corner))
            .overlay {
                RoundedRectangle(cornerRadius: 5)
                    .strokeBorder(JournalPalette.leather.opacity(0.4))
                    .padding(5)
                    .allowsHitTesting(false)
            }
            if total > 1 {
                HStack(spacing: 10) {
                    Button("Indietro", systemImage: "chevron.left") { page -= 1 }
                        .disabled(page == 0)
                        .opacity(page == 0 ? 0.45 : 1)
                    Text("\(page + 1) / \(total)")
                        .font(.system(.subheadline, design: .serif, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(JournalPalette.paper)
                        .fixedSize()
                        .accessibilityLabel("Pagina \(page + 1) di \(total)")
                    Button("Avanti", systemImage: "chevron.right") { page += 1 }
                        .disabled(page + 1 >= total)
                        .opacity(page + 1 >= total ? 0.45 : 1)
                }
                .buttonStyle(TrailCommandStyle())
            }
        }
        .padding(.horizontal, GameLayout.margin)
        .padding(.bottom, 6)
        .frame(maxWidth: 620)
        .frame(maxWidth: .infinity)
        .background(JournalPalette.backdrop.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}

#if DEBUG
private extension Journey {
    static var diaryExample: Journey {
        var journey = Journey(goal: "Fort Smith", path: [.zero, CGPoint(x: 0.1, y: 0.1)])
        journey.pages = ["La pista scende verso il fiume. Tra i salici, il cavallo rallenta il passo."]
        journey.illustrations = [0: .moment(14)]
        journey.chapter = journey.chapters
        return journey
    }
}

#Preview("Diari di viaggio") {
    JournalShelf(books: [.diaryExample])
}

#Preview("Lettura") {
    IllustratedJournal(book: .diaryExample)
}
#endif

private struct JournalPlate: View {
    let art: TravelArtwork
    let caption: String

    var body: some View {
        TravelPainting(art: art, ratio: 1.35)
            .frame(maxWidth: 420)
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(JournalPalette.leather))
            .inspectPainting(art, caption: caption)
    }
}
