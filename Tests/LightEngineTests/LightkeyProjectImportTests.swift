import XCTest
@testable import LightEngine

/// Synthetic .lightkeyproj files shaped like a Lightkey 6.2 project. No real project data is in the repo.
final class LightkeyProjectImportTests: XCTestCase {
    static let moverUUID = "0A000000-0000-0000-0000-00000000000A"
    static let barUUID = "0B000000-0000-0000-0000-00000000000B"

    private func importShow(_ data: Data) throws -> (Show, ImportReport) {
        guard case .show(let show, let report) = try ShowImport.importData(data, filename: "Sunday.lightkeyproj") else {
            XCTFail("expected a show")
            throw LightError("not a show")
        }
        return (show, report)
    }

    func testPatchProfilesAndPixelBeams() throws {
        let (show, _) = try importShow(LKArchive.sample())
        let mover = try XCTUnwrap(show.fixtures.first { $0.name == "M1" })
        let bar = try XCTUnwrap(show.fixtures.first { $0.name == "B1" })
        XCTAssertEqual(mover.address, 1)
        XCTAssertEqual(bar.address, 11)
        XCTAssertEqual(mover.universe, 2)
        let moverMode = try XCTUnwrap(show.fixtureTypes.first { $0.id == mover.typeID }?.modes.first)
        XCTAssertEqual(moverMode.channels.reduce(0) { $0 + ($1.resolution == .bit16 ? 2 : 1) }, 9, "16-bit pan and tilt plus a trailing spare channel fill the footprint")
        XCTAssertEqual(moverMode.channels.first?.attribute, "pan")
        XCTAssertEqual(moverMode.channels.first?.resolution, .bit16)
        let wheel = try XCTUnwrap(moverMode.channels.first { $0.attribute == "color" })
        XCTAssertEqual(wheel.capabilities.map(\.colorHex), ["ffffff", "ff0000"])
        XCTAssertEqual(wheel.capabilities.last?.dmxTo, 255, "signed -1 is DMX 255")
        let barMode = try XCTUnwrap(show.fixtureTypes.first { $0.id == bar.typeID }?.modes.first)
        XCTAssertEqual(barMode.channels.map(\.attribute), ["dimmer", "red", "green", "blue", "red-5", "green-6", "blue-7"])
        XCTAssertNoThrow(try Engine(show: show))
    }

    func testPresetValuesCoverColourBeamsPositionWheelsAndZoom() throws {
        let (show, _) = try importShow(LKArchive.sample())
        let look = try XCTUnwrap(show.presets.first { $0.name == "Look" })
        XCTAssertEqual(look.folder, "Song A")
        let m = try XCTUnwrap(look.fixtureValues["m1"])
        XCTAssertEqual(m["dimmer"]?.value ?? -1, 1, accuracy: 0.001)
        XCTAssertEqual(m["pan"]?.value ?? -1, 0.5 + 90.0 / 540.0, accuracy: 0.001)
        XCTAssertEqual(m["tilt"]?.value ?? -1, 0.5, accuracy: 0.001)
        XCTAssertEqual(m["color"]?.value ?? -1, 137.5 / 255, accuracy: 0.001, "red picks the red wheel slot")
        XCTAssertEqual(m["gobo"]?.value ?? -1, 11.5 / 255, accuracy: 0.001)
        XCTAssertEqual(m["zoom"]?.value ?? -1, 0.5, accuracy: 0.001)
        let b = try XCTUnwrap(look.fixtureValues["b1"])
        XCTAssertEqual(b["dimmer"]?.value ?? -1, 0.8, accuracy: 0.001)
        XCTAssertEqual(b["red"]?.value ?? -1, 1, accuracy: 0.001)
        XCTAssertEqual(b["blue"]?.value ?? -1, 0, accuracy: 0.001)
        XCTAssertEqual(b["blue-7"]?.value ?? -1, 1, accuracy: 0.001)
        XCTAssertEqual(b["red-5"]?.value ?? -1, 0, accuracy: 0.001)
        XCTAssertEqual(look.effects.map(\.kind), [.dimmerSine])
        XCTAssertEqual(look.effects.first?.fixtureIDs, ["m1"])
        XCTAssertEqual(look.effects.first?.speedHz ?? 0, 0.25, accuracy: 0.001)
    }

    func testCuesSequencesLivePageAndShortcuts() throws {
        let (show, _) = try importShow(LKArchive.sample())
        let verse = try XCTUnwrap(show.cues.first { $0.name == "Verse" })
        XCTAssertEqual(verse.fadeIn, 2)
        XCTAssertEqual(verse.fadeOut, 3)
        XCTAssertEqual(verse.presets, show.presets.filter { $0.name == "Look" }.map(\.id))
        XCTAssertEqual(show.sequences.map(\.name), ["Chase"])
        XCTAssertEqual(show.sequences.first?.steps.count, 2)
        XCTAssertEqual(show.sequences.first?.steps.first?.hold, 2)
        let runner = try XCTUnwrap(show.cues.first { $0.name == "Run Chase" })
        XCTAssertEqual(runner.presets, [show.sequences[0].steps[0].presetID])
        let page = try XCTUnwrap(show.pages.first { $0.name == "Sunday" })
        XCTAssertEqual(page.frames.filter { $0.kind == "button" }.map(\.title), ["Verse"])
        XCTAssertEqual(page.frames.filter { $0.kind == "fader" }.map(\.title), ["Run Chase"])
        let key = try XCTUnwrap(show.hotkeys.first)
        XCTAssertEqual(key.chord, HotkeyChord(key: "v", shift: true))
        XCTAssertEqual(key.playbackID, show.playbacks.first { $0.cueIDs == [verse.id] }?.id)
        XCTAssertEqual(show.midi.count, 0, "a MIDI note for a cue that is not in the file is left out")
        XCTAssertNoThrow(try Engine(show: show))
    }

    func testSummarySaysWhatWasImportedApproximatedAndSkipped() throws {
        let (_, report) = try importShow(LKArchive.sample())
        XCTAssertEqual(report.notes.count, 3)
        XCTAssertTrue(report.notes[0].hasPrefix("Imported: 2 fixtures (2 profiles"))
        XCTAssertTrue(report.notes[0].contains("2 presets, 2 cues"))
        XCTAssertTrue(report.notes[0].contains("1 sequences"))
        XCTAssertTrue(report.notes[1].contains("pan/tilt in 1 preset values"))
        XCTAssertTrue(report.notes[1].contains("1 effects"))
        XCTAssertTrue(report.notes[2].contains("1 effects with no close match"))
        XCTAssertTrue(report.notes[2].contains("1 triggers with no cue or page"))
        XCTAssertTrue(report.notes[2].contains("prismType ×1"))
    }

    func testHostileValuesAndBrokenFilesNeverCrash() throws {
        let (show, _) = try importShow(LKArchive.sample(hostile: true))
        XCTAssertEqual(show.fixtures.first { $0.name == "M1" }?.address, 512)
        XCTAssertGreaterThan(show.fixtures.count, 0)
        let data = LKArchive.sample()
        XCTAssertThrowsError(try ShowImport.importData(data.prefix(data.count / 2), filename: "cut.lightkeyproj"))
        XCTAssertThrowsError(try ShowImport.importData(Data((0..<4096).map { UInt8(truncatingIfNeeded: $0 &* 2654435761) }), filename: "noise.lightkeyproj"))
        let notArchive = try PropertyListSerialization.data(fromPropertyList: ["hello": 1], format: .binary, options: 0)
        XCTAssertThrowsError(try ShowImport.importData(notArchive, filename: "plain.lightkeyproj"))
    }

    func testMCPToolWritesANewShowAndNeverOverwrites() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("lk-mcp-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let project = dir.appendingPathComponent("Sunday.lightkeyproj")
        try LKArchive.sample().write(to: project)
        let out = dir.appendingPathComponent("Sunday.json")
        let result = MCPImportLightkeyTool.call(["path": project.path, "out": out.path])
        XCTAssertFalse(result.isError, result.text)
        XCTAssertTrue(result.text.hasPrefix("Imported: 2 fixtures"))
        XCTAssertEqual(try Show.load(from: out).fixtures.map(\.name).sorted(), ["B1", "M1"])
        XCTAssertTrue(MCPImportLightkeyTool.call(["path": project.path, "out": out.path]).isError, "an existing file is not replaced")
        XCTAssertTrue(MCPImportLightkeyTool.call(["path": dir.appendingPathComponent("show.json").path]).isError)
        XCTAssertTrue(MCPToolRegistry.toolNames.contains("import_lightkey"))
    }

    func testValueConversions() {
        XCTAssertEqual(LightkeyValues.dmxByte(-1), 255)
        XCTAssertEqual(LightkeyValues.dmxByte(-126), 130)
        XCTAssertEqual(LightkeyValues.dmxByte(42), 42)
        let blueish = LightkeyValues.unpackColor(0x1295_0000_ffff)
        XCTAssertEqual(blueish.red, Double(0x1295) / 65535, accuracy: 1e-9)
        XCTAssertEqual(blueish.green, 0)
        XCTAssertEqual(blueish.blue, 1)
        XCTAssertEqual(LightkeyValues.angleToFader(radians: -.pi, rangeDegrees: 540), 0.5 - 180.0 / 540, accuracy: 1e-9)
        XCTAssertEqual(LightkeyValues.angleToFader(radians: .nan, rangeDegrees: 540), 0.5)
        XCTAssertEqual(LightkeyValues.angleToFader(radians: 10, rangeDegrees: 270), 1)
        XCTAssertEqual(LightkeyValues.zoomLevel(degrees: 40, minAngle: 10, maxAngle: 30), 1)
        XCTAssertNil(LightkeyValues.zoomLevel(degrees: 20, minAngle: 30, maxAngle: 30))
        XCTAssertEqual(LightkeyValues.uuidKey("0A000000-0000-0000-0000-00000000000A"), "0a00000000000000000000000000000a")
        XCTAssertEqual(LightkeyValues.chord(key: "x", modifierFlags: (1 << 20) | (1 << 18)), HotkeyChord(key: "x", command: true, control: true))
        let slots = [LightkeySetting(from: 0, to: 9, params: ["color": "ffffff"]), LightkeySetting(from: 10, to: 19, params: ["color": "00ff00"])]
        XCTAssertEqual(LightkeyValues.nearestSlot(red: 0.1, green: 0.9, blue: 0.2, in: slots)?.from, 10)
        XCTAssertEqual(LightkeyEffects.kind(effectClass: 2000, feature: "PanTilt"), .moveCircle)
        XCTAssertNil(LightkeyEffects.kind(effectClass: 3000, feature: "Fog"))
        XCTAssertEqual(LightkeyEffects.speedHz(duration: 0), 0.5)
    }

    /// Runs against real projects only when they exist locally: LIGHTKEY_PROJECT, or Tests/Fixtures/Private/*.lightkeyproj (git-ignored).
    func testRealProjectsWhenPresent() throws {
        var urls: [URL] = []
        if let path = ProcessInfo.processInfo.environment["LIGHTKEY_PROJECT"] { urls.append(URL(fileURLWithPath: path)) }
        let privateDir = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Fixtures/Private", isDirectory: true)
        urls += ((try? FileManager.default.contentsOfDirectory(at: privateDir, includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.pathExtension == "lightkeyproj" }
        for url in urls where FileManager.default.fileExists(atPath: url.path) {
            let (show, report) = try importShow(try Data(contentsOf: url))
            XCTAssertGreaterThan(show.fixtures.count, 0, url.lastPathComponent)
            XCTAssertGreaterThan(show.presets.filter { !$0.fixtureValues.isEmpty }.count, show.presets.count / 2, url.lastPathComponent)
            XCTAssertGreaterThan(show.cues.count, 0, url.lastPathComponent)
            XCTAssertTrue(report.notes.first?.hasPrefix("Imported:") == true)
            for type in show.fixtureTypes {
                for mode in type.modes {
                    let width = mode.channels.reduce(0) { $0 + ($1.resolution == .bit16 ? 2 : 1) }
                    XCTAssertNotNil(mode.name.range(of: "(\(width) ch)"), "\(type.name) \(mode.name) is \(width) channels wide")
                }
            }
            XCTAssertNoThrow(try Engine(show: show), url.lastPathComponent)
        }
    }
}

/// Builds NSKeyedArchiver object graphs the way Lightkey 6.2 writes them: scalars in dictionaries are
/// archive references, capability ranges are signed byte pairs, preset stores are nested plists keyed by dashed UUIDs.
private struct LKArchive {
    var objects: [Any] = ["$null"]
    var classes: [String: [String: Int]] = [:]

    mutating func add(_ value: Any) -> [String: Int] {
        objects.append(value)
        return ["CF$UID": objects.count - 1]
    }

    mutating func klass(_ name: String) -> [String: Int] {
        if let ref = classes[name] { return ref }
        let ref = add(["$classname": name, "$classes": [name, "NSObject"]])
        classes[name] = ref
        return ref
    }

    mutating func object(_ name: String, _ fields: [String: Any]) -> [String: Int] {
        var body = fields
        body["$class"] = klass(name)
        return add(body)
    }

    mutating func text(_ value: String) -> [String: Int] { object("NSString", ["NS.string": value]) }

    mutating func list(_ items: [[String: Int]]) -> [String: Int] { object("NSArray", ["NS.objects": items]) }

    mutating func uuid(_ text: String) -> [String: Int] {
        let hex = Array(text.replacingOccurrences(of: "-", with: ""))
        let bytes = stride(from: 0, to: 32, by: 2).map { UInt8(String(hex[$0...$0 + 1]), radix: 16)! }
        return object("NSUUID", ["NS.uuidbytes": Data(bytes)])
    }

    mutating func dict(_ pairs: [(String, Any)]) -> [String: Int] {
        let keys = pairs.map { add($0.0) }
        let values = pairs.map { pair -> [String: Int] in
            if let ref = pair.1 as? [String: Int] { return ref }
            return add(pair.1)
        }
        return object("NSDictionary", ["NS.keys": keys, "NS.objects": values])
    }

    mutating func setting(_ from: Int, _ to: Int, _ params: [(String, Any)] = []) -> [String: Int] {
        let range = object("_NSKeyedCoderOldStyleArray", ["$0": from, "$1": to, "NS.count": 2, "NS.type": 67, "NS.size": 1])
        return object("LXSetting", ["$0": range, "params": dict(params)])
    }

    mutating func cap(_ name: String, _ channel: Int, beam: Int? = nil, settings: [[String: Int]] = [], customName: String? = nil) -> [String: Int] {
        var fields: [String: Any] = ["channel": channel, "settings": list(settings)]
        if let beam {
            fields["beamIndexes"] = object("NSMutableIndexSet", ["NSRangeCount": 1, "NSLocation": beam, "NSLength": 1])
        }
        if let customName { fields["customName"] = text(customName) }
        return object(name, fields)
    }

    mutating func component(_ name: String, _ channel: Int, beam: Int?) -> [String: Int] {
        cap("LXColorComponentCapability", channel, beam: beam, settings: [setting(0, -1, [("componentName", name)])])
    }

    static func packed(_ r: Int64, _ g: Int64, _ b: Int64) -> Int64 { (r << 32) | (g << 16) | b }

    static func sample(hostile: Bool = false) -> Data {
        var a = LKArchive()
        let moverProfileUUID = a.uuid("0C000000-0000-0000-0000-00000000000C")
        let barProfileUUID = a.uuid("0D000000-0000-0000-0000-00000000000D")
        let red = a.object("LXRGBColor", ["Cmps": Data([255, 0, 0])])
        let white = a.object("LXRGBColor", ["Cmps": Data([255, 255, 255])])
        let moverCaps = [
            a.cap("LXPanCapability", 0, settings: [a.setting(0, 0)]),
            a.cap("LXPanFineCapability", 1),
            a.cap("LXTiltCapability", 2),
            a.cap("LXTiltFineCapability", 3),
            a.cap("LXIntensityCapability", hostile ? 10_000_000 : 4),
            a.cap("LXColorWheelCapability", 5, settings: [a.setting(0, 19, [("color", white), ("mode", 0)]), a.setting(20, -1, [("color", red), ("mode", 0)])]),
            a.cap("LXGoboCapability", 6, settings: [a.setting(0, 7, [("goboIdentifier", "builtin.open")]), a.setting(8, 15, [("goboIdentifier", "numeric.1")])]),
            a.cap("LXZoomCapability", 7, settings: [a.setting(0, -1, [("minAngle", 10), ("maxAngle", 30)])]),
        ]
        let moverMode = a.object("LXPersonality", ["capabilities": a.list(moverCaps), "footprint": hostile ? -5 : 9])
        let moverProfile = a.object("LXFixtureProfile", [
            "name": a.text("Spot Mover"), "manufacturer": a.text("Acme"), "UUID": moverProfileUUID,
            "personalities": a.list([moverMode]), "panRange": 540.0, "tiltRange": 270.0,
        ])
        var barCaps = [a.cap("LXIntensityCapability", 0)]
        for (beam, base) in [(0, 1), (1, 4)] {
            barCaps += [a.component("Red", base, beam: beam), a.component("Green", base + 1, beam: beam), a.component("Blue", base + 2, beam: beam)]
        }
        let barMode = a.object("LXPersonality", ["capabilities": a.list(barCaps), "footprint": 7])
        let barProfile = a.object("LXFixtureProfile", [
            "name": a.text("Pixel Bar"), "manufacturer": a.text("Acme"), "UUID": barProfileUUID,
            "personalities": a.list([barMode]), "panRange": 0.0, "tiltRange": 0.0,
        ])
        let mover = a.object("LXDMXFixture", [
            "shortName": a.text("M1"), "address": hostile ? Int.max : 0, "UUID": a.uuid(LightkeyProjectImportTests.moverUUID),
            "fixtureProfileUUID": moverProfileUUID, "personalityIndex": hostile ? 99 : 0,
            "panLowerLimit": Double.nan,
        ])
        let bar = a.object("LXDMXFixture", [
            "shortName": a.text("B1"), "address": 10, "UUID": a.uuid(LightkeyProjectImportTests.barUUID),
            "fixtureProfileUUID": barProfileUUID, "personalityIndex": 0,
        ])
        let universe = a.object("LXDMXUniverse", ["index": 2, "priority": 20, "fixtures": a.list([mover, bar]), "lastKnownDeviceName": a.text("Storm")])

        let effectParams = try! PropertyListSerialization.data(fromPropertyList: [
            "$archiver": "NSKeyedArchiver", "$version": 100000,
            "$top": ["root": ["CF$UID": 1]],
            "$objects": ["$null", ["NS.keys": [["CF$UID": 2]], "NS.objects": [["CF$UID": 3]], "$class": ["CF$UID": 4]], "duration", 4.0,
                         ["$classname": "NSDictionary", "$classes": ["NSDictionary", "NSObject"]]],
        ] as [String: Any], format: .binary, options: 0)
        let store: [String: Any] = [
            "isMutable": false,
            "umbrellaContainers": [
                LightkeyProjectImportTests.moverUUID: [
                    "definedFeatures": ["Intensity", "PanTilt", "Color", "GoboWheel0", "Zoom"],
                    "segmentContainers": [["intensity": 1.0, "panAngle": hostile ? Double.infinity : Double.pi / 2, "tiltAngle": 0.0, "color": [packed(0xffff, 0, 0)]]],
                    "fixtureContainer": [
                        "gobo0": ["id": "numeric.1", "wheelIndex": 0],
                        "zoomAngle": 20.0,
                        "prismType0": 6,
                    ],
                ],
                LightkeyProjectImportTests.barUUID: [
                    "definedFeatures": ["Intensity", "Color"],
                    "segmentContainers": [
                        ["intensity": 0.8, "color": [packed(0xffff, 0, 0)]],
                        ["intensity": 0.8, "color": [packed(0, 0, 0xffff)]],
                    ],
                ],
                "FFFFFFFF-0000-0000-0000-000000000000": ["segmentContainers": [["intensity": "loud"]]],
            ],
            "effects": [
                ["effectClass": 3000, "feature": "Intensity", "extent": [LightkeyProjectImportTests.moverUUID: ["all": [:]]], "parameters": effectParams],
                ["effectClass": 9999, "feature": "Laser", "extent": [:], "parameters": Data([1, 2, 3])],
            ],
        ]
        let fpData = try! PropertyListSerialization.data(fromPropertyList: store, format: .binary, options: 0)
        let look = a.object("LXPreset", ["name": a.text("Look"), "UUID": a.uuid("1A000000-0000-0000-0000-00000000001A"), "fpStore": a.add(fpData)])
        let emptyStore = try! PropertyListSerialization.data(fromPropertyList: ["umbrellaContainers": [String: Any]()], format: .binary, options: 0)
        let look2 = a.object("LXPreset", ["name": a.text("Look 2"), "UUID": a.uuid("1B000000-0000-0000-0000-00000000001B"), "fpStore": a.add(emptyStore)])
        let song = a.object("LXPresetGroup", ["name": a.text("Song A"), "childNodes": a.list([look, look2])])
        let root = a.object("LXRootPresetGroup", ["name": a.text("Root Preset Group"), "childNodes": a.list([song])])
        let chase = a.object("LXSequence", [
            "name": a.text("Chase"), "UUID": a.uuid("2A000000-0000-0000-0000-00000000002A"),
            "childNodes": a.list([look, look2]), "holdDuration": 2.0, "crossfadeDuration": 0.5, "speed": 1.0, "freezesAtEnd": true,
        ])
        let verseUUID = a.uuid("3A000000-0000-0000-0000-00000000003A")
        let verse = a.object("LXCue", ["name": a.text("Verse"), "UUID": verseUUID, "fadeInDuration": 2.0, "fadeOutDuration": 3.0, "priority": 5, "presets": a.list([look])])
        let runner = a.object("LXCue", ["name": a.text("Run Chase"), "UUID": a.uuid("3B000000-0000-0000-0000-00000000003B"), "fadeInDuration": 0.0, "fadeOutDuration": 0.0, "priority": 5, "presets": a.list([chase])])
        let button = a.object("LXCpanButton", ["type": 0, "behavior": 0, "rect": a.text("{{10, 40}, {120, 36}}"), "cue": verse])
        let fader = a.object("LXCpanButton", ["type": 1, "behavior": 0, "rect": a.text("{{140, 40}, {36, 160}}"), "cue": runner, "vertical": true])
        let frame = a.object("LXCpanFrame", ["name": a.text("Worship"), "rect": a.text(hostile ? "{{1e999, -1e999}, {400, 300}}" : "{{0, 0}, {400, 300}}"), "priority": 5, "members": a.list([button, fader])])
        let panel = a.object("LXControlPanel", ["name": a.text("Sunday"), "UUID": a.uuid("4A000000-0000-0000-0000-00000000004A"), "priority": 5, "items": a.list([frame, button, fader])])
        let keyTrigger = a.object("LXKeyTrigger", ["triggerType": 0, "shortcut": a.dict([("characters", "V"), ("charactersIgnoringModifiers", "v"), ("modifierFlags", 1 << 17), ("keyCode", 9)])])
        let keyAction = a.object("LXAction", ["params": a.dict([("type", "ToggleCue"), ("activationBehavior", 2), ("cueUUID", verseUUID)])])
        let keyBinding = a.object("LXBinding", ["trigger": keyTrigger, "action": keyAction])
        let midiTrigger = a.object("LXMIDITrigger", ["channel": hostile ? Int.max : 0, "note": 24, "commandType": 159])
        let midiAction = a.object("LXAction", ["params": a.dict([("type", "ToggleCue"), ("activationBehavior", 2), ("cueUUID", a.uuid("EEEEEEEE-0000-0000-0000-00000000EEEE"))])])
        let midiBinding = a.object("LXBinding", ["trigger": midiTrigger, "action": midiAction])
        _ = a.object("LXFutureThing", ["weird": hostile ? Int.min : 1, "channel": "not a number"])
        let top: [String: Any] = [
            "fixtureProfiles": a.list([moverProfile, barProfile]),
            "universes": a.list([universe]),
            "rootPresetGroup": root,
            "livePanels": a.list([panel]),
            "movementPaths": a.list([]),
            "keyBindings": a.list([keyBinding, midiBinding]),
        ]
        let archive: [String: Any] = ["$archiver": "NSKeyedArchiver", "$version": 100000, "$top": top, "$objects": a.objects]
        return try! PropertyListSerialization.data(fromPropertyList: archive, format: .xml, options: 0)
    }
}
