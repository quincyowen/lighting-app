import AppKit
import SceneKit
import SwiftUI
import LightEngine

struct PlotStudio: View {
    @EnvironmentObject private var session: ShowSession
    @State private var topView = true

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
            Canvas { context, size in
                let rect = CGRect(origin: .zero, size: size).insetBy(dx: 16, dy: 16)
                context.stroke(Path(rect), with: .color(.white.opacity(0.35)), lineWidth: 1)
                for mark in marks {
                    let point = plotPoint(mark, in: rect)
                    let symbol = CGRect(x: point.x - 8, y: point.y - 5, width: 16, height: 10)
                    context.stroke(Path(symbol), with: .color(.white), lineWidth: 1)
                    context.draw(Text(mark.label).font(.system(size: 8)), at: CGPoint(x: point.x, y: point.y + 14))
                }
            }
        }
        .frame(height: 220)
        .background(Color.black.opacity(0.25))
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
        StageSceneView(show: session.show)
            .overlay(alignment: .topLeading) {
                Text("3D stage. Beams stay with Art-Net or sACN, not in this view.")
                    .font(.caption2)
                    .padding(6)
            }
    }
}

struct StageSceneView: NSViewRepresentable {
    var show: Show

    func makeNSView(context: Context) -> SCNView {
        let view = SCNView()
        view.allowsCameraControl = true
        view.backgroundColor = NSColor(calibratedWhite: 0.08, alpha: 1)
        view.autoenablesDefaultLighting = true
        return view
    }

    func updateNSView(_ view: SCNView, context: Context) {
        view.scene = StageSceneBuilder.scene(show)
    }
}

enum StageSceneBuilder {
    static func scene(_ show: Show) -> SCNScene {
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
            node.geometry?.firstMaterial?.diffuse.contents = NSColor.systemOrange
            scene.rootNode.addChildNode(node)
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
