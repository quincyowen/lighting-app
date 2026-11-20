import XCTest
@testable import LightEngine

final class FormatRoundTripTests: XCTestCase {
    func testPublicGDTFKeepsGeometryWheelsAndChannelFunctions() throws {
        let original = try Data(contentsOf: fixture("test.gdtf"))
        let (type, _) = try GDTFImport.read(original)
        XCTAssertEqual(type.name, "Robe ColorWash 2500 AT")
        XCTAssertEqual(type.manufacturer, "Custom")
        XCTAssertEqual(type.origin, .imported)
        let xml = try XCTUnwrap(type.gdtfPackage?.descriptionXML)
        XCTAssertTrue(xml.contains("<Beam"))
        XCTAssertTrue(xml.contains("Name=\"Yoke\""))
        XCTAssertTrue(xml.contains("<ChannelFunction"))
        XCTAssertTrue(xml.contains("<PhysicalDescriptions>"))
        XCTAssertNotNil(type.gdtfPackage?.file("models/3ds/Yoke.3ds"))
        XCTAssertNotNil(type.gdtfPackage?.file("thumbnail.svg"))
        XCTAssertGreaterThanOrEqual(type.modes.count, 1)

        var edited = type
        edited.name = "Robe ColorWash 2500 AT (Custom)"
        edited.origin = .custom
        edited.sourceID = type.id
        var package = try XCTUnwrap(edited.gdtfPackage)
        let png = Data([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00])
        package.descriptionXML = package.descriptionXML.replacingOccurrences(
            of: "<Wheels/>",
            with: "<Wheels><Wheel Name=\"Gobo\"><Slot Name=\"Dots\" MediaFileName=\"wheels/dots.png\"/></Wheel></Wheels>"
        )
        package.files.append(GDTFFile(name: "wheels/dots.png", data: png))
        edited.gdtfPackage = package

        let exported = GDTFExport.zip(edited)
        let files = try ZipArchive.extract(exported)
        let againXML = String(decoding: try XCTUnwrap(files["description.xml"]), as: UTF8.self)
        XCTAssertTrue(againXML.contains("Name=\"Robe ColorWash 2500 AT (Custom)\""))
        XCTAssertTrue(againXML.contains("<Beam"))
        XCTAssertTrue(againXML.contains("Name=\"Yoke\""))
        XCTAssertTrue(againXML.contains("<ChannelFunction"))
        XCTAssertEqual(files["thumbnail.svg"], type.gdtfPackage?.file("thumbnail.svg"))
        XCTAssertEqual(files["models/3ds/Body.3ds"], type.gdtfPackage?.file("models/3ds/Body.3ds"))
        XCTAssertEqual(files["wheels/dots.png"], png)
        let (round, _) = try GDTFImport.read(exported)
        XCTAssertEqual(round.wheels.first?.name, "Gobo")
        XCTAssertEqual(round.wheels.first?.slots.first?.mediaFile, "wheels/dots.png")
        XCTAssertEqual(round.gdtfPackage?.file("wheels/dots.png"), png)
    }

    func testPublicMVRBuildsPatchAndStage() throws {
        let data = try Data(contentsOf: fixture("7-fixtures-sample.mvr"))
        let show = try MVRArchive.read(data)
        XCTAssertEqual(show.fixtures.count, 7)
        XCTAssertGreaterThanOrEqual(show.scene?.layers.count ?? 0, 1)
        XCTAssertEqual(show.fixtures.map(\.mvrAddress), Array(repeating: 0, count: 7))
        XCTAssertGreaterThan(Set(show.fixtures.compactMap(\.stageX)).count, 1)
        XCTAssertFalse(show.fixtureTypes.isEmpty)
        XCTAssertEqual(show.fixtures.first?.modeID.isEmpty, false)
        let exported = String(decoding: try XCTUnwrap(ZipArchive.extract(MVRArchive.zip(show))["GeneralSceneDescription.xml"]), as: UTF8.self)
        XCTAssertEqual(exported.components(separatedBy: "<Fixture ").count - 1, 7)
        XCTAssertTrue(exported.contains("<Address break=\"0\">\(show.fixtures[0].address)</Address>"))
        XCTAssertTrue(exported.contains("Design Layer-1"))
        let files = try ZipArchive.extract(MVRArchive.zip(show))
        let spec = MVRArchive.gdtfFileName(show.fixtureTypes.first)
        XCTAssertNotNil(files[spec])
        XCTAssertTrue(exported.contains("<GDTFSpec>\(spec)</GDTFSpec>"))
    }

    func testMVRFocusTrussAndSceneObject() throws {
        let xml = """
        <?xml version="1.0" encoding="UTF-8"?>
        <GeneralSceneDescription verMajor="1" verMinor="6">
          <Scene>
            <Layers>
              <Layer name="Rig" uuid="layer-1">
                <ChildList>
                  <FocusPoint name="Singer" uuid="focus-1"><Matrix>{1,0,0}{0,1,0}{0,0,1}{1000,2000,0}</Matrix></FocusPoint>
                  <Truss name="Downstage" uuid="truss-1"><Matrix>{1,0,0}{0,1,0}{0,0,1}{0,0,6000}</Matrix></Truss>
                  <SceneObject name="Set wall" uuid="wall-1"><Matrix>{1,0,0}{0,1,0}{0,0,1}{0,8000,0}</Matrix></SceneObject>
                </ChildList>
              </Layer>
            </Layers>
          </Scene>
        </GeneralSceneDescription>
        """
        let archive = ZipArchive.archive([("GeneralSceneDescription.xml", Data(xml.utf8))])
        let show = try MVRArchive.read(archive)
        XCTAssertEqual(show.scene?.focusPoints.map(\.name), ["Singer"])
        XCTAssertEqual(show.scene?.references.map(\.kind), ["truss", "scene"])
        let again = try MVRArchive.read(MVRArchive.zip(show))
        XCTAssertEqual(again.scene?.focusPoints.first?.name, "Singer")
        XCTAssertEqual(again.scene?.references.map(\.name).sorted(), ["Downstage", "Set wall"])
    }

    func testMVRXchangeMovesASceneAcrossLocalhost() throws {
        let file = try Data(contentsOf: fixture("7-fixtures-sample.mvr"))
        let encoded = MVRXchange.filePacket(file)
        let parsed = try MVRXchange.parse(encoded)
        XCTAssertEqual(parsed.type, 1)
        XCTAssertEqual(parsed.payload, file)
        let join = try MVRXchange.parse(MVRXchange.jsonPacket(MVRXchange.join(stationName: "Lighting", stationUUID: "a", fileUUID: "file", fileSize: 3)))
        XCTAssertEqual(join.type, 0)
        XCTAssertTrue(String(decoding: join.payload, as: UTF8.self).contains("MVR_JOIN"))
        let received = try MVRXchange.exchangeOnLocalhost(file: file, fileUUID: "scene-1")
        XCTAssertEqual(received, file)
        let show = try MVRArchive.read(received)
        XCTAssertEqual(show.fixtures.count, 7)
    }

    func testExportOpensWithTheSameShapeBlenderDMXImports() throws {
        let type = FixtureType(id: "wash", name: "Wash", modes: [
            FixtureMode(id: "mode", name: "DMX Mode", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let show = Show(
            name: "Plot",
            fixtureTypes: [type],
            fixtures: [
                Fixture(id: "a", name: "Front", typeID: "wash", modeID: "mode", universe: 2, address: 1, stageX: 0.25, stageY: 0.5, heightMM: 4000),
            ],
            cues: [],
            playbacks: [],
            scene: StageScene(room: StageRoom(widthMM: 10_000, depthMM: 8_000, heightMM: 6_000))
        )
        let archive = MVRArchive.zip(show)
        let files = try ZipArchive.extract(archive)
        let xml = String(decoding: try XCTUnwrap(files["GeneralSceneDescription.xml"]), as: UTF8.self)
        XCTAssertTrue(xml.contains("<GDTFSpec>wash.gdtf</GDTFSpec>"))
        XCTAssertTrue(xml.contains("<GDTFMode>DMX Mode</GDTFMode>"))
        XCTAssertTrue(xml.contains("<Address break=\"0\">513</Address>"))
        XCTAssertNotNil(files["wash.gdtf"])
        let gdtfXML = String(decoding: try XCTUnwrap(ZipArchive.extract(try XCTUnwrap(files["wash.gdtf"]))["description.xml"]), as: UTF8.self)
        XCTAssertTrue(gdtfXML.contains("Name=\"DMX Mode\""))
        let again = try MVRArchive.read(archive)
        XCTAssertEqual(again.fixtures.first?.universe, 2)
        XCTAssertEqual(again.fixtures.first?.address, 1)
        XCTAssertEqual(again.fixtures.first?.modeID, "dmx-mode")
        XCTAssertEqual(BlenderDMXLink.artNetPortAddress(showUniverse: 1), 0)
        XCTAssertEqual(BlenderDMXLink.sacnUniverse(showUniverse: 2), 2)
        let desk = LoopbackOutput()
        let visualizer = LoopbackOutput()
        FanoutOutput([desk, visualizer]).send(universes: [1: [255]], at: 0)
        XCTAssertEqual(desk.universes[1]?[0], 255)
        XCTAssertEqual(visualizer.universes[1]?[0], 255)
        let join = MVRXchange.join(stationName: "Lighting", stationUUID: "station", fileUUID: "file", fileSize: 4)
        XCTAssertTrue(join.contains("\"Type\":\"MVR_JOIN\""))
        XCTAssertTrue(join.contains("StationUUID"))
        XCTAssertEqual(MVRXchange.serviceType, "_mvrxchange._tcp")
    }

    func testGDTFShareRequestsUseTheCallersAccount() throws {
        let login = GDTFShare.loginRequest(user: "desk", password: "secret-value")
        XCTAssertEqual(login.url, GDTFShare.loginURL)
        XCTAssertEqual(login.httpMethod, "POST")
        let body = try XCTUnwrap(login.httpBody)
        XCTAssertFalse(GDTFShare.loginURL.absoluteString.contains("secret-value"))
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: body) as? [String: String])
        XCTAssertEqual(json["user"], "desk")
        XCTAssertEqual(json["password"], "secret-value")
        let download = GDTFShare.downloadRequest(revision: 42, cookie: "session=abc")
        XCTAssertEqual(download.url?.query, "rid=42")
        XCTAssertEqual(download.value(forHTTPHeaderField: "Cookie"), "session=abc")
        XCTAssertEqual(GDTFShare.attribution, "Powered by GDTF")
    }

    private func fixture(_ name: String) -> URL {
        packageRoot().appendingPathComponent("Tests/Fixtures/\(name)")
    }
}
