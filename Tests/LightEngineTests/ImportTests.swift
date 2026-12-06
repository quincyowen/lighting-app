import XCTest
@testable import LightEngine

final class ImportTests: XCTestCase {
    func testGDTFReadsAttributesCapabilitiesWheelAndPhysical() throws {
        let xml = """
        <?xml version="1.0" encoding="UTF-8"?>
        <GDTF DataVersion="1.2">
          <FixtureType Name="RGB Par" Manufacturer="Acme">
            <Wheels>
              <Wheel Name="Color">
                <Slot Name="Red" Color="1,0,0,1"/>
                <Slot Name="Open"/>
              </Wheel>
            </Wheels>
            <Models>
              <Model Name="Body" Length="0.30" Width="0.20" Height="0.10" PrimitiveType="Cube"/>
            </Models>
            <DMXModes>
              <DMXMode Name="4ch" Geometry="Body">
                <DMXChannels>
                  <DMXChannel Offset="1">
                    <LogicalChannel Attribute="Dimmer" Snap="No">
                      <ChannelFunction Attribute="Dimmer" Default="0/1" PhysicalFrom="0" PhysicalTo="1">
                        <ChannelSet Name="Closed" DMXFrom="0/1"/>
                        <ChannelSet Name="Open" DMXFrom="255/1"/>
                      </ChannelFunction>
                    </LogicalChannel>
                  </DMXChannel>
                  <DMXChannel Offset="2">
                    <LogicalChannel Attribute="ColorAdd_R">
                      <ChannelFunction Attribute="ColorAdd_R" Default="255/1"/>
                    </LogicalChannel>
                  </DMXChannel>
                  <DMXChannel Offset="5,6">
                    <LogicalChannel Attribute="Pan">
                      <ChannelFunction Attribute="Pan" Default="32768/2" Wheel="Color"/>
                    </LogicalChannel>
                  </DMXChannel>
                </DMXChannels>
              </DMXMode>
            </DMXModes>
          </FixtureType>
        </GDTF>
        """
        let archive = ZipArchive.stored(name: "description.xml", data: Data(xml.utf8))
        guard case .fixture(let type, let report) = try ShowImport.importData(archive, filename: "acme.gdtf") else {
            return XCTFail("expected a fixture")
        }
        XCTAssertEqual(type.manufacturer, "Acme")
        XCTAssertEqual(type.model, "RGB Par")
        XCTAssertEqual(type.wheels.first?.slots.map(\.name), ["Red", "Open"])
        XCTAssertEqual(type.physical?.depthMM ?? 0, 300, accuracy: 0.1)
        let mode = try XCTUnwrap(type.modes.first)
        XCTAssertEqual(mode.channels.map(\.attribute), ["dimmer", "red", "", "", "pan"])
        XCTAssertEqual(mode.channels[0].capabilities.map(\.name), ["Closed", "Open"])
        XCTAssertEqual(mode.channels[4].resolution, .bit16)
        XCTAssertEqual(mode.channels[4].wheel, "Color")
        XCTAssertFalse(report.notes.isEmpty)
        XCTAssertEqual(mode.channels[1].sourceName, "ColorAdd_R")
    }

    func testOpenFixtureLibraryKeepsCapabilityRanges() throws {
        let json = """
        {
          "name": "Wash",
          "manufacturer": "Acme",
          "physical": { "dimensions": [100, 200, 300], "weight": 4.5, "power": 80 },
          "availableChannels": {
            "Color Wheel": {
              "capabilities": [
                { "dmxRange": [0, 10], "type": "NoFunction" },
                { "dmxRange": [11, 40], "type": "WheelSlot" }
              ]
            }
          },
          "modes": [ { "name": "1ch", "shortName": "1", "channels": ["Color Wheel"] } ]
        }
        """.data(using: .utf8)!
        let type = try FixtureImport.openFixtureLibrary(json)
        XCTAssertEqual(type.physical?.widthMM, 100)
        XCTAssertEqual(type.physical?.weightKG, 4.5)
        let ranges = try XCTUnwrap(type.modes.first?.channels.first?.capabilities)
        XCTAssertEqual(ranges.map(\.dmxFrom), [0, 11])
        XCTAssertEqual(ranges.map(\.dmxTo), [10, 40])
        XCTAssertEqual(type.modes.first?.channels.first?.attribute, "color-wheel")
    }

    func testQLCFixtureUsesChannelNames() throws {
        let xml = """
        <?xml version="1.0" encoding="UTF-8"?>
        <FixtureDefinition>
          <Manufacturer>Acme</Manufacturer>
          <Model>RGB</Model>
          <Channel Name="Dimmer"><Group Byte="0">Intensity</Group></Channel>
          <Channel Name="Red">
            <Group Byte="0">Colour</Group>
            <Capability Min="0" Max="127">Dark</Capability>
            <Capability Min="128" Max="255">Full</Capability>
          </Channel>
          <Mode Name="2ch">
            <Channel Number="0">Dimmer</Channel>
            <Channel Number="1">Red</Channel>
          </Mode>
          <Physical>
            <Dimensions Weight="1.2" Width="150" Height="150" Depth="200"/>
            <Focus Type="Head" PanMax="540" TiltMax="270"/>
          </Physical>
        </FixtureDefinition>
        """
        guard case .fixture(let type, _) = try ShowImport.importData(Data(xml.utf8), filename: "rgb.qxf") else {
            return XCTFail("expected a fixture")
        }
        XCTAssertEqual(type.manufacturer, "Acme")
        XCTAssertEqual(type.modes.first?.channels.map(\.attribute), ["dimmer", "red"])
        XCTAssertEqual(type.modes.first?.channels[1].capabilities.count, 2)
        XCTAssertEqual(type.physical?.panMax, 540)
    }

    func testLightkeyProjectImportsPatchCuesPresetsAndMIDI() throws {
        let project = lightkeyProject()
        let library = [
            FixtureType(
                id: "gdtf-rgb",
                name: "RGB",
                manufacturer: "Acme",
                modes: [FixtureMode(id: "3ch", name: "3ch", channels: [
                    ChannelDef(attribute: "dimmer", kind: .intensity),
                    ChannelDef(attribute: "red", kind: .color),
                    ChannelDef(attribute: "green", kind: .color),
                ])],
                model: "RGB"
            ),
        ]
        guard case .show(let show, let report) = try ShowImport.importData(project, filename: "room.lightkeyproj", library: library) else {
            return XCTFail("expected a show")
        }
        XCTAssertEqual(show.fixtures.map(\.name), ["Par 1"])
        XCTAssertEqual(show.fixtures.first?.modeID, "mode-0")
        XCTAssertEqual(show.fixtureTypes.first?.modes.first?.name, "3ch")
        XCTAssertEqual(show.cues.map(\.name), ["Verse"])
        XCTAssertEqual(show.cues.first?.presets, show.presets.map(\.id))
        XCTAssertEqual(show.presets.first?.fixtureValues["par-1"]?["dimmer"]?.value ?? -1, 0.5, accuracy: 0.001)
        XCTAssertEqual(show.presets.first?.fixtureValues["par-1"]?["red"]?.value ?? -1, 1, accuracy: 0.01)
        XCTAssertEqual(show.presets.first?.fixtureValues["par-1"]?["blue"]?.value ?? 1, 0, accuracy: 0.01)
        XCTAssertEqual(show.midi.first?.channel, 2)
        XCTAssertEqual(show.midi.first?.note, 60)
        XCTAssertEqual(show.midi.first?.playbackID, show.playbacks.first?.id)
        XCTAssertTrue(show.sequences.isEmpty, "a sequence with no steps is left out")
        XCTAssertTrue(report.notes.first?.hasPrefix("Imported: 1 fixtures") == true)
        XCTAssertFalse(show.cues.first?.fixtureValues.keys.contains("1") == true)
    }

    func testReservedConsoleFormatsAreHooks() throws {
        XCTAssertThrowsError(try ShowImport.importData(Data("not a show".utf8), filename: "show.grandma2.xml")) { error in
            XCTAssertTrue("\(error)".contains("grandMA2"))
        }
        XCTAssertTrue(ShowImport.hooks.contains { $0.kind == .mvr && $0.implemented })
        XCTAssertTrue(ShowImport.hooks.contains { $0.kind == .hog && !$0.implemented })
        XCTAssertTrue(ShowImport.hooks.contains { $0.kind == .gdtf && $0.implemented })
    }

    func testFixtureMatchPrefersMakeModelAndMode() {
        let library = [
            FixtureType(id: "other", name: "RGB", manufacturer: "Other", modes: [FixtureMode(id: "3ch", name: "3ch", channels: [])], model: "RGB"),
            FixtureType(id: "acme", name: "RGB", manufacturer: "Acme", modes: [
                FixtureMode(id: "8ch", name: "8ch", channels: []),
                FixtureMode(id: "3ch", name: "3ch", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
            ], model: "RGB"),
        ]
        let hit = FixtureMatch.best(manufacturer: "Acme Lighting", model: "RGB", mode: "3ch", in: library)
        XCTAssertEqual(hit?.type.id, "acme")
        XCTAssertEqual(hit?.modeID, "3ch")
        XCTAssertEqual(hit?.score, 3)
    }

    private func lightkeyProject() -> Data {
        var objects: [Any] = ["$null"]
        func add(_ value: Any) -> [String: Int] {
            objects.append(value)
            return ["CF$UID": objects.count - 1]
        }
        func klass(_ name: String) -> [String: Int] {
            add(["$classname": name, "$classes": [name, "NSObject"]])
        }
        func text(_ value: String) -> [String: Int] {
            add(["NS.string": value, "$class": stringClass])
        }
        let stringClass = klass("NSMutableString")
        let arrayClass = klass("NSArray")
        let uuidClass = klass("NSUUID")
        func uuid(_ bytes: [UInt8]) -> [String: Int] {
            add(["NS.uuidbytes": Data(bytes), "$class": uuidClass])
        }
        func list(_ items: [[String: Int]], classRef: [String: Int]) -> [String: Int] {
            add(["NS.objects": items, "$class": classRef])
        }
        let fixtureClass = klass("LXDMXFixture")
        let profileClass = klass("LXFixtureProfile")
        let personalityClass = klass("LXPersonality")
        let intensityClass = klass("LXIntensityCapability")
        let presetClass = klass("LXPreset")
        let groupClass = klass("LXPresetGroup")
        let cueClass = klass("LXCue")
        let sequenceClass = klass("LXSequence")
        let bindingClass = klass("LXBinding")
        let triggerClass = klass("LXMIDITrigger")
        let actionClass = klass("LXAction")
        let dictClass = klass("NSDictionary")

        let fixtureUUID = uuid([1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1])
        let profileUUID = uuid([2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2])
        let cueUUID = uuid([3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3])
        let cap = add([
            "channel": 1,
            "name": text("Dimmer"),
            "$class": intensityClass,
        ])
        let componentClass = klass("LXColorComponentCapability")
        let colorCaps = ["Red", "Green", "Blue"].enumerated().map { offset, name in
            add(["channel": 2 + offset, "customName": text(name), "$class": componentClass])
        }
        let personality = add([
            "name": text("3ch"),
            "capabilities": list([cap] + colorCaps, classRef: arrayClass),
            "$class": personalityClass,
        ])
        let profile = add([
            "name": text("RGB"),
            "manufacturer": text("Acme"),
            "UUID": profileUUID,
            "personalities": list([personality], classRef: arrayClass),
            "$class": profileClass,
        ])
        let fixture = add([
            "shortName": text("Par 1"),
            "address": 1,
            "UUID": fixtureUUID,
            "fixtureProfileUUID": profileUUID,
            "personalityIndex": 0,
            "$class": fixtureClass,
        ])
        let packed = Int64(0xffff) << 32
        let fp: [String: Any] = [
            "umbrellaContainers": [
                "01000000000000000000000000000001": [
                    "definedFeatures": ["Intensity", "Color"],
                    "segmentContainers": [[
                        "intensity": 0.5,
                        "color": [packed],
                    ]],
                ],
            ],
        ]
        let fpData = try! PropertyListSerialization.data(fromPropertyList: fp, format: .xml, options: 0)
        let fpRef = add(fpData)
        let preset = add([
            "name": text("Warm"),
            "fpStore": fpRef,
            "$class": presetClass,
        ])
        _ = add([
            "name": text("Looks"),
            "childNodes": list([preset], classRef: arrayClass),
            "$class": groupClass,
        ])
        let cue = add([
            "name": text("Verse"),
            "UUID": cueUUID,
            "fadeInDuration": 2.0,
            "fadeOutDuration": 3.0,
            "priority": 4,
            "presets": list([preset], classRef: arrayClass),
            "$class": cueClass,
        ])
        _ = add(["name": text("Chase"), "$class": sequenceClass])
        let params = add([
            "NS.keys": [text("type"), text("activationBehavior"), text("cueUUID")],
            "NS.objects": [text("ToggleCue"), 0, cueUUID],
            "$class": dictClass,
        ])
        let trigger = add(["channel": 1, "note": 60, "$class": triggerClass])
        let action = add(["params": params, "$class": actionClass])
        _ = add(["trigger": trigger, "action": action, "$class": bindingClass])
        _ = cue

        let top: [String: Any] = [
            "fixtureProfiles": list([profile], classRef: arrayClass),
            "universes": list([fixture], classRef: arrayClass),
        ]
        let archive: [String: Any] = [
            "$archiver": "NSKeyedArchiver",
            "$version": 100000,
            "$top": top,
            "$objects": objects,
        ]
        return try! PropertyListSerialization.data(fromPropertyList: archive, format: .xml, options: 0)
    }
}
