#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/Tests"
cp Frontiera1827/App/World/Objects/{WorldObject,WorldObjectRegistry}.swift \
    Frontiera1827/App/Features/Characters/Inventory/InventoryStorageSlot.swift \
    Frontiera1827/App/Features/Gameplay/Hunting/{HuntingExpedition,HuntingTrail}.swift \
    Frontiera1827/App/Features/Gameplay/Camp/Minigames/WoodcuttingGame.swift \
    Frontiera1827/App/Features/Gameplay/WidowsLake/WidowLakeState.swift \
    Verifiche/Regressioni.swift "$work/Tests/"
cp Frontiera1827/App/World/{Inspection,Interactions}/*.swift \
    Frontiera1827/App/Features/Characters/Controllers/CharacterInteractionController.swift \
    Frontiera1827/App/Features/Characters/Physiology/CharacterPhysicalStateStore.swift \
    Frontiera1827/App/Features/Gameplay/Camp/CampWorldInteractionService.swift "$work/Tests/"
cp Frontiera1827/App/World/Time/{WorldCalendar,WorldTimeSimulation,WorldClock}.swift \
    Frontiera1827/App/World/Weather/{WorldWeatherSimulation,WorldWeatherState}.swift \
    Frontiera1827/App/Features/Characters/Physiology/CharacterPhysiologyState.swift "$work/Tests/"
session=Frontiera1827/App/Features/Gameplay/Session
cp Frontiera1827/App/Features/Characters/Models/CharacterPhysicalState.swift "$session"/{CountyRoads,TravelState,TrailLandscape,TrailStory}.swift Frontiera1827/App/World/Simulation/CampFireSimulation.swift "$work/Tests/"
# Compila solo le dichiarazioni dei modelli contenuti nei file delle viste.
{
    echo 'import Foundation'
    sed -n '/^struct PlaceNote {/,/^}/p' "$session/PlaceView.swift"
    sed -n '/^struct TravelArtwork:/,/^}/p' "$session/TravelArtwork.swift"
    sed -n '/^enum TutorialStep:/,/^}/p; /^enum TutorialChapter:/,/^}/p' "$session/CampTutorialView.swift"
} > "$work/Tests/Models.swift"
cat > "$work/Package.swift" <<'SWIFT'
// swift-tools-version: 6.0
import PackageDescription
let package = Package(name: "FrontieraChecks", platforms: [.macOS(.v14)],
    targets: [.testTarget(name: "FrontieraTests", path: "Tests")])
SWIFT
export FRONTIERA_ASSETS="$PWD/Frontiera1827"
swift test "$@" --package-path "$work"
