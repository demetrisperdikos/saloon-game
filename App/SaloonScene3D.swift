import SwiftUI
import SceneKit

/// The main game screen: a real 3D saloon rendered with SceneKit.
/// The player builds their own saloon on an empty desert plot: tap a cell
/// to place the selected piece (floor, wall, bar, piano, ...), drag to orbit,
/// pinch to zoom. Customers walk in once there is a bar.
struct SaloonScene3D: View {
    @ObservedObject var game: GameState
    @ObservedObject var builder: BuilderState

    var body: some View {
        SceneKitView(game: game, builder: builder)
            .background(Palette.woodDark)
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

/// UIViewRepresentable wrapping an SCNView with the buildable plot.
struct SceneKitView: UIViewRepresentable {
    @ObservedObject var game: GameState
    @ObservedObject var builder: BuilderState

    static let cell: CGFloat = 1.0    // 1 metre per grid cell
    static let originX: CGFloat = -CGFloat(BuilderState.gridW) / 2 * cell
    static let originZ: CGFloat = -CGFloat(BuilderState.gridD) / 2 * cell

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = UIColor(red: 0.28, green: 0.18, blue: 0.12, alpha: 1)
        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = false

        let scene = SCNScene()

        // The charming hand-drawn saloon interior (real Blender model)
        if let url = Bundle.main.url(forResource: "saloon-interior", withExtension: "usdz"),
           let interior = try? SCNScene(url: url) {
            for child in interior.rootNode.childNodes {
                scene.rootNode.addChildNode(child)
            }
        } else {
            // Fallback: desert ground
            let ground = SCNNode(geometry: SCNPlane(width: 20, height: 20))
            ground.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.72, green: 0.60, blue: 0.42, alpha: 1)
            ground.eulerAngles.x = -.pi / 2
            scene.rootNode.addChildNode(ground)
        }

        // Grid helper lines so the player sees the cells
        let gridNode = SCNNode()
        for i in 0...BuilderState.gridW {
            let line = SCNNode(geometry: SCNBox(width: 0.02, height: 0.02, length: CGFloat(BuilderState.gridD) * SceneKitView.cell, chamferRadius: 0))
            line.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.9, green: 0.8, blue: 0.6, alpha: 0.5)
            line.position = SCNVector3(SceneKitView.originX + CGFloat(i) * SceneKitView.cell, 0.01, 0)
            gridNode.addChildNode(line)
        }
        for j in 0...BuilderState.gridD {
            let line = SCNNode(geometry: SCNBox(width: CGFloat(BuilderState.gridW) * SceneKitView.cell, height: 0.02, length: 0.02, chamferRadius: 0))
            line.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.9, green: 0.8, blue: 0.6, alpha: 0.5)
            line.position = SCNVector3(0, 0.01, SceneKitView.originZ + CGFloat(j) * SceneKitView.cell)
            gridNode.addChildNode(line)
        }
        scene.rootNode.addChildNode(gridNode)

        // Lighting: warm lantern-lit interior with softer glow
        // Moderate ambient to preserve wood tones without washing out
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 120
        ambient.color = UIColor(red: 0.95, green: 0.82, blue: 0.65, alpha: 1)
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)

        // Key light from above-front (warm sun through windows)
        let sun = SCNLight()
        sun.type = .directional
        sun.intensity = 180
        sun.color = UIColor(red: 0.98, green: 0.85, blue: 0.68, alpha: 1)
        let sunNode = SCNNode()
        sunNode.light = sun
        sunNode.eulerAngles = SCNVector3(-Float.pi / 4, Float.pi / 5, 0)
        scene.rootNode.addChildNode(sunNode)

        // Warm lantern lights for atmosphere (softer, less glow)
        let lantern1 = SCNLight()
        lantern1.type = .omni
        lantern1.intensity = 150
        lantern1.color = UIColor(red: 0.98, green: 0.72, blue: 0.38, alpha: 1)
        let lantern1Node = SCNNode()
        lantern1Node.light = lantern1
        lantern1Node.position = SCNVector3(-2, 2.5, 2)
        scene.rootNode.addChildNode(lantern1Node)

        let lantern2 = SCNLight()
        lantern2.type = .omni
        lantern2.intensity = 130
        lantern2.color = UIColor(red: 0.95, green: 0.68, blue: 0.35, alpha: 1)
        let lantern2Node = SCNNode()
        lantern2Node.light = lantern2
        lantern2Node.position = SCNVector3(2, 2.5, -2)
        scene.rootNode.addChildNode(lantern2Node)

        // Camera: positioned well back and above to see the whole scene
        let camera = SCNNode()
        let cam = SCNCamera()
        cam.fieldOfView = 55
        camera.camera = cam
        camera.position = SCNVector3(0, 7, 11)
        camera.look(at: SCNVector3(0, 1, 0))
        scene.rootNode.addChildNode(camera)

        view.scene = scene
        context.coordinator.scene = scene
        context.coordinator.gridNode = gridNode
        context.coordinator.cameraNode = camera

        // Tap to place pieces
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        view.addGestureRecognizer(tap)
        context.coordinator.view = view
        context.coordinator.builder = builder
        context.coordinator.game = game

        syncPieces(view: view, builder: builder, coordinator: context.coordinator)
        syncCustomers(view: view, game: game, coordinator: context.coordinator)
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        syncPieces(view: uiView, builder: builder, coordinator: context.coordinator)
        syncCustomers(view: uiView, game: game, coordinator: context.coordinator)
    }

    /// Rebuild the piece nodes from the builder state.
    func syncPieces(view: SCNView, builder: BuilderState, coordinator: Coordinator) {
        guard let scene = view.scene else { return }
        // Remove old piece nodes
        for node in coordinator.pieceNodes { node.removeFromParentNode() }
        coordinator.pieceNodes.removeAll()

        for piece in builder.pieces {
            guard let url = Bundle.main.url(forResource: modelFor(piece.kind), withExtension: "usdz"),
                  let modelScene = try? SCNScene(url: url) else { continue }
            let node = SCNNode()
            for child in modelScene.rootNode.childNodes {
                node.addChildNode(child)
            }
            // Scale furniture to fit one cell
            let bbox = node.boundingBox
            let height = bbox.max.y - bbox.min.y
            if height > 0 {
                let scale = 1.0 / height
                node.scale = SCNVector3(scale, scale, scale)
            }
            let x = SceneKitView.originX + (CGFloat(piece.gx) + 0.5) * SceneKitView.cell
            let z = SceneKitView.originZ + (CGFloat(piece.gz) + 0.5) * SceneKitView.cell
            let stack = builder.stackCount(gx: piece.gx, gz: piece.gz)
            var y: Float = 0
            if piece.kind == "floor" { y = 0 }
            else if piece.kind == "wall" || piece.kind == "door" || piece.kind == "window" {
                // walls stack upward
                y = Float(max(0, stack - 1)) * 1.2
            }
            node.position = SCNVector3(Float(x), Float(y), Float(z))
            node.eulerAngles.y = Float(piece.turn) * .pi / 180
            scene.rootNode.addChildNode(node)
            coordinator.pieceNodes.append(node)

            // Staff figures: bartender behind the bar, cook near the kitchen side,
            // piano player beside the piano. They give the room life.
            if let bartender = game.staff(with: .bartender) {
                addStaffNode(view: view, name: "bartender", x: Float(x), z: Float(z) + 0.9, turn: 180, coordinator: coordinator, mood: bartender.mood)
            }
            if let pianist = game.staff(with: .piano) {
                addStaffNode(view: view, name: "pianoplayer", x: Float(x) + 0.9, z: Float(z), turn: 270, coordinator: coordinator, mood: pianist.mood)
            }
            if let cook = game.staff(with: .cook) {
                addStaffNode(view: view, name: "cook", x: Float(x) - 0.9, z: Float(z), turn: 90, coordinator: coordinator, mood: cook.mood)
            }
        }
    }

    func modelFor(_ kind: String) -> String {
        buildCatalog.first { $0.kind == kind }?.model ?? kind
    }

    /// Add a staff figure (bartender, cook or piano player) to the scene.
    /// Mood drives the visuals: happy staff get a gentle bobbing animation and
    /// a warm glow; tired staff (mood < 0.7) stand still and look dimmer.
    func addStaffNode(view: SCNView, name: String, x: Float, z: Float, turn: Int, coordinator: Coordinator, mood: Double) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "usdz"),
              let modelScene = try? SCNScene(url: url) else { return }
        let node = SCNNode()
        for child in modelScene.rootNode.childNodes {
            node.addChildNode(child)
        }
        node.position = SCNVector3(x, 0, z)
        node.eulerAngles.y = Float(turn) * .pi / 180

        // Mood visual feedback
        if mood < 0.7 {
            // Tired: dim the materials so the staff looks worn out
            for child in node.childNodes {
                child.geometry?.firstMaterial?.diffuse.contents = UIColor(white: 0.65, alpha: 1)
            }
        } else {
            // Happy: gentle idle bobbing so the staff feels alive
            let bobUp = SCNAction.moveBy(x: 0, y: 0.06, z: 0, duration: 0.6)
            bobUp.timingMode = .easeInEaseOut
            let bobDown = SCNAction.moveBy(x: 0, y: -0.06, z: 0, duration: 0.6)
            bobDown.timingMode = .easeInEaseOut
            node.runAction(SCNAction.repeatForever(SCNAction.sequence([bobUp, bobDown])))
        }

        view.scene?.rootNode.addChildNode(node)
        coordinator.pieceNodes.append(node)
    }

    /// Add a 3D model node for every customer, remove nodes for customers
    /// that have left. Customers walk in from the door, then stand along the bar.
    /// Active events change customer behaviour: fights make customers jitter,
    /// card games gather them at the poker table, the sheriff stands at the door.
    func syncCustomers(view: SCNView, game: GameState, coordinator: Coordinator) {
        guard let scene = view.scene else { return }
        var liveIDs = Set<String>()
        let eventType = game.activeEvent?.type

        for (index, customer) in game.customers.prefix(6).enumerated() {
            liveIDs.insert(customer.id.uuidString)
            var targetX = SceneKitView.originX + CGFloat(1 + index) * SceneKitView.cell
            var targetZ = SceneKitView.originZ + 2.5 * SceneKitView.cell

            // Event-driven positioning
            switch eventType {
            case .cardGame:
                // Gather at the poker table (right side of the room)
                targetX = SceneKitView.originX + CGFloat(6 + (index % 2)) * SceneKitView.cell
                targetZ = SceneKitView.originZ + CGFloat(1 + (index / 2)) * SceneKitView.cell
            case .sheriff:
                // Line up at the door, facing the bar
                targetX = SceneKitView.originX + CGFloat(7 - index) * SceneKitView.cell
                targetZ = SceneKitView.originZ + 0.5 * SceneKitView.cell
            default:
                break
            }

            let node: SCNNode
            if let existing = coordinator.customerNodes[customer.id.uuidString] {
                node = existing
                // Smoothly move to target position if it changed
                let currentPos = existing.position
                let targetPos = SCNVector3(Float(targetX), 0, Float(targetZ))
                let dist = abs(currentPos.x - targetPos.x) + abs(currentPos.z - targetPos.z)
                if dist > 0.1 {
                    let moveAnim = SCNAction.move(to: targetPos, duration: 0.8)
                    moveAnim.timingMode = .easeOut
                    existing.runAction(moveAnim)
                }
            } else {
                guard let fresh = customerNode(customer) else { continue }
                // Start at the door (far corner), walk toward the bar
                fresh.position = SCNVector3(Float(SceneKitView.originX + 7.5 * SceneKitView.cell), 0, Float(SceneKitView.originZ + 0.5 * SceneKitView.cell))
                fresh.eulerAngles.y = Float.pi
                scene.rootNode.addChildNode(fresh)
                coordinator.customerNodes[customer.id.uuidString] = fresh
                let moveAnim = SCNAction.move(to: SCNVector3(Float(targetX), 0, Float(targetZ)), duration: 1.5)
                moveAnim.timingMode = .easeOut
                fresh.runAction(moveAnim)
                node = fresh
            }

            // Event visual effects on the customer itself
            switch eventType {
            case .barFight:
                // Nervous jitter: shake side to side quickly
                let shake = SCNAction.sequence([
                    SCNAction.moveBy(x: 0.15, y: 0, z: 0, duration: 0.15),
                    SCNAction.moveBy(x: -0.15, y: 0, z: 0, duration: 0.15)
                ])
                node.runAction(SCNAction.repeatForever(shake))
            case .cardGame:
                // Seated at the table: slight lean forward
                node.runAction(SCNAction.moveBy(x: 0, y: -0.1, z: -0.2, duration: 0.5))
            case .sheriff:
                // Face the bar (turn toward centre)
                node.runAction(SCNAction.rotateTo(x: 0, y: CGFloat.pi / 2, z: 0, duration: 0.4))
            default:
                break
            }
        }

        for (id, node) in coordinator.customerNodes where !liveIDs.contains(id) {
            node.removeFromParentNode()
            coordinator.customerNodes.removeValue(forKey: id)
        }
    }

    /// Load the right 3D model for a customer type, scaled to be larger and more visible.
    func customerNode(_ customer: Customer) -> SCNNode? {
        let name: String
        switch customer.type {
        case .cowboy:    name = "cowboy-standing"
        case .prospector: name = "prospector-standing"
        case .outlaw:    name = "outlaw-standing"
        }
        guard let url = Bundle.main.url(forResource: name, withExtension: "usdz"),
              let modelScene = try? SCNScene(url: url) else { return nil }
        let node = SCNNode()
        for child in modelScene.rootNode.childNodes {
            node.addChildNode(child)
        }
        // Scale model to be larger (1.5 metres tall) so customers are clearly visible
        let bbox = node.boundingBox
        let height = bbox.max.y - bbox.min.y
        if height > 0 {
            let scale = 1.5 / height  // normalize to 1.5 metres tall
            node.scale = SCNVector3(scale, scale, scale)
        }
        return node
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    class Coordinator: NSObject {
        var scene: SCNScene?
        var view: SCNView?
        var gridNode: SCNNode?
        var cameraNode: SCNNode?
        var pieceNodes: [SCNNode] = []
        var customerNodes: [String: SCNNode] = [:]
        var highlightNode: SCNNode?
        var builder: BuilderState!
        var game: GameState!

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = gesture.view as? SCNView, let scene = view.scene else { return }
            let point = gesture.location(in: view)
            let results = view.hitTest(point, options: nil)
            guard let hit = results.first else { return }

            // Convert hit point to grid cell
            let p = hit.localCoordinates
            let gx = Int((CGFloat(p.x) - SceneKitView.originX) / SceneKitView.cell)
            let gz = Int((CGFloat(p.z) - SceneKitView.originZ) / SceneKitView.cell)
            guard gx >= 0, gx < BuilderState.gridW, gz >= 0, gz < BuilderState.gridD else { return }

            // If tapping an existing piece, remove it
            if pieceNodes.contains(where: { $0 === hit.node }) {
                builder.removeAt(gx: gx, gz: gz)
                builder.save()
                return
            }
            
            // Check if cell is occupied - if so, remove instead of place
            if builder.occupied(gx: gx, gz: gz) {
                builder.removeAt(gx: gx, gz: gz)
                builder.save()
                return
            }

            // Place the selected piece and deduct money once
            let item = buildCatalog.first { $0.kind == builder.selected } ?? buildCatalog[0]
            if builder.canPlace(gx: gx, gz: gz) && game.state.money >= item.price {
                builder.pieces.append(PlacedPiece(kind: item.kind, gx: gx, gz: gz, turn: builder.turn))
                game.state.money -= item.price
                builder.save()
                game.save()
                showHighlight(gx: gx, gz: gz)
            }
        }

        func showHighlight(gx: Int, gz: Int) {
            highlightNode?.removeFromParentNode()
            let hl = SCNNode(geometry: SCNPlane(width: SceneKitView.cell, height: SceneKitView.cell))
            hl.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.3, green: 0.9, blue: 0.3, alpha: 0.4)
            hl.eulerAngles.x = -.pi / 2
            hl.position = SCNVector3(SceneKitView.originX + CGFloat(gx) * SceneKitView.cell + 0.5, 0.02, SceneKitView.originZ + CGFloat(gz) * SceneKitView.cell + 0.5)
            scene?.rootNode.addChildNode(hl)
            highlightNode = hl
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.highlightNode?.removeFromParentNode()
                self?.highlightNode = nil
            }
        }
    }
}