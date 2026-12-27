import Foundation

enum WidowLakeAction: Equatable {
    case checkLine, secure, scout, searchReeds, fish(UUID), bath, rest, drink
    case readRegister, lookOut
    case arrive, enter, outside, ring, toggleLantern, leave
}

struct WidowLakeState: Codable, Equatable {
    static let location = "Widow's Lake"
    enum Room: String, Codable { case shore, house }
    var room: Room?
    var lit = false
    var secured: Bool?
    var scouted: Bool?
    var keepsakeRecorded: Bool?
    var registerRead: Bool?
    var lookoutRecorded: Bool?

    var artwork: String {
        (room == .house ? "WidowHouse" : "WidowShore") + (lit ? "Lit" : "")
    }

    func permits(_ action: WidowLakeAction) -> Bool {
        switch action {
        case .secure, .ring: room == .shore
        case .scout: room == .shore && scouted != true
        case .searchReeds: room == .shore && scouted == true && keepsakeRecorded != true
        case .checkLine, .fish, .bath: room == .shore
        case .rest, .drink, .toggleLantern, .lookOut: room == .house
        case .readRegister: room == .house && registerRead != true
        case .arrive: room == nil
        case .enter: room == .shore
        case .outside: room == .house
        case .leave: room != nil
        }
    }

    mutating func apply(_ action: WidowLakeAction) throws {
        guard permits(action) else { throw LakeError.unavailable }
        switch action {
        case .secure: secured = true
        case .scout: scouted = true
        case .searchReeds: keepsakeRecorded = true
        case .readRegister: registerRead = true
        case .lookOut: lookoutRecorded = true
        case .checkLine, .fish, .bath, .rest, .drink: break
        case .arrive, .outside: room = .shore
        case .enter: room = .house
        case .leave: room = nil
        case .ring: break
        case .toggleLantern: lit.toggle()
        }
    }

    enum LakeError: LocalizedError {
        case unavailable, missingBag
        var errorDescription: String? {
            switch self {
            case .unavailable: "Questa azione non è disponibile qui."
            case .missingBag: "Indossa la bisaccia personale al campo prima di pescare."
            }
        }
    }
}
