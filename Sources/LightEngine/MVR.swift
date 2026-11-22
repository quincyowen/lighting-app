import Foundation

public struct StageScene: Codable, Equatable {
    public var layers: [StageLayer]
    public var classes: [StageClass]
    public var focusPoints: [StageFocus]
    public var references: [StageReference]
    public var room: StageRoom?
    public var pipes: [StagePipe]?
    /// Shapes and labels from a Lightkey plot. Coordinates match fixture xMM/yMM.
    public var artwork: [PlotArtwork]?

    public init(
        layers: [StageLayer] = [],
        classes: [StageClass] = [],
        focusPoints: [StageFocus] = [],
        references: [StageReference] = [],
        room: StageRoom? = nil,
        pipes: [StagePipe]? = nil,
        artwork: [PlotArtwork]? = nil
    ) {
        self.layers = layers
        self.classes = classes
        self.focusPoints = focusPoints
        self.references = references
        self.room = room
        self.pipes = pipes
        self.artwork = artwork
    }
}

public struct PlotArtwork: Codable, Equatable, Identifiable {
    public var id: String
    public var kind: String
    public var x: Double
    public var y: Double
    public var width: Double
    public var height: Double
    public var title: String?

    public init(id: String, kind: String, x: Double, y: Double, width: Double, height: Double, title: String? = nil) {
        self.id = id
        self.kind = kind
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.title = title
    }
}

public struct StageRoom: Codable, Equatable {
    public var widthMM: Double
    public var depthMM: Double
    public var heightMM: Double
    public init(widthMM: Double, depthMM: Double, heightMM: Double) {
        self.widthMM = widthMM
        self.depthMM = depthMM
        self.heightMM = heightMM
    }
    public static let `default` = StageRoom(widthMM: 12_000, depthMM: 8_000, heightMM: 6_000)
}

public struct StagePipe: Codable, Equatable, Identifiable {
    public var id: String
    public var name: String
    public var xMM: Double
    public var yMM: Double
    public var zMM: Double
    public var lengthMM: Double
    public var kind: String
    public init(id: String, name: String, xMM: Double, yMM: Double, zMM: Double, lengthMM: Double, kind: String) {
        self.id = id
        self.name = name
        self.xMM = xMM
        self.yMM = yMM
        self.zMM = zMM
        self.lengthMM = lengthMM
        self.kind = kind
    }
}

public struct StageLayer: Codable, Equatable, Identifiable {
    public var id: String
    public var name: String
    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct StageClass: Codable, Equatable, Identifiable {
    public var id: String
    public var name: String
    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct StageFocus: Codable, Equatable, Identifiable {
    public var id: String
    public var name: String
    public var x: Double
    public var y: Double
    public var z: Double
    public init(id: String, name: String, x: Double, y: Double, z: Double) {
        self.id = id
        self.name = name
        self.x = x
        self.y = y
        self.z = z
    }
}

public struct StageReference: Codable, Equatable, Identifiable {
    public var id: String
    public var name: String
    /// truss or scene.
    public var kind: String
    public var x: Double
    public var y: Double
    public var z: Double
    public init(id: String, name: String, kind: String, x: Double, y: Double, z: Double) {
        self.id = id
        self.name = name
        self.kind = kind
        self.x = x
        self.y = y
        self.z = z
    }
}

/// MVR 1.6 (DIN SPEC 15801). A `.mvr` file is a zip whose root document is GeneralSceneDescription.xml.
public enum MVRArchive {
    public static func read(_ data: Data) throws -> Show {
        let files = try ZipArchive.extract(data)
        guard let xmlData = files.first(where: { $0.key.lowercased() == "generalscenedescription.xml" })?.value else {
            throw LightError("MVR archive has no GeneralSceneDescription.xml")
        }
        let root = try XMLTree.parse(xmlData)
        let scene = root.child(named: "Scene") ?? root
        let layers = scene.child(named: "Layers")?.children(named: "Layer") ?? []
        var stageLayers: [StageLayer] = []
        var classes: [StageClass] = []
        var focus: [StageFocus] = []
        var references: [StageReference] = []
        var rawFixtures: [(node: XMLNode, layer: String)] = []
        let classList = scene.child(named: "AUXData")?.children(named: "Class") ?? scene.children(named: "Class")
        for item in classList {
            classes.append(StageClass(id: item.attribute("uuid") ?? UUID().uuidString, name: item.attribute("name") ?? "Class"))
        }
        for layer in layers {
            let layerID = layer.attribute("uuid") ?? UUID().uuidString
            stageLayers.append(StageLayer(id: layerID, name: layer.attribute("name") ?? "Layer"))
            let children = layer.child(named: "ChildList")?.children ?? layer.children
            collect(children, layer: layerID, fixtures: &rawFixtures, focus: &focus, references: &references)
        }
        var types: [FixtureType] = []
        var typeForSpec: [String: FixtureType] = [:]
        for (node, _) in rawFixtures {
            let spec = (node.child(named: "GDTFSpec")?.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !spec.isEmpty, typeForSpec[spec] == nil else { continue }
            guard let gdtf = gdtfData(named: spec, in: files) else { continue }
            let (type, _) = try GDTFImport.read(gdtf, id: slug(spec))
            types.append(type)
            typeForSpec[spec] = type
        }
        var fixtures: [Fixture] = []
        var points: [(id: String, pose: VenuePose)] = []
        for (node, layerID) in rawFixtures {
            let spec = (node.child(named: "GDTFSpec")?.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let type = typeForSpec[spec] ?? types.first
            let modeName = (node.child(named: "GDTFMode")?.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let mode = type?.modes.first { $0.name.compare(modeName, options: .caseInsensitive) == .orderedSame } ?? type?.modes.first
            let transform = VenueMath.pose(fromMatrix: node.child(named: "Matrix")?.text ?? "")
            let uuid = node.attribute("uuid") ?? UUID().uuidString
            let rawAddress = Int(node.child(named: "Addresses")?.child(named: "Address")?.text ?? "") ?? 1
            let id = slug(node.attribute("name") ?? "fixture")
            fixtures.append(Fixture(
                id: id,
                name: node.attribute("name") ?? id,
                typeID: type?.id ?? "missing-gdtf",
                modeID: mode?.id ?? "default",
                universe: 1,
                address: 1,
                rotation: transform?.yaw,
                heightMM: transform?.zMM,
                mvrUUID: uuid,
                layerID: layerID,
                mvrAddress: rawAddress,
                pitch: transform?.pitch,
                roll: transform?.roll
            ))
            if let transform { points.append((uuid, transform)) }
        }
        place(&fixtures, points: points)
        var next = 1
        for index in fixtures.indices {
            let raw = fixtures[index].mvrAddress ?? 0
            if raw >= 1 {
                fixtures[index].universe = (raw - 1) / 512 + 1
                fixtures[index].address = (raw - 1) % 512 + 1
                continue
            }
            let type = types.first { $0.id == fixtures[index].typeID }
            let mode = type?.modes.first { $0.id == fixtures[index].modeID }
            let width = mode?.channels.reduce(0) { $0 + $1.resolution.footprint } ?? 1
            fixtures[index].universe = 1
            fixtures[index].address = next
            next += max(width, 1)
        }
        let sceneModel = StageScene(layers: stageLayers, classes: classes, focusPoints: focus, references: references)
        return Show(
            name: "MVR",
            fixtureTypes: types,
            fixtures: fixtures,
            cues: [],
            playbacks: [],
            scene: sceneModel
        )
    }

    public static func xml(_ show: Show) -> String {
        let scene = show.scene
        var body = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
        body += "<GeneralSceneDescription verMajor=\"1\" verMinor=\"6\" provider=\"Lighting\" providerVersion=\"1\">\n  <Scene>\n    <Layers>\n"
        let layers = scene?.layers.isEmpty == false ? scene!.layers : [StageLayer(id: "layer", name: "Layer")]
        for layer in layers {
            body += "      <Layer name=\"\(escape(layer.name))\" uuid=\"\(escape(layer.id))\"><ChildList>\n"
            for fixture in show.fixtures where fixture.layerID == nil || fixture.layerID == layer.id {
                let type = show.fixtureTypes.first { $0.id == fixture.typeID }
                let mode = type?.modes.first { $0.id == fixture.modeID }
                let address = exportedAddress(fixture)
                let room = show.scene?.room ?? .default
                let pose = VenueMath.millimeters(fixture, room: room)
                body += "        <Fixture name=\"\(escape(fixture.name))\" uuid=\"\(escape(fixture.mvrUUID ?? fixture.id))\">\n"
                body += "          <Matrix>\(VenueMath.matrixText(pose))</Matrix>\n"
                body += "          <GDTFSpec>\(escape(gdtfFileName(type)))</GDTFSpec>\n"
                body += "          <GDTFMode>\(escape(mode?.name ?? ""))</GDTFMode>\n"
                body += "          <Addresses><Address break=\"0\">\(address)</Address></Addresses>\n"
                body += "        </Fixture>\n"
            }
            for focus in scene?.focusPoints ?? [] {
                body += "        <FocusPoint name=\"\(escape(focus.name))\" uuid=\"\(escape(focus.id))\"><Matrix>{1,0,0}{0,1,0}{0,0,1}{\(focus.x),\(focus.y),\(focus.z)}</Matrix></FocusPoint>\n"
            }
            for reference in scene?.references ?? [] {
                let tag = reference.kind == "truss" ? "Truss" : "SceneObject"
                body += "        <\(tag) name=\"\(escape(reference.name))\" uuid=\"\(escape(reference.id))\"><Matrix>{1,0,0}{0,1,0}{0,0,1}{\(reference.x),\(reference.y),\(reference.z)}</Matrix></\(tag)>\n"
            }
            if layer.id == layers.first?.id {
                for pipe in scene?.pipes ?? [] {
                    let tag = pipe.kind == "truss" ? "Truss" : "Truss"
                    body += "        <\(tag) name=\"\(escape(pipe.name))\" uuid=\"\(escape(pipe.id))\"><Matrix>{1,0,0}{0,1,0}{0,0,1}{\(pipe.xMM),\(pipe.yMM),\(pipe.zMM)}</Matrix></\(tag)>\n"
                }
            }
            body += "      </ChildList></Layer>\n"
        }
        body += "    </Layers>\n"
        if let classes = scene?.classes, !classes.isEmpty {
            body += "    <AUXData>\n"
            for item in classes {
                body += "      <Class name=\"\(escape(item.name))\" uuid=\"\(escape(item.id))\"/>\n"
            }
            body += "    </AUXData>\n"
        }
        body += "  </Scene>\n</GeneralSceneDescription>\n"
        return body
    }

    public static func zip(_ show: Show) -> Data {
        var files: [(String, Data)] = [("GeneralSceneDescription.xml", Data(xml(show).utf8))]
        var seen: Set<String> = []
        for type in show.fixtureTypes {
            let name = gdtfFileName(type)
            guard seen.insert(name).inserted else { continue }
            files.append((name, GDTFExport.zip(type)))
        }
        return ZipArchive.archive(files)
    }

    static func gdtfFileName(_ type: FixtureType?) -> String {
        let stem = (type?.id ?? "fixture").replacingOccurrences(of: " ", with: "-")
        return stem.lowercased().hasSuffix(".gdtf") ? stem : "\(stem).gdtf"
    }

    static func exportedAddress(_ fixture: Fixture) -> Int {
        if let raw = fixture.mvrAddress, raw >= 1 { return raw }
        return (max(fixture.universe, 1) - 1) * 512 + fixture.address
    }

    static func matrix(_ text: String) -> (rotation: Double, x: Double, y: Double, z: Double)? {
        guard let pose = VenueMath.pose(fromMatrix: text) else { return nil }
        return (pose.yaw, pose.xMM, pose.yMM, pose.zMM)
    }

    private static func collect(
        _ nodes: [XMLNode],
        layer: String,
        fixtures: inout [(node: XMLNode, layer: String)],
        focus: inout [StageFocus],
        references: inout [StageReference]
    ) {
        for node in nodes {
            switch node.name.lowercased() {
            case "fixture":
                fixtures.append((node: node, layer: layer))
            case "focuspoint":
                let transform = matrix(node.child(named: "Matrix")?.text ?? "")
                focus.append(StageFocus(
                    id: node.attribute("uuid") ?? UUID().uuidString,
                    name: node.attribute("name") ?? "Focus",
                    x: transform?.x ?? 0,
                    y: transform?.y ?? 0,
                    z: transform?.z ?? 0
                ))
            case "truss", "sceneobject":
                let transform = matrix(node.child(named: "Matrix")?.text ?? "")
                references.append(StageReference(
                    id: node.attribute("uuid") ?? UUID().uuidString,
                    name: node.attribute("name") ?? node.name,
                    kind: node.name.lowercased() == "truss" ? "truss" : "scene",
                    x: transform?.x ?? 0,
                    y: transform?.y ?? 0,
                    z: transform?.z ?? 0
                ))
            default:
                collect(node.children, layer: layer, fixtures: &fixtures, focus: &focus, references: &references)
            }
        }
    }

    private static func gdtfData(named spec: String, in files: [String: Data]) -> Data? {
        let wanted = spec.lowercased().hasSuffix(".gdtf") ? spec.lowercased() : spec.lowercased() + ".gdtf"
        return files.first { $0.key.lowercased() == wanted || $0.key.lowercased().hasSuffix("/" + wanted) }?.value
    }

    private static func place(_ fixtures: inout [Fixture], points: [(id: String, pose: VenuePose)]) {
        let xs = points.map(\.pose.xMM)
        let ys = points.map(\.pose.yMM)
        let minX = xs.min() ?? 0
        let maxX = xs.max() ?? 1
        let minY = ys.min() ?? 0
        let maxY = ys.max() ?? 1
        let spanX = max(maxX - minX, 1)
        let spanY = max(maxY - minY, 1)
        for index in fixtures.indices {
            guard let point = points.first(where: { $0.id == fixtures[index].mvrUUID }) else { continue }
            fixtures[index].xMM = point.pose.xMM
            fixtures[index].yMM = point.pose.yMM
            fixtures[index].zMM = point.pose.zMM
            fixtures[index].stageX = 0.08 + 0.84 * (point.pose.xMM - minX) / spanX
            fixtures[index].stageY = 0.08 + 0.84 * (point.pose.yMM - minY) / spanY
            fixtures[index].rotation = point.pose.yaw
            fixtures[index].pitch = point.pose.pitch
            fixtures[index].roll = point.pose.roll
            fixtures[index].heightMM = point.pose.zMM
            fixtures[index].id = "\(fixtures[index].id)-\(index + 1)"
        }
    }

    private static func escape(_ text: String) -> String {
        text
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "<", with: "&lt;")
    }
}
