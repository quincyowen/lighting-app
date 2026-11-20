import AppKit
import SceneKit
import SwiftUI
import LightEngine

struct PlotStudio: View {
    @EnvironmentObject private var session: ShowSession
    @State private var topView = true
    @State private var draggingHandle: String?

    private var marks: [PlotMark] { PlotMath.marks(session.show) }
    private var room: StageRoom { PlotMath.room(session.show) }

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                Picker("View", selection: $topView) {
                    Text("Top").tag(true)
                    Text("Front").tag(false)
                }
                .pickerStyle(.segmented)
                plot
                Text("Labels follow the patch. Changing an address or a purpose updates this plot.")
                    .font(.caption2)
                    .foregroundStyle(ConsoleTheme.secondary)
                schedule
                HStack {
                    Button("PDF plot and schedule") { exportPDF() }
                    Button("Add pipe") { addPipe() }
                }
                .buttonStyle(ConsoleChipStyle(selected: false))
                roomControls
                purposeField
            }
            .padding(12)
            .frame(maxWidth: .infinity)
            StageBuildView()
                .frame(width: 420)
        }
        .background(ConsoleTheme.panel)
    }

    private var plot: some View {
        GeometryReader { geo in
            let rect = CGRect(origin: .zero, size: geo.size).insetBy(dx: 16, dy: 16)
            Canvas { context, size in
                let rect = CGRect(origin: .zero, size: size).insetBy(dx: 16, dy: 16)
                context.stroke(Path(rect), with: .color(.white.opacity(0.35)), lineWidth: 1)
                for mark in marks {
                    let point = plotPoint(mark, in: rect)
                    let symbol = CGRect(x: point.x - 8, y: point.y - 5, width: 16, height: 10)
                    let look = session.looks[mark.id]
                    let dimmer = look?.dimmer ?? 0.25
                    context.fill(Path(symbol), with: .color(Color(
                        red: (look?.red ?? 1) * dimmer,
                        green: (look?.green ?? 0.6) * dimmer,
                        blue: (look?.blue ?? 0.2) * dimmer
                    )))
                    context.stroke(Path(symbol), with: .color(.white), lineWidth: 1)
                    if let look, abs(look.pan - 0.5) > 0.02 || abs(look.tilt - 0.5) > 0.02 {
                        var aim = Path()
                        aim.move(to: point)
                        let reach: CGFloat = 18
                        aim.addLine(to: CGPoint(
                            x: point.x + CGFloat(look.pan - 0.5) * reach * 2,
                            y: point.y + CGFloat(0.5 - look.tilt) * reach
                        ))
                        context.stroke(aim, with: .color(.cyan), lineWidth: 1)
                    }
                    context.draw(Text(mark.label).font(.system(size: 8)), at: CGPoint(x: point.x, y: point.y + 14))
                }
                if let effect = session.spatialEffect, effect.kind.usesVenue {
                    let origin = effectOrigin(effect)
                    let end = SpatialMath.arrowEnd(
                        origin: SpatialMath.Point(origin),
                        angleDegrees: effect.angle,
                        elevationDegrees: effect.elevation,
                        length: room.widthMM * 0.18
                    )
                    var arrow = Path()
                    arrow.move(to: plotPoint(origin, in: rect))
                    arrow.addLine(to: plotPoint(VenuePose(xMM: end.x, yMM: end.y, zMM: end.z), in: rect))
                    context.stroke(arrow, with: .color(.yellow), lineWidth: 2)
                }
            }
            .gesture(plotDrag(in: rect))
        }
        .frame(height: 220)
        .background(Color.black.opacity(0.25))
    }

    private func plotDrag(in rect: CGRect) -> some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged { value in
                guard let effect = session.spatialEffect, effect.kind.usesVenue else { return }
                if draggingHandle == nil {
                    let origin = plotPoint(effectOrigin(effect), in: rect)
                    let endPoint = arrowPoint(effect, in: rect)
                    if hypot(value.startLocation.x - origin.x, value.startLocation.y - origin.y) < 18 {
                        draggingHandle = "origin"
                    } else if hypot(value.startLocation.x - endPoint.x, value.startLocation.y - endPoint.y) < 18 {
                        draggingHandle = "arrow"
                    } else {
                        draggingHandle = ""
                    }
                }
                let spot = venuePoint(value.location, in: rect)
                if draggingHandle == "origin" {
                    session.updateSpatialEffect { effect in
                        effect.originXMM = spot.xMM
                        if topView { effect.originYMM = spot.yMM } else { effect.originZMM = spot.zMM }
                    }
                } else if draggingHandle == "arrow" {
                    session.updateSpatialEffect { effect in
                        let origin = effectOrigin(effect)
                        if topView {
                            effect.angle = atan2(spot.yMM - origin.yMM, spot.xMM - origin.xMM) * 180 / .pi
                        } else {
                            effect.elevation = atan2(spot.zMM - origin.zMM, spot.xMM - origin.xMM) * 180 / .pi
                        }
                    }
                }
            }
            .onEnded { _ in draggingHandle = nil }
    }

    private func effectOrigin(_ effect: CueEffect) -> VenuePose {
        VenuePose(
            xMM: effect.originXMM ?? room.widthMM * 0.5,
            yMM: effect.originYMM ?? room.depthMM * 0.5,
            zMM: effect.originZMM ?? room.heightMM * 0.5
        )
    }

    private func arrowPoint(_ effect: CueEffect, in rect: CGRect) -> CGPoint {
        let origin = effectOrigin(effect)
        let end = SpatialMath.arrowEnd(
            origin: SpatialMath.Point(origin),
            angleDegrees: effect.angle,
            elevationDegrees: effect.elevation,
            length: room.widthMM * 0.18
        )
        return plotPoint(VenuePose(xMM: end.x, yMM: end.y, zMM: end.z), in: rect)
    }

    private func venuePoint(_ point: CGPoint, in rect: CGRect) -> VenuePose {
        let x = min(room.widthMM, max(0, (point.x - rect.minX) / max(rect.width, 1) * room.widthMM))
        if topView {
            let y = min(room.depthMM, max(0, (point.y - rect.minY) / max(rect.height, 1) * room.depthMM))
            return VenuePose(xMM: x, yMM: y, zMM: session.spatialEffect?.originZMM ?? room.heightMM * 0.5)
        }
        let z = min(room.heightMM, max(0, (rect.maxY - point.y) / max(rect.height, 1) * room.heightMM))
        return VenuePose(xMM: x, yMM: session.spatialEffect?.originYMM ?? room.depthMM * 0.5, zMM: z)
    }

    private func plotPoint(_ pose: VenuePose, in rect: CGRect) -> CGPoint {
        let x = rect.minX + rect.width * pose.xMM / room.widthMM
        if topView {
            return CGPoint(x: x, y: rect.minY + rect.height * pose.yMM / room.depthMM)
        }
        return CGPoint(x: x, y: rect.maxY - rect.height * pose.zMM / room.heightMM)
    }

    private var schedule: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Instrument schedule").font(.caption.weight(.bold))
            ForEach(PlotMath.schedule(session.show)) { row in
                Text("\(row.purpose.isEmpty ? row.name : row.purpose)  \(row.mode)  U\(row.universe).\(row.address)  \(row.channels) ch")
                    .font(.caption2)
            }
        }
    }

    private var roomControls: some View {
        HStack {
            Stepper("W \(Int(room.widthMM / 1000)) m", value: roomBinding(\.widthMM), in: 2000...40000, step: 500)
            Stepper("D \(Int(room.depthMM / 1000)) m", value: roomBinding(\.depthMM), in: 2000...40000, step: 500)
            Stepper("H \(Int(room.heightMM / 1000)) m", value: roomBinding(\.heightMM), in: 2000...20000, step: 500)
        }
    }

    private var purposeField: some View {
        TextField("Purpose", text: purposeBinding)
            .textFieldStyle(.roundedBorder)
    }

    private func plotPoint(_ mark: PlotMark, in rect: CGRect) -> CGPoint {
        let x = rect.minX + rect.width * mark.topX / room.widthMM
        if topView {
            let y = rect.minY + rect.height * mark.topY / room.depthMM
            return CGPoint(x: x, y: y)
        }
        let z = rect.maxY - rect.height * mark.frontZ / room.heightMM
        return CGPoint(x: x, y: z)
    }

    private func roomBinding(_ key: WritableKeyPath<StageRoom, Double>) -> Binding<Double> {
        Binding(
            get: { room[keyPath: key] },
            set: { value in
                session.edit { show in
                    var scene = show.scene ?? StageScene()
                    var next = scene.room ?? .default
                    next[keyPath: key] = value
                    scene.room = next
                    show.scene = scene
                }
            }
        )
    }

    private var purposeBinding: Binding<String> {
        Binding(
            get: {
                guard let id = session.selectedFixtureIDs.first else { return "" }
                return session.show.fixtures.first { $0.id == id }?.purpose ?? ""
            },
            set: { value in
                guard let id = session.selectedFixtureIDs.first else { return }
                session.updateFixture(id) { $0.purpose = value }
            }
        )
    }

    private func addPipe() {
        session.edit { show in
            var scene = show.scene ?? StageScene()
            var pipes = scene.pipes ?? []
            let id = "pipe-\(pipes.count + 1)"
            pipes.append(StagePipe(id: id, name: "Pipe \(pipes.count + 1)", xMM: 0, yMM: room.depthMM * 0.25, zMM: room.heightMM * 0.8, lengthMM: room.widthMM, kind: "pipe"))
            scene.pipes = pipes
            show.scene = scene
        }
    }

    private func exportPDF() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "plot.pdf"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        try? PlotMath.pdf(show: session.show).write(to: url)
        session.status = "Wrote \(url.lastPathComponent)"
    }
}

struct StageBuildView: View {
    @EnvironmentObject private var session: ShowSession

    var body: some View {
        StageSceneView(
            show: session.show,
            looks: session.looks,
            effect: session.spatialEffect,
            onOrigin: { x, y, z in
                session.updateSpatialEffect {
                    $0.originXMM = x
                    $0.originYMM = y
                    $0.originZMM = z
                }
            },
            onAngle: { angle in
                session.updateSpatialEffect { $0.angle = angle }
            }
        )
        .overlay(alignment: .topLeading) {
            Text("Drag the yellow dot to move the effect. The arrow sets its direction. Output, including a visualizer, follows Preview or a running cue.")
                .font(.caption2)
                .padding(6)
        }
    }
}

struct StageSceneView: NSViewRepresentable {
    var show: Show
    var looks: [String: FixtureLook]
    var effect: CueEffect?
    var onOrigin: (Double, Double, Double) -> Void
    var onAngle: (Double) -> Void

    func makeNSView(context: Context) -> SpatialStageView {
        let view = SpatialStageView()
        view.allowsCameraControl = true
        view.backgroundColor = NSColor(calibratedWhite: 0.08, alpha: 1)
        view.autoenablesDefaultLighting = true
        return view
    }

    func updateNSView(_ view: SpatialStageView, context: Context) {
        view.onOrigin = onOrigin
        view.onAngle = onAngle
        view.scene = StageSceneBuilder.scene(show, looks: looks, effect: effect)
    }
}

final class SpatialStageView: SCNView {
    var onOrigin: ((Double, Double, Double) -> Void)?
    var onAngle: ((Double) -> Void)?
    private var drag: String?

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        let hits = hitTest(point, options: nil)
        drag = hits.first { $0.node.name == "spatial-origin" || $0.node.name == "spatial-arrow" }?.node.name
        if drag == nil { super.mouseDown(with: event) }
    }

    override func mouseDragged(with event: NSEvent) {
        guard let drag, let venue = pointOnPlane(convert(event.locationInWindow, from: nil)) else {
            super.mouseDragged(with: event)
            return
        }
        if drag == "spatial-origin" {
            let height = event.modifierFlags.contains(.shift) ? venue.z : (origin()?.z ?? venue.z)
            onOrigin?(venue.x, venue.y, height)
        } else if let origin = origin() {
            onAngle?(atan2(venue.y - origin.y, venue.x - origin.x) * 180 / .pi)
        }
    }

    override func mouseUp(with event: NSEvent) {
        if drag == nil { super.mouseUp(with: event) }
        drag = nil
    }

    private func origin() -> SpatialMath.Point? {
        guard let node = scene?.rootNode.childNode(withName: "spatial-origin", recursively: true) else { return nil }
        return SpatialMath.Point(x: Double(node.position.x) * 1000, y: Double(node.position.z) * 1000, z: Double(node.position.y) * 1000)
    }

    private func pointOnPlane(_ point: CGPoint) -> SpatialMath.Point? {
        let near = unprojectPoint(SCNVector3(point.x, point.y, 0))
        let far = unprojectPoint(SCNVector3(point.x, point.y, 1))
        let plane = CGFloat(origin()?.z ?? 0) / 1000
        let dy = far.y - near.y
        guard abs(dy) > 0.000_1 else { return nil }
        let t = (plane - near.y) / dy
        let x = near.x + (far.x - near.x) * t
        let z = near.z + (far.z - near.z) * t
        return SpatialMath.Point(x: Double(x) * 1000, y: Double(z) * 1000, z: Double(plane) * 1000)
    }
}

enum StageSceneBuilder {
    static func scene(_ show: Show, looks: [String: FixtureLook] = [:], effect: CueEffect? = nil) -> SCNScene {
        let scene = SCNScene()
        let room = PlotMath.room(show)
        let floor = SCNBox(width: CGFloat(room.widthMM / 1000), height: 0.05, length: CGFloat(room.depthMM / 1000), chamferRadius: 0)
        let floorNode = SCNNode(geometry: floor)
        floorNode.position = SCNVector3(room.widthMM / 2000, 0, room.depthMM / 2000)
        floorNode.geometry?.firstMaterial?.diffuse.contents = NSColor.darkGray
        scene.rootNode.addChildNode(floorNode)
        for pipe in show.scene?.pipes ?? [] {
            let bar = SCNCylinder(radius: 0.04, height: CGFloat(pipe.lengthMM / 1000))
            let node = SCNNode(geometry: bar)
            node.eulerAngles.z = .pi / 2
            node.position = SCNVector3(pipe.xMM / 1000 + pipe.lengthMM / 2000, pipe.zMM / 1000, pipe.yMM / 1000)
            node.geometry?.firstMaterial?.diffuse.contents = NSColor.lightGray
            scene.rootNode.addChildNode(node)
        }
        for reference in show.scene?.references ?? [] where reference.kind == "truss" {
            let bar = SCNCylinder(radius: 0.05, height: 2)
            let node = SCNNode(geometry: bar)
            node.position = SCNVector3(reference.x / 1000, reference.z / 1000, reference.y / 1000)
            scene.rootNode.addChildNode(node)
        }
        for focus in show.scene?.focusPoints ?? [] {
            let dot = SCNSphere(radius: 0.08)
            let node = SCNNode(geometry: dot)
            node.position = SCNVector3(focus.x / 1000, focus.z / 1000, focus.y / 1000)
            node.geometry?.firstMaterial?.diffuse.contents = NSColor.systemYellow
            scene.rootNode.addChildNode(node)
        }
        for mark in PlotMath.marks(show) {
            let fixture = show.fixtures.first { $0.id == mark.id }
            let type = show.fixtureTypes.first { $0.id == fixture?.typeID }
            let node = SCNNode(geometry: geometry(type, symbol: mark.symbol))
            node.position = SCNVector3(mark.topX / 1000, mark.frontZ / 1000, mark.topY / 1000)
            node.eulerAngles.x = CGFloat(mark.pitch) * .pi / 180
            node.eulerAngles.y = CGFloat(mark.rotation) * .pi / 180
            node.eulerAngles.z = CGFloat(mark.roll) * .pi / 180
            if let fixture = show.fixtures.first(where: { $0.id == mark.id }) {
                let mode = type?.modes.first { $0.id == fixture.modeID }
                let cells = mode?.beams?.cells ?? []
                if cells.count > 1 {
                    for cell in VenueMath.cellPoses(fixture, cells: cells, room: room, symbolWidthMM: mark.symbol.widthMM) {
                        let dot = SCNSphere(radius: 0.04)
                        let child = SCNNode(geometry: dot)
                        child.position = SCNVector3(cell.xMM / 1000, cell.zMM / 1000, cell.yMM / 1000)
                        child.geometry?.firstMaterial?.diffuse.contents = NSColor.systemTeal
                        scene.rootNode.addChildNode(child)
                    }
                }
            }
            let look = looks[mark.id]
            let dimmer = CGFloat(look?.dimmer ?? 0.35)
            node.geometry?.firstMaterial?.diffuse.contents = NSColor(
                calibratedRed: CGFloat(look?.red ?? 1) * dimmer,
                green: CGFloat(look?.green ?? 0.55) * dimmer,
                blue: CGFloat(look?.blue ?? 0.15) * dimmer,
                alpha: 1
            )
            scene.rootNode.addChildNode(node)
        }
        if let effect, effect.kind.usesVenue {
            let room = PlotMath.room(show)
            let origin = SpatialMath.Point(
                x: effect.originXMM ?? room.widthMM * 0.5,
                y: effect.originYMM ?? room.depthMM * 0.5,
                z: effect.originZMM ?? room.heightMM * 0.5
            )
            let end = SpatialMath.arrowEnd(origin: origin, angleDegrees: effect.angle, elevationDegrees: effect.elevation, length: room.widthMM * 0.18)
            for step in 0...6 {
                let t = Double(step) / 6
                let sphere = SCNSphere(radius: step == 0 || step == 6 ? 0.12 : 0.035)
                let node = SCNNode(geometry: sphere)
                node.position = SCNVector3(
                    (origin.x + (end.x - origin.x) * t) / 1000,
                    (origin.z + (end.z - origin.z) * t) / 1000,
                    (origin.y + (end.y - origin.y) * t) / 1000
                )
                node.name = step == 0 ? "spatial-origin" : (step == 6 ? "spatial-arrow" : nil)
                node.geometry?.firstMaterial?.diffuse.contents = NSColor.systemYellow
                scene.rootNode.addChildNode(node)
            }
        }
        let camera = SCNNode()
        camera.camera = SCNCamera()
        camera.position = SCNVector3(room.widthMM / 2000, room.heightMM / 1000, room.depthMM / 400)
        camera.look(at: SCNVector3(room.widthMM / 2000, 1, room.depthMM / 2000))
        scene.rootNode.addChildNode(camera)
        return scene
    }

    private static func geometry(_ type: FixtureType?, symbol: PlotSymbol) -> SCNGeometry {
        if let data = type?.gdtfPackage?.files.first(where: { $0.name.lowercased().hasSuffix(".3ds") })?.data {
            let vertices = MeshImport.vertices3DS(data)
            if let mesh = meshGeometry(vertices) { return mesh }
        }
        if let data = type?.gdtfPackage?.files.first(where: { $0.name.lowercased().hasSuffix(".gltf") })?.data {
            let vertices = MeshImport.verticesGLTF(data)
            if let mesh = meshGeometry(vertices) { return mesh }
        }
        return SCNBox(
            width: CGFloat(symbol.widthMM / 1000),
            height: CGFloat(symbol.heightMM / 1000),
            length: CGFloat(symbol.depthMM / 1000),
            chamferRadius: 0
        )
    }

    private static func meshGeometry(_ vertices: [SIMD3<Float>]) -> SCNGeometry? {
        guard vertices.count >= 3 else { return nil }
        let source = SCNGeometrySource(vertices: vertices.map { SCNVector3($0) })
        var indices: [UInt32] = []
        for index in stride(from: 0, to: vertices.count - 2, by: 3) {
            indices.append(UInt32(index))
            indices.append(UInt32(index + 1))
            indices.append(UInt32(index + 2))
        }
        let element = SCNGeometryElement(indices: indices, primitiveType: .triangles)
        return SCNGeometry(sources: [source], elements: [element])
    }
}
