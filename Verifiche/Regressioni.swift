import Foundation
import Testing

private func withRegistry(_ test: (WorldObjectRegistry, URL) throws -> Void) throws {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: url) }
    try test(WorldObjectRegistry(fileURL: url), url)
}

@Test func separateUnits() throws {
    try withRegistry { registry, url in
        let box = UUID()
        let supply = WorldObject(name: "Colpo", category: .ammunition, quantity: 100, location: .inside(box))
        try registry.register(supply)
        let rounds = registry.objects(in: box)
        #expect(rounds.count == 100)
        #expect(rounds.allSatisfy { $0.quantity == 1 })
        try registry.updateLocation(of: supply.id, to: .held(in: .left))
        try registry.markAsDestroyed(supply.id)
        let restored = try WorldObjectRegistry(fileURL: url)
        #expect(restored.objects(in: box).count == 99)
        #expect(restored.allObjects().count == 99)
        #expect(restored.object(withID: supply.id)?.isDestroyed == true)
    }
}

@Test func invalidBatchLeavesNoReward() throws {
    try withRegistry { registry, url in
        let item = WorldObject(name: "Carne", category: .food, location: .onBody("hand"))
        try registry.register(item)
        let before = try Data(contentsOf: url)
        #expect(throws: WorldObjectRegistryError.self) {
            try registry.commit(adding: [item], updating: [item])
        }
        let after = try Data(contentsOf: url)
        #expect(before == after)
        #expect(registry.allObjects() == [item])
    }
}

@Test func duplicateSaveIDs() throws {
    try withRegistry { _, url in
        let item = WorldObject(name: "Legna", category: .material, location: .held(in: .left))
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode([item, item])
        try data.write(to: url)
        #expect(throws: WorldObjectRegistryError.self) { try WorldObjectRegistry(fileURL: url) }
        let original = try Data(contentsOf: url)
        #expect(original == data)
    }
}

@Test func ammunitionCompatibility() {
    func item(_ id: WorldObjectCatalogID, _ category: WorldObjectCategory) -> WorldObject {
        WorldObject(name: id.rawValue, category: category, location: .held(in: .left),
                    customProperties: ["objectID": id.rawValue])
    }
    let pistol = item(.pistol, .weapon)
    let rifle = item(.rifle, .weapon)
    let round = item(.rifleCartridge, .ammunition)
    #expect(InventoryStorageSlots.slots(for: pistol).count == 6)
    #expect(InventoryStorageSlots.canStore(round, in: rifle, compartment: "round_5"))
    #expect(!InventoryStorageSlots.canStore(round, in: rifle, compartment: "round_6"))
    #expect(!InventoryStorageSlots.canStore(round, in: pistol))
}

@Test func splitOnlyOnce() {
    var game = WoodcuttingGame(mode: .camp)
    game.start()
    game.strike(power: game.powerTarget)
    #expect(game.hits == 0)
    for _ in 0..<4 {
        game.align(at: game.target)
        game.strike(power: game.powerTarget)
    }
    #expect(game.hits == 3)
    #expect(game.phase == .reward)
    game.confirmReward()
    #expect(game.phase == .summary)
}

@Test func hareTimeout() {
    var hunt = HuntingExpedition(phase: .lodge)
    hunt.prepare()
    hunt.kit.studying = false
    for item in hunt.kit.order { hunt.pack(item) }
    hunt.depart(for: .hare)
    for _ in 0..<4 {
        hunt.advance(30, walking: false)
        hunt.nextHare()
    }
    #expect(hunt.finished)
    #expect(hunt.completed == 3)
    #expect(hunt.meat == 0)
}

@Test func lakeRoomsAndRecovery() throws {
    var lake = WidowLakeState()
    #expect(!lake.permits(.fish(UUID())))
    try lake.apply(.arrive)
    try lake.apply(.scout)
    #expect(!lake.permits(.scout))
    try lake.apply(.enter)
    #expect(!lake.permits(.bath))
    try lake.apply(.toggleLantern)
    let data = try JSONEncoder().encode(lake)
    var restored = try JSONDecoder().decode(WidowLakeState.self, from: data)
    #expect(restored == lake)
    try restored.apply(.outside)
    #expect(restored.permits(.fish(UUID())))
    try restored.apply(.leave)
    #expect(!restored.permits(.enter))
}

@Test func legacyStackMigration() throws {
    try withRegistry { _, url in
        let log = WorldObject(name: "Legna", category: .material, quantity: 2, location: .held(in: .left))
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        try encoder.encode([log]).write(to: url)
        let registry = try WorldObjectRegistry(fileURL: url)
        let ids = Set(registry.allObjects().map(\.id))
        #expect(ids.count == 2)
        #expect(ids.contains(log.id))
        let restored = try WorldObjectRegistry(fileURL: url)
        #expect(Set(restored.allObjects().map(\.id)) == ids)
    }
}

import ImageIO

@Test func artworkCatalog() throws {
    let path = try #require(ProcessInfo.processInfo.environment["FRONTIERA_ASSETS"])
    let files = try #require(FileManager.default.enumerator(atPath: path))
    var names = Set<String>()
    for case let file as String in files where file.hasSuffix(".imageset") {
        let directory = URL(fileURLWithPath: path).appendingPathComponent(file)
        names.insert(directory.deletingPathExtension().lastPathComponent)
        struct Catalog: Decodable {
            struct Entry: Decodable { let filename: String? }
            let images: [Entry]
        }
        let contents = try Data(contentsOf: directory.appendingPathComponent("Contents.json"))
        let images = try JSONDecoder().decode(Catalog.self, from: contents).images.compactMap(\.filename)
        #expect(!images.isEmpty, "\(file)")
        for image in images {
            try autoreleasepool {
                let url = directory.appendingPathComponent(image)
                let source = try #require(CGImageSourceCreateWithURL(url as CFURL, nil), "\(file)")
                let options = [kCGImageSourceCreateThumbnailFromImageAlways: true,
                               kCGImageSourceThumbnailMaxPixelSize: 64] as CFDictionary
                #expect(CGImageSourceCreateThumbnailAtIndex(source, 0, options) != nil, "\(file)")
            }
        }
    }
    #expect(names.contains("MainMenuBackground"))
    for name in names where name.hasPrefix("MaleCharacterSkin") || name.hasPrefix("FemaleCharacterSkin") {
        for prefix in ["WoodJourney", "Hunt", "HuntDeparture"] {
            #expect(names.contains(prefix + name), "\(prefix + name)")
        }
    }
    print("Cataloghi verificati: \(names.count)")
}

@Test func tutorialRestoration() {
    #expect(TutorialStep.count == 30)
    for (index, step) in TutorialStep.allCases.enumerated() {
        #expect(step.number == index + 1)
        #expect(TutorialStep.restore(step.rawValue) == step)
    }
    for id in 0...35 { #expect(TutorialStep.restore(id) != nil) }
    #expect(TutorialStep.restore(36) == nil)
}

@Test func countyJourney() throws {
    var travel = TravelState()
    travel.restoreRoute()
    travel.plan("Terre Occidentali")
    #expect(travel.destination == nil)
    var visited = Set<String>()
    let available = TravelMapMarker.all.filter { !$0.isExpansionLocked }
    for _ in available {
        let marker = try #require(travel.visibleMarkers.first { !$0.isExpansionLocked && !visited.contains($0.id) })
        travel.plan(marker.id)
        let journey = try #require(travel.journal)
        #expect(journey.goal == marker.id)
        var elapsed = 0
        for _ in 0..<(journey.chapters * 2 + 1) {
            let current = try #require(travel.journal)
            if current.finished { break }
            let action: JourneyStep = current.waitingForChoice ? .choice(true) : .advance(1000)
            let result = try #require(travel.advancing(chapter: current.chapter, step: action))
            elapsed += result.minutes
            travel = result.state
        }
        let book = try #require(travel.journal)
        #expect(elapsed == journey.minutes + book.extraMinutes)
        #expect(travel.arrival == marker.id)
        #expect(travel.position == marker.coordinate)
        visited.insert(marker.id)
        let data = try JSONEncoder().encode(travel)
        travel = try JSONDecoder().decode(TravelState.self, from: data)
        travel.restoreRoute()
    }
    #expect(visited.count == available.count)
}

@Test func campfireConsumption() throws {
    try withRegistry { registry, url in
        let fireURL = url.appendingPathExtension("fire")
        defer { try? FileManager.default.removeItem(at: fireURL) }
        let fire = try CampfireSimulation(fileURL: fireURL)
        func material(_ key: String) -> WorldObject {
            WorldObject(name: key, category: .material, location: .onGround(at: .init(x: 0, y: 0, z: 0)),
                        customProperties: ["campObjectKey": key, "depositedAtFireHotspot": "true"])
        }
        let leaves = material("dry_leaves")
        let log = material("chopped_firewood")
        try registry.commit(adding: [leaves, log])
        #expect(throws: CampfireSimulationError.self) {
            try fire.ignite(using: leaves.id, fuelIDs: [log.id, log.id], registry: registry)
        }
        #expect(registry.allObjects().count == 2)
        try fire.ignite(using: leaves.id, fuelIDs: [log.id], registry: registry)
        #expect(fire.state.remainingFuelMinutes == 90)
        #expect(registry.allObjects().isEmpty)
        try fire.advance(seconds: 5400)
        let restored = try CampfireSimulation(fileURL: fireURL)
        #expect(!restored.state.isBurning)
        #expect(restored.state.remainingFuelSeconds == 0)
    }
}

@Test func distinctHands() {
    var state = CharacterPhysicalState(characterID: UUID(), position: .init(x: 0, y: 0, z: 0))
    let first = UUID()
    let second = UUID()
    let result0 = state.hold(objectID: first, in: .left)
    #expect(result0)
    let result1 = !state.hold(objectID: first, in: .right)
    #expect(result1)
    let result2 = state.hold(objectID: second, in: .right)
    #expect(result2)
    let result3 = state.release(objectID: first)
    #expect(result3)
    #expect(state.heldObjectIDs == [second])
    let result4 = state.release(objectID: second)
    #expect(result4)
    let result5 = state.holdWithBothHands(objectID: first)
    #expect(result5)
    let result6 = state.release(objectID: first)
    #expect(result6)
    #expect(state.areBothHandsFree)
}

@Test func interruptedJourney() throws {
    var travel = TravelState()
    travel.plan(WidowLakeState.location)
    let initial = try #require(travel.journal)
    #expect(travel.advancing(chapter: 1, step: .advance(5)) == nil)
    #expect(travel.advancing(chapter: 0, step: .choice(true)) == nil)
    let advanced = try #require(travel.advancing(chapter: 0, step: .advance(1)))
    travel = advanced.state
    let resume = JourneyResumePoint(journeyID: initial.id, partialMinute: 0.3, discovery: false)
    try travel.pause(at: resume)
    var restored = try JSONDecoder().decode(TravelState.self, from: JSONEncoder().encode(travel))
    restored.restoreRoute()
    #expect(restored.journal?.resumePoint == resume)
    #expect(restored.journal?.elapsed == 1)
    #expect(restored.position == travel.position)
    #expect(restored.destinationID == WidowLakeState.location)
}

@Test func guidedShot() {
    let size = CGSize(width: 375, height: 330)
    var hunt = HuntingExpedition(phase: .aim)
    hunt.quarry = .hare
    hunt.steady()
    let prey = hunt.target(in: size)
    let sight = hunt.sight(in: size)
    hunt.cursor.x += (prey.x - sight.x) / size.width
    hunt.cursor.y += (prey.y - sight.y) / size.height
    #expect(hunt.shotDistance(in: size) < 0.001)
    hunt.fire(in: size)
    hunt.fire(in: size)
    #expect(hunt.meat == 1)
    #expect(hunt.completed == 1)
    #expect(hunt.hits == 1)
    hunt.nextHare()
    #expect(hunt.phase == .approach)
    #expect(!hunt.usedBreath)
}

@Test func storyIllustrations() throws {
    let root = try #require(ProcessInfo.processInfo.environment["FRONTIERA_ASSETS"])
    let files = try #require(FileManager.default.enumerator(atPath: root))
    let sheets = Set(files.compactMap { ($0 as? String).map { URL(fileURLWithPath: $0).lastPathComponent } })
    func check(_ artwork: TravelArtwork) {
        #expect(sheets.contains(artwork.sheet + ".imageset"), "\(artwork.sheet)")
        #expect((0..<(artwork.columns * artwork.rows)).contains(artwork.index))
    }
    for id in 0..<60 {
        check(.event(id))
        check(.finding(id))
        #expect(!TrailStory.story(id).opening.isEmpty)
    }
    for marker in TravelMapMarker.all where !marker.isExpansionLocked {
        #expect(PlaceNote.all[marker.id] != nil || marker.id == WidowLakeState.location, "\(marker.id)")
        check(.place(marker.id))
        check(.place(marker.id, closeUp: true))
    }
    for landscape in [TrailLandscape.pass, .forest, .bridge, .prairie, .canyon, .marsh] {
        for index in landscape.passages.indices { check(.passage(landscape, index)) }
    }
}

// Il campo usa solo questi due servizi del mondo. Nessun dato della partita reale è accessibile.
struct WorldSimulationCoordinator {
    let objectRegistry: WorldObjectRegistry
    let inspectionPointService = WorldInspectionPointService(registry: WorldInspectionPointRegistry())
}

@Test func campInventoryAndCooking() throws {
    try withRegistry { registry, url in
        let character = UUID()
        let service = try CampWorldInteractionService(world: .init(objectRegistry: registry),
            characterID: character, physicalStateStore: nil)
        let fireURL = url.appendingPathExtension("fire")
        defer { try? FileManager.default.removeItem(at: fireURL) }
        let fire = try CampfireSimulation(fileURL: fireURL)
        let axe = try #require(service.object(withCampObjectKey: "camp_axe"))
        _ = try service.storeGroundObjectInFirstEquippedContainer(objectID: axe.id)
        let materials = try service.grantWoodcuttingReward()
        let log = try #require(materials.first { $0.customProperties["campObjectKey"] == "wood_log" })
        let leaves = try #require(materials.first { $0.customProperties["campObjectKey"] == "dry_leaves" })
        _ = try service.completeWoodcuttingMinigame(logID: log.id, using: axe.id)
        let pieces = service.choppedFirewoodInWoodHotspot()
        try #require(pieces.count == 2)
        for id in [leaves.id, pieces[1].id] {
            _ = try service.storeGroundObjectInFirstEquippedContainer(objectID: id)
            try service.depositAtFireHotspot(objectID: id)
        }
        try service.igniteCampfire(using: leaves.id, fuelIDs: [pieces[1].id], campfire: fire)
        #expect(service.choppedFirewoodInWoodHotspot().map(\.id) == [pieces[0].id])
        let meat = try service.grantHuntingReward(quantity: 3)
        try service.fillWaterskinFromCreek()
        let water = try #require(service.waterskinWaterObject)
        try service.depositInPot(objectID: water.id)
        try service.depositInPot(objectID: meat.id)
        let backpack = try #require(service.object(withCampObjectKey: "starter_backpack"))
        let satchel = try #require(service.object(withCampObjectKey: "starter_satchel"))
        var fullBags = [backpack, satchel]
        for index in fullBags.indices { fullBags[index].customProperties["capacityMassGrams"] = "0" }
        try registry.commit(adding: [], updating: fullBags)
        #expect(throws: CampWorldInteractionError.self) {
            try service.cookInPot(recipeID: "venison_broth", campfire: fire, cookingLevel: 0)
        }
        #expect(service.potHotspotObjects().count == 2)
        try registry.commit(adding: [], updating: [backpack, satchel])
        try service.cookInPot(recipeID: "venison_broth", campfire: fire, cookingLevel: 0)
        let amount = try service.retrieveFromPot(objectID: water.id)
        #expect(amount == 600)
        _ = try service.consumeProvision(objectID: water.id, for: .water)
        #expect(service.waterskinWaterMilliliters == 350)
        #expect(service.waterskinWaterObject?.physicalProperties.massInGrams == 350)
        let restored = try CampWorldInteractionService(world: .init(objectRegistry: WorldObjectRegistry(fileURL: url)),
            characterID: character, physicalStateStore: nil)
        #expect(restored.inventoryObjects().filter { $0.customProperties["campObjectKey"] == "hunted_meat" }.count == 2)
        #expect(restored.inventoryObjects().filter { $0.customProperties["campObjectKey"] == "meal_venison_broth" }.count == 1)
        #expect(restored.rifleRoundCount == 100)
        #expect(restored.waterskinWaterMilliliters == 350)
    }
}

@Test func tentAndEquipment() throws {
    try withRegistry { registry, url in
        let character = UUID()
        let service = try CampWorldInteractionService(world: .init(objectRegistry: registry),
            characterID: character, physicalStateStore: nil)
        let chest = try #require(service.object(withCampObjectKey: "tent_chest"))
        let hat = try #require(service.object(withCampObjectKey: "starter_hat"))
        try service.removeClothingFromBody(objectID: hat.id, into: chest.id)
        #expect(!service.inventoryObjects().contains { $0.id == hat.id })
        try service.moveToBodySlot(objectID: hat.id, slot: "head")
        #expect(service.inventoryObjects().contains { $0.id == hat.id })
        try service.fillWaterskinFromCreek()
        let water = try #require(service.waterskinWaterObject)
        #expect(!InventoryStorageSlots.canStore(water, in: chest))
        let rifle = try #require(service.object(withCampObjectKey: "camp_rifle"))
        _ = try service.storeGroundObjectInFirstEquippedContainer(objectID: rifle.id)
        let loaded = try service.loadRifle()
        #expect(loaded == 5)
        let remaining = try service.fireRifle()
        #expect(remaining == 4)
        #expect(service.rifleRoundCount == 99)
        let pistol = try #require(service.object(withCampObjectKey: "starter_pistol"))
        let ammo = service.inventoryObjects().filter { WorldObjectCatalog.entry(for: $0)?.id == .pistolCartridge }
        try #require(ammo.count == 100)
        try service.storeInContainer(objectID: ammo[1].id, containerID: pistol.id, compartment: "round_1")
        #expect(throws: CampWorldInteractionError.self) {
            try service.storeInContainer(objectID: ammo[0].id, containerID: pistol.id, compartment: "round_1")
        }
        #expect(service.hasTentInHorseSaddle)
        try service.unpackCampTentFromHorseSaddle()
        try service.packCampTentForTravel()
        let restored = try CampWorldInteractionService(world: .init(objectRegistry: WorldObjectRegistry(fileURL: url)),
            characterID: character, physicalStateStore: nil)
        #expect(restored.hasTentInHorseSaddle)
        #expect(restored.rifleRoundCount == 99)
        #expect(restored.containerContents(of: pistol.id).map(\.id) == [ammo[1].id])
        try restored.unpackCampTentFromHorseSaddle()
        #expect(!restored.hasTentInHorseSaddle)
    }
}

@Test func troutAndSupplies() throws {
    try withRegistry { registry, _ in
        let service = try CampWorldInteractionService(world: .init(objectRegistry: registry),
            characterID: UUID(), physicalStateStore: nil)
        let id = UUID()
        try service.landTrout(id: id)
        try service.landTrout(id: id)
        let trout = try #require(service.object(withID: id))
        #expect(service.inventoryObjects().filter { $0.customProperties["campObjectKey"] == "lake_trout" }.count == 1)
        try service.cookProvision(objectID: id)
        #expect(service.object(withID: id)?.location == trout.location)
        try service.depositInSupplies(objectID: id)
        #expect(!service.inventoryObjects().contains { $0.id == id })
        _ = try service.storeGroundObjectInFirstEquippedContainer(objectID: id)
        let meal = try service.consumeProvision(objectID: id, for: .food)
        #expect(meal.calories == 400)
        #expect(throws: CampWorldInteractionError.self) {
            try service.consumeProvision(objectID: id, for: .food)
        }
    }
}

@Test func deerTrackingAndReward() throws {
    for roll in [74, 75] {
        var hunt = HuntingExpedition(phase: .lodge)
        hunt.prepare()
        hunt.kit.studying = false
        for item in hunt.kit.order { hunt.pack(item) }
        hunt.depart(for: .deer)
        for _ in 0..<3 {
            let clue = try #require(hunt.trail.current)
            hunt.follow(clue.correct, roll: roll)
        }
        #expect(hunt.trail.score == 3)
        if roll == 75 {
            #expect(hunt.finished)
            #expect(!hunt.trailFound)
            #expect(hunt.meat == 0)
            continue
        }
        #expect(hunt.trailFound)
        hunt.takeAim()
        let size = CGSize(width: 320, height: 260)
        let prey = hunt.target(in: size)
        let sight = hunt.sight(in: size)
        hunt.cursor.x += (prey.x - sight.x) / size.width
        hunt.cursor.y += (prey.y - sight.y) / size.height
        hunt.fire(in: size)
        #expect(hunt.finished)
        #expect(hunt.meat == 3)
        #expect(hunt.hits == 1)
    }
}

@Test func annualCalendar() throws {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = .gmt
    func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int) throws -> Date {
        try #require(calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour)))
    }
    let origin = try date(1826, 1, 1, 8)
    let target = try date(1827, 1, 1, 8)
    let event = WorldCalendarEvent(title: "Fiera", date: origin, category: "Mercato", repeatsAnnually: true)
    let world = WorldCalendar(events: [event])
    #expect(world.upcomingEvents(from: target).first?.date == target)
    #expect(world.events(on: target).first?.date == target)
    #expect(world.events(on: try date(1825, 1, 1, 8)).isEmpty)
    let simulation = WorldTimeSimulation(clock: WorldClock(startingDate: origin), calendar: world)
    simulation.pause()
    #expect(simulation.advanceHours(3) == nil)
    simulation.resume()
    let update = try #require(simulation.advanceDays(365))
    #expect(update.yearChanged && update.monthChanged)
    #expect(update.triggeredEvents.map(\.date) == [target])
    #expect(simulation.advanceMinutes(1)?.triggeredEvents.isEmpty == true)
}

@Test func ridingAndSleep() {
    let date = Date(timeIntervalSince1970: 0)
    var weather = WorldWeatherSimulation(initialState: WorldWeatherState(updatedAt: date))
    weather.update(to: date.addingTimeInterval(3600), season: .winter)
    #expect(weather.state.temperatureCelsius.isFinite)
    #expect((0...100).contains(weather.state.humidityPercentage))
    var state = CharacterPhysiologyState(lastUpdate: date)
    state.advance(seconds: 14400, activity: .riding, weather: weather.state)
    let fatigue = state.fatigue
    #expect(fatigue > 0 && state.hydration < 100)
    state.advance(seconds: 3600, activity: .resting, weather: weather.state, recovery: .sleeping)
    #expect(state.fatigue < fatigue)
    #expect(state.lastUpdate == date.addingTimeInterval(18000))
    state.drinkWater(milliliters: 10000)
    #expect(state.hydration == 100)
}

@Test func horseCareAndTime() throws {
    try withRegistry { registry, _ in
        let service = try CampWorldInteractionService(world: .init(objectRegistry: registry),
            characterID: UUID(), physicalStateStore: nil)
        let horseID = try #require(service.horseObjectID)
        let original = try #require(service.object(withID: horseID))
        try service.advanceHorse(hours: 24)
        let day = service.horseCareStatus
        #expect(day.condition == 77)
        try registry.update(original)
        for _ in 0..<24 { try service.advanceHorse(hours: 1) }
        let hourly = service.horseCareStatus
        #expect(abs(hourly.condition - day.condition) < 0.001)
        #expect(hourly.feed == day.feed)
        #expect(hourly.water == day.water)
        try registry.update(original)
        try service.fillWaterskinFromCreek()
        let water = try #require(service.waterskinWaterObject)
        try service.waterHorse(using: water.id, targeting: horseID)
        #expect(service.horseCareStatus.water == 100)
        #expect(service.waterskinWaterMilliliters == 700)
        #expect(throws: CampWorldInteractionError.self) {
            try service.waterHorse(using: water.id, targeting: horseID)
        }
        #expect(service.waterskinWaterMilliliters == 700)
        for _ in 0..<5 { try service.improveHorseCare(.coat) }
        #expect(service.horseCareStatus.coat == 100)
    }
}

@Test func deedAndWater() throws {
    let ids = WorldObjectCatalogID.allCases
    #expect(Set(WorldObjectCatalog.all.map(\.id)) == Set(ids))
    #expect(Set(ids.map { $0.profile.tile }).count == ids.count)
    #expect(ids.allSatisfy { $0.profile.grams > 0 && $0.profile.volume > 0 })
    try withRegistry { registry, url in
        let character = UUID()
        let service = try CampWorldInteractionService(world: .init(objectRegistry: registry),
            characterID: character, physicalStateStore: nil)
        let bag = try #require(service.object(withCampObjectKey: "starter_satchel"))
        let deed = try #require(service.object(withCampObjectKey: "landDeed"))
        #expect(deed.location.parentObjectID == bag.id)
        try service.fillWaterskinFromCreek()
        let water = try #require(service.waterskinWaterObject)
        for item in registry.allObjects() where !item.isWaterVessel {
            #expect(!InventoryStorageSlots.canStore(water, in: item))
        }
        #expect(throws: WorldObjectRegistryError.self) {
            try registry.updateLocation(of: water.id, to: .held(in: .left))
        }
        #expect(throws: WorldObjectRegistryError.self) {
            try registry.transfer(objectID: water.id, toContainer: bag.id)
        }
        try service.storeInContainer(objectID: deed.id, containerID: try #require(service.object(withCampObjectKey: "starter_backpack")).id, compartment: "unico")
        let restored = try CampWorldInteractionService(world: .init(objectRegistry: WorldObjectRegistry(fileURL: url)),
            characterID: character, physicalStateStore: nil)
        #expect(restored.inventoryObjects().filter { $0.customProperties["campObjectKey"] == "landDeed" }.map(\.id) == [deed.id])
        #expect(restored.waterskinWaterMilliliters == 1000)
    }
}
