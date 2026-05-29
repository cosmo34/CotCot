import Foundation

/// Mondes, circuits et layouts de piste.
struct CircuitCatalog {
    let worlds: [World]
    let circuits: [Circuit]

    init() {
        worlds = Self.buildWorlds()
        circuits = Self.buildCircuits()
    }

    func world(id: String) -> World? { worlds.first { $0.id == id } }
    func circuit(id: String) -> Circuit? { circuits.first { $0.id == id } }

    func circuits(for worldID: String) -> [Circuit] {
        circuits.filter { $0.worldID == worldID }
    }

    private static func buildWorlds() -> [World] {
        [
            World(
                id: "farm",
                name: "Ferme Pixel",
                subtitle: "Blocs, paille et poulaillers",
                emoji: "🌾",
                themeDescription: "Style cartoon blocky façon ferme Minecraft.",
                backgroundHex: "#7CB342",
                accentHex: "#FDD835",
                circuitIDs: ["farm-coop", "farm-barn"],
                unlockRequirement: nil
            ),
            World(
                id: "forest",
                name: "Forêt Blocky",
                subtitle: "Champignons et rivières",
                emoji: "🌲",
                themeDescription: "Sentiers moussus et ponts en bois cubique.",
                backgroundHex: "#2E7D32",
                accentHex: "#81C784",
                circuitIDs: ["forest-mushroom", "forest-river"],
                unlockRequirement: "Gagner la Coupe Poulailler"
            ),
            World(
                id: "mountain",
                name: "Montagne Cube",
                subtitle: "Neige et pics escarpés",
                emoji: "🏔️",
                themeDescription: "Glaciers voxel et virages en lacets.",
                backgroundHex: "#90CAF9",
                accentHex: "#ECEFF1",
                circuitIDs: ["mountain-ice", "mountain-peak"],
                unlockRequirement: "3 trophées de compétition"
            ),
            World(
                id: "desert",
                name: "Désert Voxel",
                subtitle: "Oasis et dunes",
                emoji: "🏜️",
                themeDescription: "Sable pixelisé et pyramides de maïs.",
                backgroundHex: "#FFB74D",
                accentHex: "#FF7043",
                circuitIDs: ["desert-oasis", "desert-dunes"],
                unlockRequirement: "6 trophées de compétition"
            )
        ]
    }

    private static func ovalPath(offsetX: Int = 0, offsetY: Int = 0) -> [TrackPoint] {
        let points: [(Int, Int)] = [
            (0, 4), (2, 6), (5, 7), (8, 6), (10, 4),
            (10, 1), (8, -1), (5, -2), (2, -1), (0, 1)
        ]
        return points.map { TrackPoint(x: $0.0 + offsetX, y: $0.1 + offsetY) }
    }

    private static func buildCircuits() -> [Circuit] {
        let itemBoxes = [TrackPoint(x: 5, y: 7), TrackPoint(x: 2, y: -1), TrackPoint(x: 8, y: 4)]
        func layout(_ path: [TrackPoint]) -> TrackLayout {
            TrackLayout(tileSize: 48, path: path, itemBoxPositions: itemBoxes, hazardPositions: [])
        }

        return [
            Circuit(
                id: "farm-coop",
                worldID: "farm",
                name: "Poulailler Express",
                emoji: "🏠",
                difficulty: .easy,
                lengthMeters: 420,
                unlockRequirement: nil,
                competitionTrophyID: "trophy-farm-coop",
                trackLayout: layout(ovalPath())
            ),
            Circuit(
                id: "farm-barn",
                worldID: "farm",
                name: "Grange en folie",
                emoji: "🌽",
                difficulty: .medium,
                lengthMeters: 580,
                unlockRequirement: "Terminer Poulailler Express",
                competitionTrophyID: "trophy-farm-barn",
                trackLayout: layout(ovalPath(offsetX: 2))
            ),
            Circuit(
                id: "forest-mushroom",
                worldID: "forest",
                name: "Ring des champignons",
                emoji: "🍄",
                difficulty: .medium,
                lengthMeters: 640,
                unlockRequirement: "Débloquer Forêt Blocky",
                competitionTrophyID: "trophy-forest-mushroom",
                trackLayout: layout(ovalPath(offsetY: 2))
            ),
            Circuit(
                id: "forest-river",
                worldID: "forest",
                name: "Rivière tortueuse",
                emoji: "💧",
                difficulty: .hard,
                lengthMeters: 720,
                unlockRequirement: "Trophée Ring des champignons",
                competitionTrophyID: "trophy-forest-river",
                trackLayout: layout(ovalPath(offsetX: 1, offsetY: 1))
            ),
            Circuit(
                id: "mountain-ice",
                worldID: "mountain",
                name: "Glacier glissant",
                emoji: "❄️",
                difficulty: .hard,
                lengthMeters: 800,
                unlockRequirement: "Débloquer Montagne Cube",
                competitionTrophyID: "trophy-mountain-ice",
                trackLayout: layout(ovalPath())
            ),
            Circuit(
                id: "mountain-peak",
                worldID: "mountain",
                name: "Pic du Coq",
                emoji: "⛰️",
                difficulty: .expert,
                lengthMeters: 920,
                unlockRequirement: "Trophée Glacier glissant",
                competitionTrophyID: "trophy-mountain-peak",
                trackLayout: layout(ovalPath(offsetX: 3))
            ),
            Circuit(
                id: "desert-oasis",
                worldID: "desert",
                name: "Oasis pixel",
                emoji: "🌴",
                difficulty: .hard,
                lengthMeters: 760,
                unlockRequirement: "Débloquer Désert Voxel",
                competitionTrophyID: "trophy-desert-oasis",
                trackLayout: layout(ovalPath(offsetY: 3))
            ),
            Circuit(
                id: "desert-dunes",
                worldID: "desert",
                name: "Dunes infernales",
                emoji: "🌪️",
                difficulty: .expert,
                lengthMeters: 980,
                unlockRequirement: "Trophée Oasis pixel",
                competitionTrophyID: "trophy-desert-dunes",
                trackLayout: layout(ovalPath(offsetX: 2, offsetY: 2))
            )
        ]
    }
}
