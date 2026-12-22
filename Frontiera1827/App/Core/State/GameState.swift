import Foundation
import Observation

@Observable
final class GameState {
    var isWorldInitialized = false
    var currentLocation = "Redstone County"
    var currentDay = 1
    var currentHour = 8
}


