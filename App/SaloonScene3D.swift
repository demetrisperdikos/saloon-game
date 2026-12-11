import SwiftUI
import SceneKit

/// The main game screen: a real 3D saloon rendered with SceneKit.
/// Loads App/Models/saloon-room.usdz (built with Blender) and lets the
/// player orbit around the room.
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

        // Load the saloon room model built in Blender.
        // USDZ scenes have their own root node, so we use the loaded scene directly.
        if let url = Bundle.main.url(forResource: "saloon-room", withExtension: "usdz"),
           let roomScene = try? SCNScene(url: url) {
            scene = roomScene
        } else {
            // Fallback floor so the screen is never blank
            let floor = SCNNode(geometry: SCNPlane(width: 10, height: 8))
            floor.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.66, green: 0.47, blue: 0.30, alpha: 1)
            scene.rootNode.addChildNode(floor)
        }

        // Load the wooden floor model
        if let floorUrl = Bundle.main.url(forResource: "saloon-floor", withExtension: "usdz"),
           let floorScene = try? SCNScene(url: floorUrl) {
            for child in floorScene.rootNode.childNodes {
                scene.rootNode.addChildNode(child)
            }
        }

        // Warm saloon lighting: ambient + a hanging-lamp point light
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 420
        ambient.color = UIColor(red: 1.0, green: 0.88, blue: 0.70, alpha: 1)
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)

        let lamp = SCNLight()
        lamp.type = .omni
        lamp.intensity = 700
        lamp.color = UIColor(red: 1.0, green: 0.75, blue: 0.45, alpha: 1)
        let lampNode = SCNNode()
        lampNode.light = lamp
        lampNode.position = SCNVector3(0, 2.6, 0.5)
        scene.rootNode.addChildNode(lampNode)

        // Camera in front of the room, looking at the bar
        let camera = SCNNode()
        let cam = SCNCamera()
        cam.fieldOfView = 55
        camera.camera = cam
        camera.position = SCNVector3(0, 3.2, -9.5)
        camera.look(at: SCNVector3(0, 1.2, 0.5))
        scene.rootNode.addChildNode(camera)

        view.scene = scene
        context.coordinator.cameraNode = camera
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        // Keep the camera aimed at the room centre when the player orbits back
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    class Coordinator {
        var cameraNode: SCNNode?
    }
}
