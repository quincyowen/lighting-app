import LightEngine
#if canImport(SwiftUI)
import SwiftUI
#endif
#if canImport(AppKit)
import AppKit
#endif
#if canImport(SceneKit)
import SceneKit
import simd
#endif

#if canImport(SwiftUI)
/// Perspective stage. Parked fixtures stay in the storage strip and are not drawn.
struct StageVisualizer3DView: View {
    @EnvironmentObject private var session: ShowSession
    @State private var haze: Double = 0.55
    @State private var followRig = true
    @State private var command = StageCameraCommand.preset(.foh)
    @State private var commandID = 0

    var body: some View {
        #if canImport(SceneKit) && canImport(AppKit)
        scene
        #else
        Text("The 3D stage needs SceneKit.")
            .font(.caption)
            .foregroundStyle(ConsoleTheme.secondary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        #endif
    }

    private var hazeValue: Double {
        if followRig, let rig = StageVisualizerMath.rigHaze(show: session.show, frame: session.rendered) {
            return rig
        }
        return haze
    }

    private var rigHaze: Double? {
        StageVisualizerMath.rigHaze(show: session.show, frame: session.rendered)
    }

    #if canImport(SceneKit) && canImport(AppKit)
    private var scene: some View {
        StageSceneRepresentable(
            show: session.show,
            frame: session.rendered,
            haze: hazeValue,
            selected: session.selectedFixtureIDs,
            command: command,
            commandID: commandID,
            onSelect: { id in
                guard !session.locked else { return }
                session.toggleFixture(id, exclusive: true)
            }
        )
        .overlay(alignment: .topLeading) { hazeBar.padding(12) }
        .overlay(alignment: .bottomLeading) { inspector.padding(12) }
        .overlay(alignment: .bottomTrailing) { cameraPad.padding(12) }
        .accessibilityIdentifier(AX.stage3D)
    }

    private var hazeBar: some View {
        HStack(spacing: 10) {
            Text("Haze")
                .font(.caption.weight(.semibold))
            Slider(value: hazeBinding, in: 0...1)
                .frame(width: 140)
                .accessibilityIdentifier(AX.stageHaze)
            Text("\(Int((hazeValue * 100).rounded()))%")
                .font(.caption.monospacedDigit())
                .frame(width: 36, alignment: .trailing)
            Toggle("Follow hazer", isOn: $followRig)
                .toggleStyle(.checkbox)
                .font(.caption)
                .disabled(rigHaze == nil)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(ConsoleTheme.panel.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var hazeBinding: Binding<Double> {
        if followRig, rigHaze != nil {
            return .constant(hazeValue)
        }
        return $haze
    }

    private var cameraPad: some View {
        VStack(alignment: .trailing, spacing: 8) {
            HStack(spacing: 6) {
                cameraButton("Front", .front, AX.stageCameraFront)
                cameraButton("Top", .top, AX.stageCameraTop)
                cameraButton("FOH", .foh, AX.stageCameraFOH)
            }
            HStack(spacing: 6) {
                padButton("Orbit") { send(.orbit(yaw: -18, pitch: 0)) }
                padButton("Raise") { send(.orbit(yaw: 0, pitch: 12)) }
                padButton("Lower") { send(.orbit(yaw: 0, pitch: -12)) }
            }
            HStack(spacing: 6) {
                padButton("Pan") { send(.pan(right: -0.6, up: 0)) }
                padButton("Zoom in") { send(.zoom(0.8)) }
                padButton("Zoom out") { send(.zoom(1.25)) }
            }
            Text("Drag orbits. Right-drag pans. Scroll zooms.")
                .font(.caption2)
                .foregroundStyle(ConsoleTheme.secondary)
        }
        .padding(8)
        .background(ConsoleTheme.panel.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func cameraButton(_ title: String, _ preset: StageCameraPreset, _ identifier: String) -> some View {
        Button(title) { send(.preset(preset)) }
            .buttonStyle(.bordered)
            .font(.caption.weight(.semibold))
            .accessibilityIdentifier(identifier)
    }

    private func padButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(.bordered)
            .font(.caption2)
    }

    private func send(_ next: StageCameraCommand) {
        command = next
        commandID += 1
    }

    @ViewBuilder
    private var inspector: some View {
        if let fixture = selectedFixture {
            fixtureInspector(fixture)
        } else {
            Text(session.selectedFixtureIDs.count > 1 ? "Select one fixture to edit its hang." : "Click a fixture to set height and hang direction.")
                .font(.caption)
                .foregroundStyle(ConsoleTheme.secondary)
                .padding(8)
                .background(ConsoleTheme.panel.opacity(0.92))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    private var selectedFixture: Fixture? {
        guard session.selectedFixtureIDs.count == 1, let id = session.selectedFixtureIDs.first else { return nil }
        return session.show.fixtures.first { $0.id == id && !$0.isParked }
    }

    private func fixtureInspector(_ fixture: Fixture) -> some View {
        let room = PlotMath.room(session.show)
        let index = session.show.fixtures.firstIndex(where: { $0.id == fixture.id }) ?? 0
        let pose = VenueMath.millimeters(fixture, room: room, index: index, count: session.show.fixtures.count)
        return VStack(alignment: .leading, spacing: 8) {
            Text(fixture.name)
                .font(.caption.weight(.semibold))
            HStack(spacing: 8) {
                Text("Height")
                    .font(.caption)
                    .frame(width: 72, alignment: .leading)
                Slider(
                    value: Binding(
                        get: { pose.zMM },
                        set: { session.setFixtureHeight(fixture.id, millimeters: $0) }
                    ),
                    in: 0...max(room.heightMM, 1)
                )
                .disabled(session.locked)
                .frame(width: 150)
                Text(String(format: "%.2f m", pose.zMM / 1000))
                    .font(.caption.monospacedDigit())
                    .frame(width: 52, alignment: .trailing)
            }
            HStack(spacing: 8) {
                Text("Hang")
                    .font(.caption)
                    .frame(width: 72, alignment: .leading)
                Slider(
                    value: Binding(
                        get: { StageVisualizerMath.wrapYaw(pose.yaw) },
                        set: { session.setFixtureHang(fixture.id, yawDegrees: $0, floorMount: fixture.floorMount) }
                    ),
                    in: -180...180
                )
                .disabled(session.locked)
                .frame(width: 150)
                Text(StageVisualizerMath.hangLabel(yawDegrees: pose.yaw))
                    .font(.caption)
                    .frame(width: 120, alignment: .leading)
            }
            Picker("Mount", selection: Binding(
                get: { fixture.floorMount },
                set: { session.setFixtureHang(fixture.id, yawDegrees: pose.yaw, floorMount: $0) }
            )) {
                Text("Truss").tag(false)
                Text("Floor").tag(true)
            }
            .pickerStyle(.segmented)
            .disabled(session.locked)
            .frame(width: 220)
            .accessibilityIdentifier(AX.stageMount)
        }
        .padding(10)
        .background(ConsoleTheme.panel.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .accessibilityIdentifier(AX.stageHang)
    }
    #endif
}

private enum StageCameraCommand: Equatable {
    case preset(StageCameraPreset)
    case orbit(yaw: Double, pitch: Double)
    case pan(right: Double, up: Double)
    case zoom(Double)
}
#endif

#if canImport(SceneKit) && canImport(AppKit) && canImport(SwiftUI)
private struct StageSceneRepresentable: NSViewRepresentable {
    var show: Show
    var frame: RenderedFrame
    var haze: Double
    var selected: Set<String>
    var command: StageCameraCommand
    var commandID: Int
    var onSelect: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> StageClickView {
        let view = StageClickView()
        let scene = context.coordinator.scene
        scene.rootNode.addChildNode(context.coordinator.cameraNode)
        view.scene = scene
        view.pointOfView = context.coordinator.cameraNode
        view.allowsCameraControl = true
        view.antialiasingMode = .multisampling4X
        view.backgroundColor = NSColor(calibratedRed: 0.05, green: 0.06, blue: 0.08, alpha: 1)
        context.coordinator.onSelect = onSelect
        view.onClick = { point in
            context.coordinator.select(at: point, in: view)
        }
        context.coordinator.apply(.preset(.foh), show: show, animated: false)
        context.coordinator.sync(show: show, frame: frame, haze: haze, selected: selected)
        context.coordinator.commandID = commandID
        return view
    }

    func updateNSView(_ view: StageClickView, context: Context) {
        context.coordinator.onSelect = onSelect
        if context.coordinator.commandID != commandID {
            context.coordinator.commandID = commandID
            context.coordinator.apply(command, show: show, animated: true)
        }
        context.coordinator.sync(show: show, frame: frame, haze: haze, selected: selected)
    }
}

private final class StageClickView: SCNView {
    var onClick: ((CGPoint) -> Void)?
    private var down: CGPoint?

    override func mouseDown(with event: NSEvent) {
        down = convert(event.locationInWindow, from: nil)
        super.mouseDown(with: event)
    }

    override func mouseUp(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        super.mouseUp(with: event)
        if event.buttonNumber == 0, let down, hypot(point.x - down.x, point.y - down.y) < 5 {
            onClick?(point)
        }
        self.down = nil
    }
}

private final class Coordinator: NSObject {
    let scene = SCNScene()
    let cameraNode: SCNNode = {
        let node = SCNNode()
        let camera = SCNCamera()
        camera.zNear = 0.05
        camera.zFar = 240
        camera.fieldOfView = 42
        node.camera = camera
        node.name = "stage-camera"
        return node
    }()
    var onSelect: (String) -> Void = { _ in }
    var commandID = -1
    private var roomKey: StageRoom?
    private let fixturesRoot = SCNNode()
    private let setRoot = SCNNode()

    override init() {
        super.init()
        scene.rootNode.addChildNode(setRoot)
        scene.rootNode.addChildNode(fixturesRoot)
        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.intensity = 160
        ambient.light?.color = NSColor(calibratedWhite: 0.75, alpha: 1)
        scene.rootNode.addChildNode(ambient)
        let sun = SCNNode()
        sun.light = SCNLight()
        sun.light?.type = .directional
        sun.light?.intensity = 420
        sun.simdEulerAngles = simd_float3(-0.8, 0.4, 0)
        scene.rootNode.addChildNode(sun)
    }

    func select(at point: CGPoint, in view: SCNView) {
        let hits = view.hitTest(point, options: [
            SCNHitTestOption.categoryBitMask: NSNumber(value: 1),
            SCNHitTestOption.searchMode: SCNHitTestSearchMode.closest.rawValue,
        ])
        guard let id = fixtureID(hits.first?.node) else { return }
        onSelect(id)
    }

    func apply(_ command: StageCameraCommand, show: Show, animated: Bool) {
        let room = PlotMath.room(show)
        let set = StageSetLayout.make(room)
        let planeY = set.deckSize.y + 1.1
        let next: StageCameraPose
        switch command {
        case .preset(let preset):
            next = StageCameras.pose(preset, room: room)
        case .orbit(let yaw, let pitch):
            next = StageCameraRig.orbit(livePose(planeY: planeY), yawDegrees: yaw, pitchDegrees: pitch)
        case .pan(let right, let up):
            next = StageCameraRig.pan(livePose(planeY: planeY), rightMeters: right, upMeters: up)
        case .zoom(let factor):
            next = StageCameraRig.zoom(livePose(planeY: planeY), factor: factor)
        }
        write(next, animated: animated)
    }

    func sync(show: Show, frame: RenderedFrame, haze: Double, selected: Set<String>) {
        let room = PlotMath.room(show)
        if roomKey != room {
            rebuildSet(StageSetLayout.make(room))
            roomKey = room
        }
        scene.fogColor = NSColor(calibratedWhite: 0.55, alpha: 1)
        scene.fogStartDistance = 8
        scene.fogEndDistance = CGFloat(56 - haze * 38)
        scene.fogDensityExponent = 1
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0
        fixturesRoot.childNodes.forEach { $0.removeFromParentNode() }
        for beam in StageVisualizerMath.beams(show: show, frame: frame, haze: haze) {
            fixturesRoot.addChildNode(fixtureNode(beam, selected: selected.contains(beam.id)))
        }
        SCNTransaction.commit()
    }

    private func livePose(planeY: Double) -> StageCameraPose {
        let eye = cameraNode.presentation.simdWorldPosition
        let forward = cameraNode.presentation.simdWorldFront
        return StageCameraRig.lookingPose(
            eye: StageVec3(x: Double(eye.x), y: Double(eye.y), z: Double(eye.z)),
            forward: StageVec3(x: Double(forward.x), y: Double(forward.y), z: Double(forward.z)),
            planeY: planeY
        )
    }

    private func write(_ pose: StageCameraPose, animated: Bool) {
        SCNTransaction.begin()
        SCNTransaction.animationDuration = animated ? 0.45 : 0
        cameraNode.simdPosition = simd_float3(Float(pose.eye.x), Float(pose.eye.y), Float(pose.eye.z))
        cameraNode.look(
            at: SCNVector3(Float(pose.target.x), Float(pose.target.y), Float(pose.target.z)),
            up: SCNVector3(Float(pose.up.x), Float(pose.up.y), Float(pose.up.z)),
            localFront: SCNVector3(0, 0, -1)
        )
        SCNTransaction.commit()
    }

    private func rebuildSet(_ set: StageSet) {
        setRoot.childNodes.forEach { $0.removeFromParentNode() }
        let deck = box(
            set.deckSize,
            color: NSColor(calibratedRed: 0.11, green: 0.09, blue: 0.08, alpha: 1),
            at: set.deckCenter
        )
        setRoot.addChildNode(deck)
        let lip = SCNNode(geometry: SCNBox(
            width: CGFloat(set.deckSize.x),
            height: CGFloat(0.04),
            length: CGFloat(0.08),
            chamferRadius: 0
        ))
        lip.geometry?.firstMaterial?.diffuse.contents = NSColor(calibratedWhite: 0.45, alpha: 1)
        lip.simdPosition = simd_float3(
            Float(set.deckCenter.x),
            Float(set.deckCenter.y + set.deckSize.y / 2),
            Float(set.deckCenter.z + set.deckSize.z / 2)
        )
        setRoot.addChildNode(lip)
        setRoot.addChildNode(truss(set))
        let floor = box(
            set.audienceSize,
            color: NSColor(calibratedRed: 0.07, green: 0.08, blue: 0.1, alpha: 1),
            at: set.audienceCenter
        )
        setRoot.addChildNode(floor)
    }

    private func truss(_ set: StageSet) -> SCNNode {
        let root = SCNNode()
        let metal = NSColor(calibratedRed: 0.62, green: 0.64, blue: 0.68, alpha: 1)
        func chord(y: Double) -> SCNNode {
            let node = SCNNode(geometry: SCNBox(
                width: CGFloat(set.trussLength),
                height: CGFloat(set.trussThickness * 0.45),
                length: CGFloat(set.trussThickness),
                chamferRadius: 0.01
            ))
            node.geometry?.firstMaterial?.diffuse.contents = metal
            node.simdPosition = simd_float3(Float(set.trussCenter.x), Float(y), Float(set.trussCenter.z))
            return node
        }
        root.addChildNode(chord(y: set.trussCenter.y))
        root.addChildNode(chord(y: set.trussCenter.y - 0.32))
        let span = set.trussLength
        var x = -span / 2
        while x <= span / 2 + 0.01 {
            let post = SCNNode(geometry: SCNBox(width: 0.035, height: 0.32, length: 0.035, chamferRadius: 0))
            post.geometry?.firstMaterial?.diffuse.contents = metal
            post.simdPosition = simd_float3(Float(set.trussCenter.x + x), Float(set.trussCenter.y - 0.16), Float(set.trussCenter.z))
            root.addChildNode(post)
            x += 0.7
        }
        return root
    }

    private func box(_ size: StageVec3, color: NSColor, at center: StageVec3) -> SCNNode {
        let node = SCNNode(geometry: SCNBox(
            width: CGFloat(size.x),
            height: CGFloat(size.y),
            length: CGFloat(size.z),
            chamferRadius: 0.02
        ))
        node.geometry?.firstMaterial?.diffuse.contents = color
        node.simdPosition = simd_float3(Float(center.x), Float(center.y), Float(center.z))
        return node
    }

    private func fixtureNode(_ beam: VisualizerBeam, selected: Bool) -> SCNNode {
        let root = SCNNode()
        root.name = "fixture:\(beam.id)"
        root.simdPosition = simd_float3(Float(beam.origin.x), Float(beam.origin.y), Float(beam.origin.z))

        let rig = SCNNode()
        rig.simdEulerAngles = simd_float3(0, Float(-beam.hangYawDegrees * .pi / 180), 0)
        let body = SCNNode(geometry: SCNCylinder(radius: 0.07, height: 0.12))
        body.categoryBitMask = 1
        body.geometry?.firstMaterial = lampMaterial(beam, selected: selected)
        rig.addChildNode(body)
        let nose = SCNNode(geometry: SCNBox(width: 0.04, height: 0.04, length: 0.16, chamferRadius: 0.01))
        nose.categoryBitMask = 1
        nose.geometry?.firstMaterial = lampMaterial(beam, selected: selected)
        nose.simdPosition = simd_float3(0, 0.02, 0.1)
        rig.addChildNode(nose)
        let yoke = SCNNode(geometry: SCNBox(width: 0.2, height: 0.03, length: 0.04, chamferRadius: 0))
        yoke.simdEulerAngles = simd_float3(0, Float(beam.panDegrees * .pi / 180), 0)
        yoke.simdPosition = simd_float3(0, beam.hanging ? -0.08 : 0.08, 0)
        yoke.geometry?.firstMaterial?.diffuse.contents = NSColor(calibratedWhite: 0.75, alpha: 1)
        rig.addChildNode(yoke)
        root.addChildNode(rig)

        let head = SCNNode()
        head.name = "fixture:\(beam.id)"
        root.addChildNode(head)
        let direction = beam.direction
        let up = abs(direction.y) > 0.92 ? SCNVector3(0, 0, -1) : SCNVector3(0, 1, 0)
        head.look(
            at: SCNVector3(
                Float(beam.origin.x + direction.x),
                Float(beam.origin.y + direction.y),
                Float(beam.origin.z + direction.z)
            ),
            up: up,
            localFront: SCNVector3(0, -1, 0)
        )
        let barrel = SCNNode(geometry: SCNCylinder(radius: 0.055, height: 0.14))
        barrel.simdPosition = simd_float3(0, -0.08, 0)
        barrel.categoryBitMask = 1
        barrel.geometry?.firstMaterial = lampMaterial(beam, selected: selected)
        head.addChildNode(barrel)

        if beam.opacity > 0.02, beam.lengthMeters > 0.05 {
            let fullRadius = beam.radiusMeters
            let coreRadius = Double(BeamTravel.radiusMM(lengthMM: beam.lengthMeters * 1000, angleDegrees: beam.coreAngleDegrees)) / 1000
            head.addChildNode(cone(length: beam.lengthMeters, radius: fullRadius, beam: beam, alpha: beam.opacity * 0.34 * max(0.25, beam.softness)))
            head.addChildNode(cone(length: beam.lengthMeters * 0.96, radius: fullRadius * 0.72, beam: beam, alpha: beam.opacity * 0.62))
            head.addChildNode(cone(length: beam.lengthMeters * 0.92, radius: max(0.01, coreRadius), beam: beam, alpha: min(0.95, beam.opacity)))
            let spotNode = SCNNode()
            spotNode.simdEulerAngles = simd_float3(-Float.pi / 2, 0, 0)
            let spot = SCNLight()
            spot.type = .spot
            spot.color = NSColor(calibratedRed: CGFloat(beam.red), green: CGFloat(beam.green), blue: CGFloat(beam.blue), alpha: 1)
            spot.intensity = CGFloat(beam.opacity * 800)
            spot.spotInnerAngle = CGFloat(beam.coreAngleDegrees)
            spot.spotOuterAngle = CGFloat(max(beam.coreAngleDegrees + 1, beam.angleDegrees))
            spot.attenuationEndDistance = CGFloat(max(beam.lengthMeters, 0.4))
            spot.castsShadow = false
            spotNode.light = spot
            head.addChildNode(spotNode)
        }

        let text = SCNText(string: beam.name, extrusionDepth: 0.01)
        text.font = NSFont.systemFont(ofSize: 1)
        text.flatness = 0.4
        text.firstMaterial?.diffuse.contents = NSColor.white
        let label = SCNNode(geometry: text)
        label.simdScale = simd_float3(0.055, 0.055, 0.055)
        label.simdPosition = simd_float3(-0.08, 0.18, 0)
        label.constraints = [SCNBillboardConstraint()]
        label.categoryBitMask = 1
        root.addChildNode(label)
        return root
    }

    private func cone(length: Double, radius: Double, beam: VisualizerBeam, alpha: Double) -> SCNNode {
        let geometry = SCNCone(topRadius: 0, bottomRadius: CGFloat(max(0.005, radius)), height: CGFloat(length))
        let node = SCNNode(geometry: geometry)
        node.simdPosition = simd_float3(0, Float(-length / 2), 0)
        node.categoryBitMask = 2
        node.renderingOrder = 20
        let material = SCNMaterial()
        material.lightingModel = .constant
        material.blendMode = .add
        material.isDoubleSided = true
        material.writesToDepthBuffer = false
        let color = NSColor(
            calibratedRed: CGFloat(beam.red),
            green: CGFloat(beam.green),
            blue: CGFloat(beam.blue),
            alpha: CGFloat(min(1, max(0, alpha)))
        )
        material.diffuse.contents = color
        material.emission.contents = NSColor(calibratedRed: CGFloat(beam.red), green: CGFloat(beam.green), blue: CGFloat(beam.blue), alpha: 1)
        material.transparency = CGFloat(min(1, max(0.04, alpha)))
        geometry.materials = [material]
        return node
    }

    private func lampMaterial(_ beam: VisualizerBeam, selected: Bool) -> SCNMaterial {
        let material = SCNMaterial()
        let gain = max(0.22, beam.dimmer)
        material.diffuse.contents = NSColor(
            calibratedRed: CGFloat(beam.red * gain),
            green: CGFloat(beam.green * gain),
            blue: CGFloat(beam.blue * gain),
            alpha: 1
        )
        material.emission.contents = NSColor(
            calibratedRed: CGFloat(beam.red),
            green: CGFloat(beam.green),
            blue: CGFloat(beam.blue),
            alpha: CGFloat(selected ? 0.9 : beam.dimmer * 0.45)
        )
        if selected {
            material.multiply.contents = NSColor.white
        }
        return material
    }

    private func fixtureID(_ node: SCNNode?) -> String? {
        var current = node
        while let node = current {
            if let name = node.name, name.hasPrefix("fixture:") {
                return String(name.dropFirst("fixture:".count))
            }
            current = node.parent
        }
        return nil
    }
}
#endif
