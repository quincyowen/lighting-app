import XCTest
@testable import LightEngine

final class PlotTests: XCTestCase {
    func testPlotFollowsThePatch() throws {
        let show = sample()
        let first = PlotMath.marks(show)[0]
        XCTAssertEqual(first.label.contains("U1.10"), true)
        XCTAssertEqual(first.purpose, "Front wash")
        XCTAssertEqual(first.mode, "Standard")
        XCTAssertEqual(first.channels, 2)
        var edited = show
        edited.fixtures[0].address = 25
        edited.fixtures[0].purpose = "Special"
        let next = PlotMath.marks(edited)[0]
        XCTAssertTrue(next.label.contains("U1.25"))
        XCTAssertTrue(next.label.contains("Special"))
        XCTAssertEqual(next.topX, first.topX)
        let pdf = String(decoding: PlotMath.pdf(show: edited), as: UTF8.self)
        XCTAssertTrue(pdf.hasPrefix("%PDF"))
        XCTAssertTrue(pdf.contains("Special"))
        XCTAssertTrue(pdf.contains("U1.25"))
    }

    func testSymbolSizeComesFromTheGDTFModel() throws {
        let data = try Data(contentsOf: packageRoot().appendingPathComponent("Tests/Fixtures/test.gdtf"))
        let (type, _) = try GDTFImport.read(data)
        let symbol = PlotMath.symbolSize(type)
        XCTAssertEqual(symbol.widthMM, 585.012, accuracy: 0.01)
        XCTAssertEqual(symbol.depthMM, 541.982, accuracy: 0.01)
        let mesh = MeshImport.vertices3DS(try XCTUnwrap(type.gdtfPackage?.file("models/3ds/Base.3ds")))
        XCTAssertGreaterThan(mesh.count, 3)
        var floats: [Float] = [1, 0, 0, 0, 2, 0, 0, 0, 3]
        let raw = floats.withUnsafeBytes { Data($0) }.base64EncodedString()
        let gltf = """
        {"accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3"}],"bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":36}],"buffers":[{"uri":"data:application/octet-stream;base64,\(raw)"}]}
        """.data(using: .utf8)!
        let parsed = MeshImport.verticesGLTF(gltf)
        XCTAssertEqual(parsed.count, 3)
        XCTAssertEqual(parsed[1].y, 2, accuracy: 0.001)
    }

    func testPipeFeedsMVRAndFrontElevation() {
        var show = sample()
        show.scene = StageScene(
            room: StageRoom(widthMM: 10_000, depthMM: 8_000, heightMM: 5_000),
            pipes: [StagePipe(id: "p", name: "First electric", xMM: 0, yMM: 2000, zMM: 4500, lengthMM: 10_000, kind: "pipe")]
        )
        show.fixtures[0].heightMM = 4500
        let mark = PlotMath.marks(show)[0]
        XCTAssertEqual(mark.frontZ, 4500)
        XCTAssertEqual(mark.topX, 2_000, accuracy: 0.1)
        let xml = MVRArchive.xml(show)
        XCTAssertTrue(xml.contains("First electric"))
        XCTAssertTrue(xml.contains("<Truss"))
    }

    private func sample() -> Show {
        let type = FixtureType(id: "par", name: "PAR", modes: [
            FixtureMode(id: "std", name: "Standard", channels: [
                ChannelDef(attribute: "dimmer", kind: .intensity),
                ChannelDef(attribute: "red", kind: .color),
            ]),
        ])
        return Show(
            name: "Room",
            fixtureTypes: [type],
            fixtures: [
                Fixture(id: "a", name: "Front 1", typeID: "par", modeID: "std", universe: 1, address: 10, stageX: 0.2, stageY: 0.3, purpose: "Front wash"),
            ],
            cues: [],
            playbacks: [],
            scene: StageScene(room: StageRoom(widthMM: 10_000, depthMM: 8_000, heightMM: 5_000))
        )
    }
}
