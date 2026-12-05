import Foundation

/// A small loopback show so the operator desk can run with no lighting rig and no imported personalities.
public enum DemoShow {
    public static func make() -> Show {
        var show = Show(
            name: "Demo Show",
            fixtureTypes: [],
            fixtures: [],
            cues: [],
            playbacks: [],
            pages: [Page(id: 1, name: "Main", playbackIDs: [])]
        )
        show.settings.outputProtocol = .loopback
        show.settings.outputHost = "127.0.0.1"
        show.settings.sacnMulticast = false

        show = patch(&show, typeID: "par-rgbw", modeID: "standard", name: "Front", count: 4, universe: 1, address: 1)
        show = patch(&show, typeID: "dimmer", modeID: "1ch", name: "House", count: 2, universe: 1, address: 40)
        show = patch(&show, typeID: "mh-wash", modeID: "standard", name: "Mover", count: 2, universe: 1, address: 101)
        show = patch(&show, typeID: "haze", modeID: "2ch", name: "Haze", count: 1, universe: 1, address: 200)

        let spots: [String: (Double, Double)] = [
            "front-1": (0.18, 0.78),
            "front-2": (0.38, 0.78),
            "front-3": (0.58, 0.78),
            "front-4": (0.78, 0.78),
            "house-1": (0.35, 0.52),
            "house-2": (0.65, 0.52),
            "mover-1": (0.30, 0.22),
            "mover-2": (0.70, 0.22),
            "haze": (0.50, 0.40),
        ]
        for index in show.fixtures.indices {
            guard let spot = spots[show.fixtures[index].id] else { continue }
            show.fixtures[index].stageX = spot.0
            show.fixtures[index].stageY = spot.1
        }
        show.groups = [
            Group(id: "front", name: "Front", fixtureIDs: ["front-1", "front-2", "front-3", "front-4"], color: "66aaee"),
            Group(id: "house", name: "House", fixtureIDs: ["house-1", "house-2"], color: "e6d3a1"),
            Group(id: "movers", name: "Movers", fixtureIDs: ["mover-1", "mover-2"], color: "c58bff"),
        ]
        return show
    }

    private static func patch(_ show: inout Show, typeID: String, modeID: String, name: String, count: Int, universe: Int, address: Int) -> Show {
        let request = PatchRequest(typeID: typeID, modeID: modeID, name: name, count: count, universe: universe, address: address)
        do {
            return try OperatorPatch.add(request, to: show)
        } catch {
            // The demo addresses are fixed and free of overlaps. A throw means the built-in footprints changed.
            assertionFailure("Demo show could not patch \(name): \(error)")
            return show
        }
    }
}
