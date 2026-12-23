import SwiftUI

struct IllustratedJournal: View {
    let book: Journey

    var body: some View {
        if let pages = book.pages {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, text in
                    VStack(alignment: .leading, spacing: 10) {
                        if let art = book.illustration(at: index, text: text) {
                            TravelPainting(art: art)
                                .frame(maxWidth: 320)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .inspectPainting(art, caption: text)
                        }
                        Text(text).lineSpacing(5).textSelection(.enabled)
                        if let id = book.eventID(at: index),
                           book.followed?.contains(id) == true || (book.followed == nil && book.lingered == true) {
                            TravelPainting(art: .finding(id))
                                .frame(maxWidth: 320)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .inspectPainting(.finding(id), caption: TrailStory.story(id).discovery)
                        }
                        Divider()
                    }
                }
                if book.finished {
                    Text("Arrivo a \(book.goal)").font(.headline)
                    TravelPainting(art: .place(book.goal))
                        .frame(maxWidth: 320).clipShape(RoundedRectangle(cornerRadius: 8))
                        .inspectPainting(.place(book.goal), caption: PlaceNote.all[book.goal]?.arrival ?? book.goal)
                }
            }.padding(.vertical, 12)
        }
    }
}

struct JournalShelf: View {
    let books: [Journey]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(books) { book in
                NavigationLink {
                    ScrollView { IllustratedJournal(book: book).padding() }
                        .navigationTitle(book.goal)
                } label: {
                    HStack {
                        TravelPainting(art: book.finished ? .place(book.goal) : .moment(15))
                            .frame(width: 60, height: 60).clipShape(RoundedRectangle(cornerRadius: 6))
                        VStack(alignment: .leading) {
                            Text(book.goal).font(.headline)
                            Text("\(book.chapter) pagine · \(book.finished ? "Arrivo" : "In cammino")").font(.caption)
                            if let first = book.pages?.first {
                                Text(first).lineLimit(1).font(.caption2)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Diari di viaggio")
            .toolbar { Button("Chiudi") { dismiss() } }
        }
        .font(.system(.body, design: .serif))
        .tint(Color(red: 0.94, green: 0.73, blue: 0.41))
        .preferredColorScheme(.dark)
    }
}
