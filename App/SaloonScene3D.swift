import SwiftUI
import SceneKit

/// The main game screen: a real 3D saloon rendered with SceneKit.
/// Loads App/Models/saloon-room.usdz (built with Blender), the wooden floor,
/// and a 3D model for every customer standing at the bar. The player can
/// orbit around the room.
struct SaloonScene3D: View {
    @ObservedObject var game: GameState

    var body: some View {
        SceneKitView(game: game)
            .background(Palette.woodDark)
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

/// UIViewRepresentable wrapping an SCNView with the saloon room model.
struct SceneKitView: UIViewRepresentable {
    @ObservedObject var game: GameState

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = UIColor(red: 0.16, green: 0.10, blue: 0.06, alpha: 1)
        view.allowsCameraControl = true          // drag to orbit, pinch to zoom
        view.autoenablesDefaultLighting = false

        var scene = SCNScene()

        // Load the saloon room model built in Blender (walls, bar, piano,
        // tables, stools, shelves, lamps).
        if let url = Bundle.main.url(forResource: "saloon-room", withExtension: "usdz"),
           let roomScene = try? SCNScene(url: url) {
            scene = roomScene
        } else {
            let floor = SCNNode(geometry: SCNPlane(width: 10, height: 8))
            floor.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.66, green: 0.47, blue: 0.30, alpha: 1)
            scene.rootNode.addChildNode(floor)
        }
        
        // Add a visible floor plane so the room doesn't look empty.
        // SCNPlane is vertical by default - rotate it flat and put it just
        // below the model's floor to avoid z-fighting.
        let floorPlane = SCNNode(geometry: SCNPlane(width: 14, height: 12))
        floorPlane.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.45, green: 0.28, blue: 0.16, alpha: 1)
        floorPlane.eulerAngles.x = -.pi / 2   // lay it flat
        floorPlane.position = SCNVector3(0, -0.02, 0)
        scene.rootNode.addChildNode(floorPlane)

        // Load the wooden floor model on top so the floor is not black
        if let floorUrl = Bundle.main.url(forResource: "saloon-floor", withExtension: "usdz"),
           let floorScene = try? SCNScene(url: floorUrl) {
            for child in floorScene.rootNode.childNodes {
                scene.rootNode.addChildNode(child)
            }
        }

        // Load the back wall with shelves and bottles
        if let wallUrl = Bundle.main.url(forResource: "saloon-wall-back", withExtension: "usdz"),
           let wallScene = try? SCNScene(url: wallUrl) {
            for child in wallScene.rootNode.childNodes {
                scene.rootNode.addChildNode(child)
            }
        }

        // Warm but not washed-out saloon lighting: gentle ambient + one warm lamp
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 140
        ambient.color = UIColor(red: 0.95, green: 0.90, blue: 0.82, alpha: 1)
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)

        let lamp = SCNLight()
        lamp.type = .omni
        lamp.intensity = 350
        lamp.color = UIColor(red: 1.0, green: 0.82, blue: 0.60, alpha: 1)
        let lampNode = SCNNode()
        lampNode.light = lamp
        lampNode.position = SCNVector3(0, 2.6, 0.5)
        scene.rootNode.addChildNode(lampNode)

        // Camera positioned to see the whole room clearly - back and higher to see everything
        let camera = SCNNode()
        let cam = SCNCamera()
        cam.fieldOfView = 75
        camera.camera = cam
        camera.position = SCNVector3(0, 6, 10)
        camera.look(at: SCNVector3(0, 1, 0))
        scene.rootNode.addChildNode(camera)

        // Add a ceiling to fill the black void at the top
        let ceiling = SCNNode(geometry: SCNPlane(width: 14, height: 12))
        ceiling.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.35, green: 0.22, blue: 0.12, alpha: 1)
        ceiling.eulerAngles.x = .pi / 2   // face down
        ceiling.position = SCNVector3(0, 3.5, 0)
        scene.rootNode.addChildNode(ceiling)

        view.scene = scene
        context.coordinator.cameraNode = camera
        syncCustomers(view: view, game: game, coordinator: context.coordinator)
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        syncCustomers(view: uiView, game: game, coordinator: context.coordinator)
    }

    /// Add a 3D model node for every customer, remove nodes for customers
    /// that have left. Customers stand along the bar facing it.
    func syncCustomers(view: SCNView, game: GameState, coordinator: Coordinator) {
        guard let scene = view.scene else { return }
        let barY: Float = 1.6          // in front of the bar counter
        var liveIDs = Set<String>()

        for (index, customer) in game.customers.prefix(6).enumerated() {
            liveIDs.insert(customer.id.uuidString)
            if coordinator.customerNodes[customer.id.uuidString] == nil {
                let node = customerNode(customer)
                if let node = node {
                    // Room is 8m wide, so customers should be within x=-3 to x=3
                    // 6 customers, 1m apart: x = -2.5, -1.5, -0.5, 0.5, 1.5, 2.5
                    let x = Float(-2.5 + Double(index) * 1.0)
                    node.position = SCNVector3(x, 0, barY)
                    node.eulerAngles.y = Float.pi   // face the bar
                    scene.rootNode.addChildNode(node)
                    coordinator.customerNodes[customer.id.uuidString] = node
                }
            } else if let existing = coordinator.customerNodes[customer.id.uuidString] {
                // Update position if customer moved
                let x = Float(-2.5 + Double(index) * 1.0)
                existing.position = SCNVector3(x, 0, barY)
            }
        }

        // Remove nodes for customers that are gone
        for (id, node) in coordinator.customerNodes where !liveIDs.contains(id) {
            node.removeFromParentNode()
            coordinator.customerNodes.removeValue(forKey: id)
        }
    }

    /// Load the right 3D model for a customer type.
    func customerNode(_ customer: Customer) -> SCNNode? {
        let name: String
        switch customer.type {
        case .cowboy:    name = "cowboy"
        case .prospector: name = "prospector"
        case .outlaw:    name = "outlaw"
        }
        guard let url = Bundle.main.url(forResource: name, withExtension: "usdz"),
              let modelScene = try? SCNScene(url: url) else { return nil }
        let node = SCNNode()
        for child in modelScene.rootNode.childNodes {
            node.addChildNode(child)
        }
        return node
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    class Coordinator {
        var cameraNode: SCNNode?
        var customerNodes: [String: SCNNode] = [:]
    }
}
