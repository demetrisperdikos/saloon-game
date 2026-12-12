import SwiftUI
import SceneKit

struct SaloonView: View {
    @ObservedObject var game: GameState
    
    var body: some View {
        VStack(spacing: 12) {
            // Header with money and reputation
            HStack {
                CoinBadge(money: game.state.money)
                Spacer()
                Text("Rep: \(Int(game.state.reputation))")
                    .font(.caption)
                    .foregroundColor(Palette.woodLight)
            }
            .padding(.horizontal)
            
            // Event banner
            if let event = game.activeEvent {
                eventBanner(event)
            }
            
            // Customer list with order bubbles
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(game.customers) { customer in
                        CustomerAtBar(customer: customer, game: game)
                    }
                }
                .padding(.horizontal)
            }
            
            Spacer()
        }
        .padding(.vertical)
    }
    
    func eventBanner(_ event: ActiveEvent) -> some View {
        HStack {
            Image(systemName: iconName(event.type))
                .foregroundColor(Palette.woodLight)
            Text(event.type.rawValue)
                .font(.headline)
                .foregroundColor(Palette.woodLight)
            Spacer()
            Text("\(Int(event.timeLeft))s")
                .font(.caption)
                .foregroundColor(Palette.woodLight)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Palette.woodDark)
        .cornerRadius(8)
        .padding(.horizontal)
    }
    
    func iconName(_ event: GameEvent) -> String {
        switch event {
        case .barFight: return "exclamationmark.triangle.fill"
        case .cardGame: return "suit.spade.fill"
        case .sheriff: return "star.fill"
        case .rush: return "bolt.fill"
        }
    }
}

struct CustomerAtBar: View {
    let customer: Customer
    @ObservedObject var game: GameState
    
    var body: some View {
        HStack(spacing: 12) {
            // Customer icon
            Customer3DModel(type: customer.type, served: customer.served)
                .frame(width: 60, height: 60)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(customer.type.rawValue)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Palette.woodLight)
                
                // Order bubble
                OrderBubble(item: customer.order, patience: customer.patience)
                
                // Patience bar
                PatienceBar(value: customer.patience, max: customer.maxPatience)
            }
            
            Spacer()
            
            // Serve button
            if !customer.served {
                Button("Serve") {
                    game.serveCustomer(customer)
                }
                .buttonStyle(SaloonButton())
            } else {
                Text("✓ Served")
                    .font(.caption)
                    .foregroundColor(.green)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Palette.woodMedium)
        .cornerRadius(8)
    }
}

struct Customer3DModel: View {
    let type: CustomerType
    let served: Bool
    
    var body: some View {
        SceneKitCustomerView(type: type, served: served)
    }
}

struct SceneKitCustomerView: UIViewRepresentable {
    var type: CustomerType
    var served: Bool
    
    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.backgroundColor = .clear
        view.allowsCameraControl = false
        view.autoenablesDefaultLighting = false
        
        let scene = SCNScene()
        view.scene = scene
        
        // Bright warm ambient light to match the saloon's lantern lighting
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 120
        ambient.color = UIColor(red: 0.98, green: 0.92, blue: 0.82, alpha: 1)
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)
        
        // Strong key light from above-front
        let key = SCNLight()
        key.type = .directional
        key.intensity = 180
        key.color = UIColor(red: 1.0, green: 0.95, blue: 0.85, alpha: 1)
        let keyNode = SCNNode()
        keyNode.light = key
        keyNode.eulerAngles = SCNVector3(-Float.pi / 4, Float.pi / 6, 0)
        scene.rootNode.addChildNode(keyNode)
        
        // Fill light from the side
        let fill = SCNLight()
        fill.type = .directional
        fill.intensity = 80
        fill.color = UIColor(red: 0.9, green: 0.85, blue: 0.75, alpha: 1)
        let fillNode = SCNNode()
        fillNode.light = fill
        fillNode.eulerAngles = SCNVector3(-Float.pi / 6, -Float.pi / 3, 0)
        scene.rootNode.addChildNode(fillNode)
        
        // Load the 3D model for this customer type
        let name: String
        switch type {
        case .cowboy: name = "cowboy-standing"
        case .prospector: name = "prospector-standing"
        case .outlaw: name = "outlaw-standing"
        }
        
        guard let url = Bundle.main.url(forResource: name, withExtension: "usdz"),
              let modelScene = try? SCNScene(url: url) else {
            return view
        }
        
        // Add the model to the scene
        for child in modelScene.rootNode.childNodes {
            scene.rootNode.addChildNode(child)
        }
        
        // Position camera to view the character from slightly above
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(0, 1.5, 3.0)
        cameraNode.look(at: SCNVector3(0, 1.0, 0))
        scene.rootNode.addChildNode(cameraNode)
        
        // Scale to fit the view nicely and center the model
        let bbox = scene.rootNode.boundingBox
        let height = bbox.max.y - bbox.min.y
        if height > 0 {
            let scale = 2.0 / height
            scene.rootNode.scale = SCNVector3(scale, scale, scale)
        }
        // Center the model horizontally and place feet on the ground
        let centerX = (bbox.min.x + bbox.max.x) / 2
        scene.rootNode.position = SCNVector3(-centerX, -bbox.min.y, 0)
        
        return view
    }
    
    func updateUIView(_ uiView: SCNView, context: Context) {
        // When served, tint the customer model warm/gold to show satisfaction
        // When not served, restore original colors by reloading the model
        if served {
            for child in uiView.scene?.rootNode.childNodes ?? [] {
                if child.geometry != nil {
                    child.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.95, green: 0.85, blue: 0.55, alpha: 1)
                }
            }
        } else {
            // Restore original material by reloading the model
            let name: String
            switch type {
            case .cowboy: name = "cowboy-standing"
            case .prospector: name = "prospector-standing"
            case .outlaw: name = "outlaw-standing"
            }
            guard let url = Bundle.main.url(forResource: name, withExtension: "usdz"),
                  let modelScene = try? SCNScene(url: url) else { return }
            // Remove old children and add fresh model
            uiView.scene?.rootNode.childNodes.forEach { $0.removeFromParentNode() }
            for child in modelScene.rootNode.childNodes {
                uiView.scene?.rootNode.addChildNode(child)
            }
            // Re-apply the scaling and positioning logic
            let bbox = uiView.scene?.rootNode.boundingBox
            if let bbox = bbox {
                let height = bbox.max.y - bbox.min.y
                if height > 0 {
                    let scale = 2.0 / height
                    uiView.scene?.rootNode.scale = SCNVector3(scale, scale, scale)
                }
                let centerX = (bbox.min.x + bbox.max.x) / 2
                uiView.scene?.rootNode.position = SCNVector3(-centerX, -bbox.min.y, 0)
            }
        }
    }
}