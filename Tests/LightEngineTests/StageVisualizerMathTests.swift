import XCTest
@testable import LightEngine

final class StageVisualizerMathTests: XCTestCase {
    func testHomeBeamPointsDownAndAFloorMountPointsUp() {
        let hung = moverProfile()
        let down = BeamDirectionMath.venue(pan: 0.5, tilt: 0.5, profile: hung, hangYaw: 0, pitch: 0, roll: 0)
        XCTAssertEqual(down.x, 0, accuracy: 1e-9)
        XCTAssertEqual(down.y, 0, accuracy: 1e-9)
        XCTAssertEqual(down.z, -1, accuracy: 1e-9)

        var standing = hung
        standing.hanging = false
        let up = BeamDirectionMath.venue(pan: 0.5, tilt: 0.5, profile: standing, hangYaw: 0, pitch: 0, roll: 0)
        XCTAssertEqual(up.x, 0, accuracy: 1e-9)
        XCTAssertEqual(up.z, 1, accuracy: 1e-9)
    }

    func testPanAndTiltFollowTheProfileRange() {
        let profile = moverProfile()
        let tilt = 0.5 + 90 / 270
        let pan = 0.5 + 90 / 540
        let stageRight = BeamDirectionMath.venue(pan: pan, tilt: tilt, profile: profile, hangYaw: 0, pitch: 0, roll: 0)
        XCTAssertEqual(stageRight.x, 1, accuracy: 1e-9)
        XCTAssertEqual(stageRight.y, 0, accuracy: 1e-9)
        XCTAssertEqual(stageRight.z, 0, accuracy: 1e-9)

        let downstage = BeamDirectionMath.venue(pan: 0.5, tilt: tilt, profile: profile, hangYaw: 0, pitch: 0, roll: 0)
        XCTAssertEqual(downstage.x, 0, accuracy: 1e-9)
        XCTAssertEqual(downstage.y, 1, accuracy: 1e-9)

        var narrow = profile
        narrow.panRange = 360
        XCTAssertEqual(BeamDirectionMath.degrees(unit: 1, range: narrow.panRange, inverted: false), 180, accuracy: 1e-9)
        XCTAssertEqual(BeamDirectionMath.degrees(unit: 1, range: 540, inverted: true), -270, accuracy: 1e-9)
        let flipped = BeamDirectionMath.venue(pan: 1, tilt: tilt, profile: {
            var copy = profile
            copy.panInverted = true
            return copy
        }(), hangYaw: 0, pitch: 0, roll: 0)
        let homeLeft = BeamDirectionMath.venue(pan: 0, tilt: tilt, profile: profile, hangYaw: 0, pitch: 0, roll: 0)
        XCTAssertEqual(flipped.x, homeLeft.x, accuracy: 1e-9)
        XCTAssertEqual(flipped.y, homeLeft.y, accuracy: 1e-9)
    }

    func testHangYawMatchesTheVenueMatrix() {
        let profile = moverProfile()
        let tilt = 0.5 + 90 / 270
        let aimed = BeamDirectionMath.venue(pan: 0.5, tilt: tilt, profile: profile, hangYaw: 90, pitch: 0, roll: 0)
        XCTAssertEqual(aimed.x, -1, accuracy: 1e-9)
        XCTAssertEqual(aimed.y, 0, accuracy: 1e-9)
        XCTAssertEqual(aimed.z, 0, accuracy: 1e-9)

        let pose = VenuePose(xMM: 10, yMM: 20, zMM: 30, yaw: 20, pitch: -15, roll: 8)
        let text = VenueMath.matrixText(pose)
        let groups = matrixGroups(text)
        let rotated = VenueMath.rotate(x: 1, y: 0, z: 0, by: pose)
        XCTAssertEqual(rotated.x, groups[0][0], accuracy: 5e-4)
        XCTAssertEqual(rotated.y, groups[1][0], accuracy: 5e-4)
        XCTAssertEqual(rotated.z, groups[2][0], accuracy: 5e-4)

        let pitched = BeamDirectionMath.venue(pan: 0.5, tilt: 0.5, profile: profile, hangYaw: 0, pitch: 90, roll: 0)
        XCTAssertEqual(pitched.x, -1, accuracy: 1e-9)
        XCTAssertEqual(pitched.y, 0, accuracy: 1e-9)
        XCTAssertEqual(pitched.z, 0, accuracy: 1e-9)
    }

    func testStaticHangAimsOffVertical() {
        let profile = VisualizerProfile(
            panRange: 0, tiltRange: 0, panInverted: false, tiltInverted: false,
            narrowDegrees: 28, wideDegrees: 28, hanging: true, usesZoom: false, usesGobo: false, mover: false
        )
        let beam = BeamDirectionMath.venue(pan: 0.2, tilt: 0.8, profile: profile, hangYaw: 0, pitch: 0, roll: 0)
        XCTAssertEqual(beam.x, 0, accuracy: 1e-9)
        XCTAssertGreaterThan(beam.y, 0)
        XCTAssertLessThan(beam.z, 0)
        let offVertical = atan2(hypot(beam.x, beam.y), -beam.z) * 180 / Double.pi
        XCTAssertEqual(offVertical, BeamDirectionMath.staticAimDegrees, accuracy: 1e-6)
    }

    func testZoomAndGoboChangeBeamWidth() {
        let profile = moverProfile(usesZoom: true, usesGobo: true, narrow: 6, wide: 40)
        let tight = VisualizerCone.make(zoom: 0, gobo: 0, profile: profile)
        let wide = VisualizerCone.make(zoom: 1, gobo: 0, profile: profile)
        let gobo = VisualizerCone.make(zoom: 1, gobo: 1, profile: profile)
        XCTAssertEqual(tight.angleDegrees, 6, accuracy: 1e-9)
        XCTAssertEqual(wide.angleDegrees, 40, accuracy: 1e-9)
        XCTAssertLessThan(gobo.angleDegrees, wide.angleDegrees * 0.5)
        XCTAssertLessThan(gobo.softness, wide.softness)
        XCTAssertLessThan(gobo.coreAngleDegrees, gobo.angleDegrees)

        var fixed = profile
        fixed.usesZoom = false
        fixed.usesGobo = false
        let ignored = VisualizerCone.make(zoom: 1, gobo: 1, profile: fixed)
        XCTAssertEqual(ignored.angleDegrees, 23, accuracy: 1e-9)
    }

    func testHazeDrivesOpacity() {
        XCTAssertEqual(HazeBeam.opacity(dimmer: 1, haze: 1, blackout: true), 0, accuracy: 1e-12)
        XCTAssertEqual(HazeBeam.opacity(dimmer: 0, haze: 1), 0, accuracy: 1e-12)
        let clear = HazeBeam.opacity(dimmer: 1, haze: 0)
        let thick = HazeBeam.opacity(dimmer: 1, haze: 1)
        let half = HazeBeam.opacity(dimmer: 0.5, haze: 1)
        XCTAssertEqual(clear, 0.045, accuracy: 1e-12)
        XCTAssertEqual(thick, 0.92, accuracy: 1e-12)
        XCTAssertEqual(half, 0.46, accuracy: 1e-12)
        XCTAssertLessThan(HazeBeam.opacity(dimmer: 1, haze: 0.2), HazeBeam.opacity(dimmer: 1, haze: 0.8))
    }

    func testBeamTravelAndRadius() {
        let room = StageRoom.default
        let down = StageVec3(x: 0, y: 0, z: -1)
        XCTAssertEqual(BeamTravel.millimeters(originZMM: 5_000, direction: down, room: room), 5_000, accuracy: 1e-6)
        XCTAssertEqual(BeamTravel.millimeters(originZMM: 0, direction: down, room: room), 250, accuracy: 1e-6)
        let diagonal = StageVec3(x: 0, y: sin(Double.pi / 4), z: -cos(Double.pi / 4))
        XCTAssertEqual(BeamTravel.millimeters(originZMM: 5_000, direction: diagonal, room: room), 5_000 * sqrt(2), accuracy: 1e-4)
        let across = BeamTravel.millimeters(originZMM: 3_000, direction: StageVec3(x: 0, y: 1, z: 0), room: room)
        XCTAssertEqual(across, hypot(room.widthMM, room.depthMM), accuracy: 1e-6)
        let up = BeamTravel.millimeters(originZMM: 1_000, direction: StageVec3(x: 0, y: 0, z: 1), room: room)
        XCTAssertEqual(up, 5_000, accuracy: 1e-6)
        let radius = BeamTravel.radiusMM(lengthMM: 4_000, angleDegrees: 60)
        XCTAssertEqual(radius, 4_000 * tan(Double.pi / 6), accuracy: 1e-4)
    }

    func testStagePointBecomesWorldMetres() {
        let room = StageRoom.default
        let centre = StageWorld.meters(stageX: 0.5, stageY: 0, heightMM: 0, room: room)
        XCTAssertEqual(centre.x, 0, accuracy: 1e-9)
        XCTAssertEqual(centre.y, 0, accuracy: 1e-9)
        XCTAssertEqual(centre.z, -4, accuracy: 1e-9)
        let corner = StageWorld.meters(stageX: 0, stageY: 1, heightMM: 6_000, room: room)
        XCTAssertEqual(corner.x, -6, accuracy: 1e-9)
        XCTAssertEqual(corner.y, 6, accuracy: 1e-9)
        XCTAssertEqual(corner.z, 4, accuracy: 1e-9)
        let downstage = StageVec3(x: 0, y: 1, z: 0)
        let world = StageWorld.worldDirection(downstage)
        XCTAssertEqual(world.y, 0, accuracy: 1e-12)
        XCTAssertEqual(world.z, 1, accuracy: 1e-12)
    }

    func testSetAndCameras() {
        let room = StageRoom.default
        let set = StageSetLayout.make(room)
        XCTAssertGreaterThan(set.trussCenter.y, set.deckCenter.y + set.deckSize.y / 2)
        XCTAssertGreaterThan(set.audienceCenter.z, set.deckCenter.z)
        XCTAssertEqual(set.trussLength, set.deckSize.x, accuracy: 1e-9)
        XCTAssertGreaterThan(set.deckSize.y, 0)

        let front = StageCameras.pose(.front, room: room)
        let top = StageCameras.pose(.top, room: room)
        let foh = StageCameras.pose(.foh, room: room)
        XCTAssertGreaterThan(top.eye.y, front.eye.y)
        XCTAssertGreaterThan(foh.eye.z, front.eye.z)
        XCTAssertGreaterThan(front.eye.z, set.deckCenter.z)
        XCTAssertEqual(top.up.z, -1, accuracy: 1e-12)
    }

    func testCameraRigOrbitsPansAndZooms() {
        let pose = StageCameraPose(
            eye: StageVec3(x: 0, y: 2, z: 10),
            target: StageVec3(x: 0, y: 2, z: 0),
            up: StageVec3(x: 0, y: 1, z: 0)
        )
        let yawed = StageCameraRig.orbit(pose, yawDegrees: 90, pitchDegrees: 0)
        XCTAssertEqual(yawed.eye.x, 10, accuracy: 1e-6)
        XCTAssertEqual(yawed.eye.z, 0, accuracy: 1e-6)
        XCTAssertEqual(yawed.target.y, 2, accuracy: 1e-9)

        let raised = StageCameraRig.orbit(pose, yawDegrees: 0, pitchDegrees: 90)
        XCTAssertGreaterThan(raised.eye.y, 11)
        XCTAssertLessThan(abs(raised.eye.z), 0.3)

        let panned = StageCameraRig.pan(pose, rightMeters: 2, upMeters: -0.5)
        XCTAssertEqual(panned.eye.x, 2, accuracy: 1e-9)
        XCTAssertEqual(panned.target.x, 2, accuracy: 1e-9)
        XCTAssertEqual(panned.eye.y, 1.5, accuracy: 1e-9)

        let closer = StageCameraRig.zoom(pose, factor: 0.5)
        XCTAssertEqual(closer.eye.z, 5, accuracy: 1e-9)
        XCTAssertEqual(closer.target.z, 0, accuracy: 1e-9)

        let looked = StageCameraRig.lookingPose(
            eye: StageVec3(x: 0, y: 5, z: 8),
            forward: StageVec3(x: 0, y: -0.5, z: -1),
            planeY: 1
        )
        XCTAssertEqual(looked.target.y, 1, accuracy: 1e-6)
        XCTAssertLessThan(looked.target.z, 8)
    }

    func testProfileReadsPhysicalRanges() {
        let type = FixtureType(
            id: "spot",
            name: "Spot",
            modes: [
                FixtureMode(id: "std", channels: [
                    ChannelDef(attribute: "pan", kind: .position, physicalFrom: -180, physicalTo: 180),
                    ChannelDef(attribute: "tilt", kind: .position, physicalFrom: -90, physicalTo: 90, invert: true),
                    ChannelDef(attribute: "zoom", kind: .beam, physicalFrom: 5, physicalTo: 50),
                    ChannelDef(attribute: "gobo1", kind: .gobo),
                ], physical: PhysicalData(beamAngleMin: 8, beamAngleMax: 36, panMax: 630, tiltMax: 270)),
            ]
        )
        let fixture = Fixture(id: "s", typeID: "spot", modeID: "std", universe: 1, address: 1, floorMount: true)
        let profile = VisualizerProfile.resolve(fixture: fixture, type: type)
        XCTAssertEqual(profile.panRange, 360, accuracy: 1e-9)
        XCTAssertEqual(profile.tiltRange, 180, accuracy: 1e-9)
        XCTAssertTrue(profile.tiltInverted)
        XCTAssertEqual(profile.narrowDegrees, 8, accuracy: 1e-9)
        XCTAssertEqual(profile.wideDegrees, 36, accuracy: 1e-9)
        XCTAssertFalse(profile.hanging)
        XCTAssertTrue(profile.usesZoom)
        XCTAssertTrue(profile.usesGobo)
        XCTAssertTrue(profile.mover)
    }

    func testBeamsUseTheFrameAndSkipParkedAndHaze() throws {
        let type = moverType()
        let spot = Fixture(id: "mh", name: "Mover", typeID: "spot", modeID: "std", universe: 1, address: 1, stageX: 0.5, stageY: 0.25, heightMM: 5_000, zMM: 5_000)
        let parked = Fixture(id: "parked", name: "Parked", typeID: "spot", modeID: "std", universe: 1, address: 40, inStorage: true)
        let hazeType = FixtureType(id: "haze", name: "Generic haze", modes: [
            FixtureMode(id: "std", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)]),
        ])
        let hazer = Fixture(id: "hz", name: "Haze", typeID: "haze", modeID: "std", universe: 1, address: 80, purpose: "haze")
        let show = Show(name: "Stage", fixtureTypes: [type, hazeType], fixtures: [spot, parked, hazer], cues: [], playbacks: [])
        let live = FixtureRender(
            id: "mh", name: "Mover", stageX: 0.5, stageY: 0.25,
            red: 0, green: 1, blue: 0.2, dimmer: 1, pan: 0.5, tilt: 0.5,
            mover: true, owner: nil, beam: BeamAim(dx: 0, dy: 0.12), zoom: 1, gobo: 0
        )
        let hazeLive = FixtureRender(
            id: "hz", name: "Haze", stageX: 0.5, stageY: 0.4,
            red: 1, green: 1, blue: 1, dimmer: 0.4, pan: 0.5, tilt: 0.5,
            mover: false, owner: nil, beam: BeamAim(dx: 0, dy: 0)
        )
        let frame = RenderedFrame(time: 1, grandMaster: 1, blackout: false, universes: [:], fixtures: [live, hazeLive])
        let beams = StageVisualizerMath.beams(show: show, frame: frame, haze: 1)
        XCTAssertEqual(beams.map { $0.id }, ["mh"])
        XCTAssertEqual(beams[0].origin.y, 5, accuracy: 1e-6)
        XCTAssertEqual(beams[0].origin.x, 0, accuracy: 1e-6)
        XCTAssertEqual(beams[0].green, 1, accuracy: 1e-9)
        XCTAssertLessThan(beams[0].direction.y, -0.9)
        XCTAssertGreaterThan(beams[0].opacity, 0.9)
        XCTAssertEqual(StageVisualizerMath.rigHaze(show: show, frame: frame) ?? -1, 0.4, accuracy: 1e-9)
        XCTAssertEqual(beams[0].angleDegrees, 42, accuracy: 1e-6)

        var stood = show
        stood.fixtures[0].floorMount = true
        let up = StageVisualizerMath.beams(show: stood, frame: frame, haze: 0)
        XCTAssertGreaterThan(up[0].direction.y, 0.9)
        XCTAssertEqual(up[0].opacity, 0.045, accuracy: 1e-9)
        XCTAssertTrue(up[0].hanging == false)
    }

    func testRenderedFrameCarriesZoomAndGobo() throws {
        var type = genericType()
        type.modes[0].channels.append(ChannelDef(attribute: "tilt", kind: .position))
        type.modes[0].channels.append(ChannelDef(attribute: "zoom", kind: .beam))
        let fixture = Fixture(id: "mh", name: "Mover", typeID: "gen", modeID: "std", universe: 1, address: 1)
        let show = Show(
            name: "Zoom",
            fixtureTypes: [type],
            fixtures: [fixture],
            cues: [
                Cue(id: "c", fadeIn: 0, fixtureValues: [
                    "mh": [
                        "dimmer": CueCell(value: 1),
                        "zoom": CueCell(value: 0.25),
                        "gobo": CueCell(value: 0.8),
                        "pan": CueCell(value: 0.5),
                        "tilt": CueCell(value: 0.5),
                    ],
                ]),
            ],
            playbacks: [
                Playback(id: "main", priority: 10, cueIDs: ["c"], moveInBlack: false, activateAtStartup: true),
            ]
        )
        let engine = try Engine(show: show)
        try engine.start()
        let frame = try XCTUnwrap(engine.rendered)
        let mh = try XCTUnwrap(frame.fixtures.first)
        XCTAssertEqual(mh.zoom, 0.25, accuracy: 0.01)
        XCTAssertEqual(mh.gobo, 0.8, accuracy: 0.01)
        let data = try JSONEncoder().encode(mh)
        let again = try JSONDecoder().decode(FixtureRender.self, from: data)
        XCTAssertEqual(again.zoom, mh.zoom, accuracy: 1e-9)
        XCTAssertEqual(again.gobo, mh.gobo, accuracy: 1e-9)
    }

    func testFloorMountRoundTripsAndOldShowsStayHung() throws {
        let old = #"{"id":"a","type":"t","mode":"m","universe":1,"address":1}"#.data(using: .utf8)!
        let decoded = try JSONDecoder().decode(Fixture.self, from: old)
        XCTAssertFalse(decoded.floorMount)
        XCTAssertFalse(decoded.inStorage)

        var fresh = Fixture(id: "a", typeID: "t", modeID: "m", universe: 1, address: 1, rotation: 90, floorMount: true)
        let data = try JSONEncoder().encode(fresh)
        let again = try JSONDecoder().decode(Fixture.self, from: data)
        XCTAssertTrue(again.floorMount)
        XCTAssertEqual(again.rotation ?? 0, 90, accuracy: 1e-9)
        fresh.floorMount = false
        let hung = try JSONSerialization.jsonObject(with: JSONEncoder().encode(fresh)) as? [String: Any]
        XCTAssertNil(hung?["floorMount"])
    }

    func testHangLabels() {
        XCTAssertEqual(StageVisualizerMath.hangLabel(yawDegrees: 0), "Downstage")
        XCTAssertEqual(StageVisualizerMath.hangLabel(yawDegrees: 90), "Stage left")
        XCTAssertEqual(StageVisualizerMath.hangLabel(yawDegrees: -90), "Stage right")
        XCTAssertEqual(StageVisualizerMath.hangLabel(yawDegrees: 180), "Upstage")
        XCTAssertEqual(StageVisualizerMath.hangLabel(yawDegrees: -180), "Upstage")
        XCTAssertEqual(StageVisualizerMath.wrapYaw(540), 180, accuracy: 1e-9)
        XCTAssertTrue(StageVisualizerMath.hangLabel(yawDegrees: 20).contains("20"))
    }

    private func moverProfile(usesZoom: Bool = true, usesGobo: Bool = false, narrow: Double = 7, wide: Double = 42) -> VisualizerProfile {
        VisualizerProfile(
            panRange: 540, tiltRange: 270, panInverted: false, tiltInverted: false,
            narrowDegrees: narrow, wideDegrees: wide, hanging: true,
            usesZoom: usesZoom, usesGobo: usesGobo, mover: true
        )
    }

    private func moverType() -> FixtureType {
        FixtureType(id: "spot", name: "Spot", modes: [
            FixtureMode(id: "std", channels: [
                ChannelDef(attribute: "dimmer", kind: .intensity),
                ChannelDef(attribute: "pan", kind: .position),
                ChannelDef(attribute: "tilt", kind: .position),
                ChannelDef(attribute: "zoom", kind: .beam),
            ], physical: PhysicalData(beamAngleMin: 7, beamAngleMax: 42, panMax: 540, tiltMax: 270)),
        ])
    }

    private func matrixGroups(_ text: String) -> [[Double]] {
        var groups: [[Double]] = []
        var current = ""
        var inside = false
        for character in text {
            if character == "{" {
                inside = true
                current = ""
            } else if character == "}" {
                inside = false
                groups.append(current.split(separator: ",").compactMap { Double($0) })
            } else if inside {
                current.append(character)
            }
        }
        return groups
    }
}
