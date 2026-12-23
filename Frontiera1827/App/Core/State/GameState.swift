import Foundation
import Observation

/// Espone alle viste la posizione e l’ora correnti del mondo di gioco.
@Observable
final class GameState {
    var isWorldInitialized = false
    var currentLocation = "Redstone County"
    var currentDay = 1
    var currentHour = 8
}
